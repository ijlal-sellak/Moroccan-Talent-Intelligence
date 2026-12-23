USE DW_MoroccanTalent;
GO
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRAN;
CREATE TABLE stg.dim_joueur (
    [player_id] INT NOT NULL,
    [nom] NVARCHAR(150) NOT NULL,
    [date_naissance] DATE NULL,
    [pays_naissance] NVARCHAR(100) NULL,
    [citoyennete] NVARCHAR(100) NULL,
    [poste] NVARCHAR(80) NOT NULL,
    [sous_poste] NVARCHAR(100) NULL,
    [statut_reperage] NVARCHAR(100) NOT NULL
);
CREATE TABLE stg.dim_club (
    [club_id] INT NOT NULL,
    [nom_club] NVARCHAR(150) NOT NULL,
    [domestic_competition_id] NVARCHAR(30) NOT NULL,
    [championnat] NVARCHAR(150) NULL,
    [pays] NVARCHAR(100) NULL,
    [est_europeen] BIT NULL
);
CREATE TABLE stg.dim_competition (
    [competition_id] NVARCHAR(30) NOT NULL,
    [nom_competition] NVARCHAR(150) NOT NULL,
    [type_competition] NVARCHAR(100) NOT NULL,
    [pays] NVARCHAR(100) NULL,
    [confederation] NVARCHAR(30) NOT NULL
);
CREATE TABLE stg.dim_date (
    [date_sk] INT NOT NULL,
    [date_complete] DATE NOT NULL,
    [annee] SMALLINT NOT NULL,
    [trimestre] TINYINT NOT NULL,
    [mois] TINYINT NOT NULL,
    [nom_mois] NVARCHAR(20) NOT NULL,
    [jour] TINYINT NOT NULL
);
CREATE TABLE stg.dim_saison (
    [saison] SMALLINT NOT NULL,
    [libelle] NVARCHAR(20) NOT NULL
);
CREATE TABLE stg.fact_performance (
    [appearance_id] NVARCHAR(50) NOT NULL,
    [player_id] INT NOT NULL,
    [game_id] INT NOT NULL,
    [club_id] INT NOT NULL,
    [competition_id] NVARCHAR(30) NOT NULL,
    [date_sk] INT NOT NULL,
    [saison] SMALLINT NOT NULL,
    [minutes_jouees] SMALLINT NOT NULL,
    [buts] SMALLINT NOT NULL,
    [passes_decisives] SMALLINT NOT NULL,
    [cartons_jaunes] SMALLINT NOT NULL,
    [cartons_rouges] SMALLINT NOT NULL,
    [statut_reperage] NVARCHAR(100) NOT NULL
);
CREATE TABLE stg.fact_valorisation (
    [player_id] INT NOT NULL,
    [date_sk] INT NOT NULL,
    [valeur_marchande_eur] DECIMAL(18,2) NOT NULL
);
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT > 0 ROLLBACK;
 THROW;
END CATCH;
GO
