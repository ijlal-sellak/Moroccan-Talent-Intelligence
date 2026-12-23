/* 07_Load_Dimensions.sql — staging -> dimensions.
   Réexécutable : met à jour les lignes modifiées, insère les nouvelles, ne supprime rien (SCD type 1).
   Les clés techniques existantes sont conservées. Appelé aussi par le workflow KNIME 07_Load_SQL_Server. */
USE DW_MoroccanTalent;
GO
IF OBJECT_ID('stg.journal_chargement') IS NULL
CREATE TABLE stg.journal_chargement (
    id INT IDENTITY(1,1) CONSTRAINT PK_journal_chargement PRIMARY KEY,
    etape NVARCHAR(60) NOT NULL, debut DATETIME2(3) NOT NULL, fin DATETIME2(3) NULL,
    statut VARCHAR(10) NOT NULL, lignes_ajoutees INT NULL, lignes_modifiees INT NULL, message NVARCHAR(2048) NULL);
GO
CREATE OR ALTER PROCEDURE stg.usp_Vider_Staging AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    BEGIN TRAN;
    TRUNCATE TABLE stg.dim_joueur; TRUNCATE TABLE stg.dim_competition; TRUNCATE TABLE stg.dim_club; TRUNCATE TABLE stg.dim_date;
    TRUNCATE TABLE stg.dim_saison; TRUNCATE TABLE stg.fact_performance; TRUNCATE TABLE stg.fact_valorisation;
    COMMIT;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Dimensions AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @id INT,@a INT=0,@m INT=0;
    INSERT stg.journal_chargement(etape,debut,statut) VALUES(N'dimensions',SYSDATETIME(),'EN COURS'); SET @id=SCOPE_IDENTITY();
    BEGIN TRY
        BEGIN TRAN;
        EXEC sp_getapplock @Resource='DW_MTI_chargement',@LockMode='Exclusive',@LockTimeout=30000;
        IF NOT EXISTS(SELECT 1 FROM stg.dim_joueur) OR NOT EXISTS(SELECT 1 FROM stg.dim_competition) OR NOT EXISTS(SELECT 1 FROM stg.dim_club)
        OR NOT EXISTS(SELECT 1 FROM stg.dim_date) OR NOT EXISTS(SELECT 1 FROM stg.dim_saison)
            THROW 53001, N'Une table de staging de dimension est vide.', 1;

        -- DIM_JOUEUR
        IF EXISTS(SELECT 1 FROM stg.dim_joueur GROUP BY player_id HAVING COUNT(*)>1) THROW 53002, N'Doublon de clé métier dans stg.dim_joueur.', 1;
        UPDATE d SET nom=s.nom, date_naissance=s.date_naissance, pays_naissance=s.pays_naissance, citoyennete=s.citoyennete, poste=s.poste, sous_poste=s.sous_poste, statut_reperage=s.statut_reperage
        FROM dbo.dim_joueur d JOIN stg.dim_joueur s ON s.player_id=d.player_id
        WHERE EXISTS(SELECT s.nom, s.date_naissance, s.pays_naissance, s.citoyennete, s.poste, s.sous_poste, s.statut_reperage EXCEPT SELECT d.nom, d.date_naissance, d.pays_naissance, d.citoyennete, d.poste, d.sous_poste, d.statut_reperage);
        SET @m+=@@ROWCOUNT;
        INSERT dbo.dim_joueur(player_id, nom, date_naissance, pays_naissance, citoyennete, poste, sous_poste, statut_reperage)
        SELECT s.player_id, s.nom, s.date_naissance, s.pays_naissance, s.citoyennete, s.poste, s.sous_poste, s.statut_reperage FROM stg.dim_joueur s
        WHERE NOT EXISTS(SELECT 1 FROM dbo.dim_joueur d WHERE d.player_id=s.player_id) ORDER BY s.player_id;
        SET @a+=@@ROWCOUNT;

        -- DIM_COMPETITION
        IF EXISTS(SELECT 1 FROM stg.dim_competition GROUP BY competition_id HAVING COUNT(*)>1) THROW 53002, N'Doublon de clé métier dans stg.dim_competition.', 1;
        UPDATE d SET nom_competition=s.nom_competition, type_competition=s.type_competition, pays=s.pays, confederation=s.confederation
        FROM dbo.dim_competition d JOIN stg.dim_competition s ON s.competition_id=d.competition_id
        WHERE EXISTS(SELECT s.nom_competition, s.type_competition, s.pays, s.confederation EXCEPT SELECT d.nom_competition, d.type_competition, d.pays, d.confederation);
        SET @m+=@@ROWCOUNT;
        INSERT dbo.dim_competition(competition_id, nom_competition, type_competition, pays, confederation)
        SELECT s.competition_id, s.nom_competition, s.type_competition, s.pays, s.confederation FROM stg.dim_competition s
        WHERE NOT EXISTS(SELECT 1 FROM dbo.dim_competition d WHERE d.competition_id=s.competition_id) ORDER BY s.competition_id;
        SET @a+=@@ROWCOUNT;

        -- DIM_CLUB
        IF EXISTS(SELECT 1 FROM stg.dim_club GROUP BY club_id HAVING COUNT(*)>1) THROW 53002, N'Doublon de clé métier dans stg.dim_club.', 1;
        UPDATE d SET nom_club=s.nom_club, domestic_competition_id=s.domestic_competition_id, championnat=s.championnat, pays=s.pays, est_europeen=s.est_europeen
        FROM dbo.dim_club d JOIN stg.dim_club s ON s.club_id=d.club_id
        WHERE EXISTS(SELECT s.nom_club, s.domestic_competition_id, s.championnat, s.pays, s.est_europeen EXCEPT SELECT d.nom_club, d.domestic_competition_id, d.championnat, d.pays, d.est_europeen);
        SET @m+=@@ROWCOUNT;
        INSERT dbo.dim_club(club_id, nom_club, domestic_competition_id, championnat, pays, est_europeen)
        SELECT s.club_id, s.nom_club, s.domestic_competition_id, s.championnat, s.pays, s.est_europeen FROM stg.dim_club s
        WHERE NOT EXISTS(SELECT 1 FROM dbo.dim_club d WHERE d.club_id=s.club_id) ORDER BY s.club_id;
        SET @a+=@@ROWCOUNT;

        -- DIM_DATE
        IF EXISTS(SELECT 1 FROM stg.dim_date GROUP BY date_sk HAVING COUNT(*)>1) THROW 53002, N'Doublon de clé métier dans stg.dim_date.', 1;
        UPDATE d SET date_complete=s.date_complete, annee=s.annee, trimestre=s.trimestre, mois=s.mois, nom_mois=s.nom_mois, jour=s.jour
        FROM dbo.dim_date d JOIN stg.dim_date s ON s.date_sk=d.date_sk
        WHERE EXISTS(SELECT s.date_complete, s.annee, s.trimestre, s.mois, s.nom_mois, s.jour EXCEPT SELECT d.date_complete, d.annee, d.trimestre, d.mois, d.nom_mois, d.jour);
        SET @m+=@@ROWCOUNT;
        INSERT dbo.dim_date(date_sk, date_complete, annee, trimestre, mois, nom_mois, jour)
        SELECT s.date_sk, s.date_complete, s.annee, s.trimestre, s.mois, s.nom_mois, s.jour FROM stg.dim_date s
        WHERE NOT EXISTS(SELECT 1 FROM dbo.dim_date d WHERE d.date_sk=s.date_sk) ORDER BY s.date_sk;
        SET @a+=@@ROWCOUNT;

        -- DIM_SAISON
        IF EXISTS(SELECT 1 FROM stg.dim_saison GROUP BY saison HAVING COUNT(*)>1) THROW 53002, N'Doublon de clé métier dans stg.dim_saison.', 1;
        UPDATE d SET libelle=s.libelle
        FROM dbo.dim_saison d JOIN stg.dim_saison s ON s.saison=d.saison
        WHERE EXISTS(SELECT s.libelle EXCEPT SELECT d.libelle);
        SET @m+=@@ROWCOUNT;
        INSERT dbo.dim_saison(saison, libelle)
        SELECT s.saison, s.libelle FROM stg.dim_saison s
        WHERE NOT EXISTS(SELECT 1 FROM dbo.dim_saison d WHERE d.saison=s.saison) ORDER BY s.saison;
        SET @a+=@@ROWCOUNT;

        COMMIT;
        UPDATE stg.journal_chargement SET fin=SYSDATETIME(),statut='OK',lignes_ajoutees=@a,lignes_modifiees=@m WHERE id=@id;
    END TRY
    BEGIN CATCH
        IF XACT_STATE()<>0 ROLLBACK;
        UPDATE stg.journal_chargement SET fin=SYSDATETIME(),statut='ERREUR',message=ERROR_MESSAGE() WHERE id=@id;
        THROW;
    END CATCH
END;
GO
-- Staging vide (première installation) : les procédures sont créées, rien n'est chargé.
IF EXISTS(SELECT 1 FROM stg.dim_joueur) EXEC dbo.usp_Charger_Dimensions; ELSE PRINT N'Staging vide : aucun chargement lancé.';
SELECT TOP 1 * FROM stg.journal_chargement ORDER BY id DESC;
GO
