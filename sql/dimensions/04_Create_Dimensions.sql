/* 04_Create_Dimensions.sql — BASE NEUVE uniquement (modèle V2).
   Prérequis : sql/01_create_database.sql puis sql/04_create_staging.sql.
   Pour une base V1 existante, utiliser sql/migration/. */
USE DW_MoroccanTalent;
GO
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRAN;
 CREATE TABLE dbo.dim_joueur (
    joueur_sk        INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_dim_joueur PRIMARY KEY,
    player_id        INT           NOT NULL,
    nom              NVARCHAR(150) NOT NULL,
    date_naissance   DATE          NULL,
    pays_naissance   NVARCHAR(100) NULL,
    citoyennete      NVARCHAR(100) NULL,
    poste            NVARCHAR(80)  NOT NULL,
    sous_poste       NVARCHAR(100) NULL,
    statut_reperage  NVARCHAR(100) NOT NULL);
 CREATE TABLE dbo.dim_club (
    club_sk                 INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_dim_club PRIMARY KEY,
    club_id                 INT           NOT NULL,
    nom_club                NVARCHAR(150) NOT NULL,
    domestic_competition_id NVARCHAR(30)  NOT NULL,  -- code source ; pas de FK : COL1 n'existe pas dans dim_competition
    championnat             NVARCHAR(150) NULL,
    pays                    NVARCHAR(100) NULL,
    est_europeen            BIT           NULL);     -- NULL = indéterminé (20 clubs COL1)
 CREATE TABLE dbo.dim_competition (
    competition_sk   INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_dim_competition PRIMARY KEY,
    competition_id   NVARCHAR(30)  NOT NULL,
    nom_competition  NVARCHAR(150) NOT NULL,
    type_competition NVARCHAR(100) NOT NULL,
    pays             NVARCHAR(100) NULL,             -- NULL pour les compétitions internationales
    confederation    NVARCHAR(30)  NOT NULL);
 CREATE TABLE dbo.dim_saison (
    saison_sk INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_dim_saison PRIMARY KEY,
    saison    SMALLINT     NOT NULL,
    libelle   NVARCHAR(20) NOT NULL);
 CREATE TABLE dbo.dim_date (
    date_sk       INT          NOT NULL CONSTRAINT PK_dim_date PRIMARY KEY,  -- AAAAMMJJ
    date_complete DATE         NOT NULL,
    annee         SMALLINT     NOT NULL,
    trimestre     TINYINT      NOT NULL,
    mois          TINYINT      NOT NULL,
    nom_mois      NVARCHAR(20) NOT NULL,
    jour          TINYINT      NOT NULL);
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
GO
