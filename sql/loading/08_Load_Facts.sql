/* 08_Load_Facts.sql — staging -> faits, après 07_Load_Dimensions.sql.
   Les identifiants source sont remplacés par les clés techniques. Une seule référence introuvable annule tout.
   Réexécutable : aucune ligne en double, rien n'est supprimé. */
USE DW_MoroccanTalent;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Faits AS
BEGIN
    SET NOCOUNT ON; SET XACT_ABORT ON;
    DECLARE @id INT,@a INT=0,@m INT=0,@ko INT,@msg NVARCHAR(400);
    INSERT stg.journal_chargement(etape,debut,statut) VALUES(N'faits',SYSDATETIME(),'EN COURS'); SET @id=SCOPE_IDENTITY();
    BEGIN TRY
        BEGIN TRAN;
        EXEC sp_getapplock @Resource='DW_MTI_chargement',@LockMode='Exclusive',@LockTimeout=30000;
        IF NOT EXISTS(SELECT 1 FROM stg.fact_performance) OR NOT EXISTS(SELECT 1 FROM stg.fact_valorisation)
            THROW 53011, N'Une table de staging de fait est vide.', 1;

        -- Résolution des clés techniques
        SELECT f.appearance_id,f.game_id,j.joueur_sk,c.club_sk,k.competition_sk,s.saison_sk,d.date_sk,
               f.minutes_jouees,f.buts,f.passes_decisives,f.cartons_jaunes,f.cartons_rouges
        INTO #p FROM stg.fact_performance f
        LEFT JOIN dbo.dim_joueur j ON j.player_id=f.player_id
        LEFT JOIN dbo.dim_club c ON c.club_id=f.club_id
        LEFT JOIN dbo.dim_competition k ON k.competition_id=f.competition_id
        LEFT JOIN dbo.dim_saison s ON s.saison=f.saison
        LEFT JOIN dbo.dim_date d ON d.date_sk=f.date_sk;
        SELECT @ko=COUNT(*) FROM #p WHERE joueur_sk IS NULL OR club_sk IS NULL OR competition_sk IS NULL OR saison_sk IS NULL OR date_sk IS NULL;
        IF @ko>0 BEGIN SET @msg=CONCAT(@ko,N' apparition(s) sans dimension correspondante.'); THROW 53012,@msg,1; END;

        SELECT j.joueur_sk,d.date_sk,f.valeur_marchande_eur INTO #v FROM stg.fact_valorisation f
        LEFT JOIN dbo.dim_joueur j ON j.player_id=f.player_id LEFT JOIN dbo.dim_date d ON d.date_sk=f.date_sk;
        SELECT @ko=COUNT(*) FROM #v WHERE joueur_sk IS NULL OR date_sk IS NULL;
        IF @ko>0 BEGIN SET @msg=CONCAT(@ko,N' valorisation(s) sans dimension correspondante.'); THROW 53013,@msg,1; END;

        IF EXISTS(SELECT 1 FROM stg.fact_performance f JOIN dbo.dim_joueur j ON j.player_id=f.player_id WHERE f.statut_reperage<>j.statut_reperage)
            THROW 53014, N'Statut de repérage différent entre le fait source et DIM_JOUEUR.', 1;

        -- FACT_PERFORMANCE (clé source : appearance_id)
        UPDATE t SET game_id=s.game_id, joueur_sk=s.joueur_sk, club_sk=s.club_sk, competition_sk=s.competition_sk, saison_sk=s.saison_sk, date_sk=s.date_sk, minutes_jouees=s.minutes_jouees, buts=s.buts, passes_decisives=s.passes_decisives, cartons_jaunes=s.cartons_jaunes, cartons_rouges=s.cartons_rouges
        FROM dbo.fact_performance t JOIN #p s ON s.appearance_id=t.appearance_id
        WHERE EXISTS(SELECT s.game_id, s.joueur_sk, s.club_sk, s.competition_sk, s.saison_sk, s.date_sk, s.minutes_jouees, s.buts, s.passes_decisives, s.cartons_jaunes, s.cartons_rouges EXCEPT SELECT t.game_id, t.joueur_sk, t.club_sk, t.competition_sk, t.saison_sk, t.date_sk, t.minutes_jouees, t.buts, t.passes_decisives, t.cartons_jaunes, t.cartons_rouges);
        SET @m+=@@ROWCOUNT;
        INSERT dbo.fact_performance(appearance_id, game_id, joueur_sk, club_sk, competition_sk, saison_sk, date_sk, minutes_jouees, buts, passes_decisives, cartons_jaunes, cartons_rouges)
        SELECT s.appearance_id, s.game_id, s.joueur_sk, s.club_sk, s.competition_sk, s.saison_sk, s.date_sk, s.minutes_jouees, s.buts, s.passes_decisives, s.cartons_jaunes, s.cartons_rouges FROM #p s
        WHERE NOT EXISTS(SELECT 1 FROM dbo.fact_performance t WHERE t.appearance_id=s.appearance_id);
        SET @a+=@@ROWCOUNT;

        -- FACT_VALORISATION (clé : joueur, date)
        UPDATE t SET valeur_marchande_eur=s.valeur_marchande_eur
        FROM dbo.fact_valorisation t JOIN #v s ON s.joueur_sk=t.joueur_sk AND s.date_sk=t.date_sk
        WHERE t.valeur_marchande_eur<>s.valeur_marchande_eur;
        SET @m+=@@ROWCOUNT;
        INSERT dbo.fact_valorisation(joueur_sk,date_sk,valeur_marchande_eur)
        SELECT s.joueur_sk,s.date_sk,s.valeur_marchande_eur FROM #v s
        WHERE NOT EXISTS(SELECT 1 FROM dbo.fact_valorisation t WHERE t.joueur_sk=s.joueur_sk AND t.date_sk=s.date_sk);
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
IF EXISTS(SELECT 1 FROM stg.dim_joueur) EXEC dbo.usp_Charger_Faits; ELSE PRINT N'Staging vide : aucun chargement lancé.';
SELECT TOP 1 * FROM stg.journal_chargement ORDER BY id DESC;
GO
