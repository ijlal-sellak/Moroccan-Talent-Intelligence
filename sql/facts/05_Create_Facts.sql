/* 05_Create_Facts.sql — BASE NEUVE uniquement (modèle V2). */
USE DW_MoroccanTalent;
GO
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRAN;
 -- Grain : une apparition d'un joueur dans un match.
 CREATE TABLE dbo.fact_performance (
    appearance_id    NVARCHAR(50) NOT NULL,   -- identifiant source unique
    game_id          INT      NOT NULL,       -- dimension dégénérée : le match
    joueur_sk        INT      NOT NULL,
    club_sk          INT      NOT NULL,       -- club de l'apparition, pas le club actuel
    competition_sk   INT      NOT NULL,
    saison_sk        INT      NOT NULL,
    date_sk          INT      NOT NULL,
    minutes_jouees   SMALLINT NOT NULL,
    buts             SMALLINT NOT NULL,
    passes_decisives SMALLINT NOT NULL,
    cartons_jaunes   SMALLINT NOT NULL,
    cartons_rouges   SMALLINT NOT NULL,
    CONSTRAINT PK_fact_performance PRIMARY KEY CLUSTERED (joueur_sk,club_sk,competition_sk,date_sk,saison_sk));
 -- Grain : une estimation de valeur par joueur et par date.
 CREATE TABLE dbo.fact_valorisation (
    joueur_sk            INT           NOT NULL,
    date_sk              INT           NOT NULL,
    valeur_marchande_eur DECIMAL(18,2) NOT NULL,
    CONSTRAINT PK_fact_valorisation PRIMARY KEY CLUSTERED (joueur_sk,date_sk));
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
GO
