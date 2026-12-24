USE DW_MoroccanTalent;
GO
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRAN;
CREATE TABLE dbo.dim_joueur (
    joueur_sk INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [player_id] INT NOT NULL,
    [nom] NVARCHAR(150) NOT NULL,
    [date_naissance] DATE NULL,
    [pays_naissance] NVARCHAR(100) NULL,
    [citoyennete] NVARCHAR(100) NULL,
    [poste] NVARCHAR(80) NOT NULL,
    [sous_poste] NVARCHAR(100) NULL,
    [statut_reperage] NVARCHAR(100) NOT NULL,
    CONSTRAINT UQ_dim_joueur UNIQUE (player_id)
);

CREATE TABLE dbo.dim_club (
    club_sk INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [club_id] INT NOT NULL,
    [nom_club] NVARCHAR(150) NOT NULL,
    [domestic_competition_id] NVARCHAR(30) NOT NULL,
    [championnat] NVARCHAR(150) NULL,
    [pays] NVARCHAR(100) NULL,
    [est_europeen] BIT NULL,
    CONSTRAINT UQ_dim_club UNIQUE (club_id)
);

CREATE TABLE dbo.dim_competition (
    competition_sk INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [competition_id] NVARCHAR(30) NOT NULL,
    [nom_competition] NVARCHAR(150) NOT NULL,
    [type_competition] NVARCHAR(100) NOT NULL,
    [pays] NVARCHAR(100) NULL,
    [confederation] NVARCHAR(30) NOT NULL,
    CONSTRAINT UQ_dim_competition UNIQUE (competition_id)
);

CREATE TABLE dbo.dim_saison (
    saison_sk INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [saison] SMALLINT NOT NULL,
    [libelle] NVARCHAR(20) NOT NULL,
    CONSTRAINT UQ_dim_saison UNIQUE (saison)
);

CREATE TABLE dbo.dim_date (
    [date_sk] INT NOT NULL,
    [date_complete] DATE NOT NULL,
    [annee] SMALLINT NOT NULL,
    [trimestre] TINYINT NOT NULL,
    [mois] TINYINT NOT NULL,
    [nom_mois] NVARCHAR(20) NOT NULL,
    [jour] TINYINT NOT NULL,
    CONSTRAINT PK_dim_date PRIMARY KEY (date_sk),
    CONSTRAINT UQ_dim_date UNIQUE (date_complete),
    CONSTRAINT CK_dim_date_consistency CHECK (date_sk = CONVERT(INT, CONVERT(CHAR(8),date_complete,112)) AND annee=YEAR(date_complete) AND trimestre=DATEPART(QUARTER,date_complete) AND mois=MONTH(date_complete) AND jour=DAY(date_complete))
);
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT > 0 ROLLBACK;
 THROW;
END CATCH;
GO
