USE DW_MoroccanTalent;
GO
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRAN;
IF EXISTS (SELECT 1 FROM dbo.dim_joueur) THROW 51000, 'Target dim_joueur is not empty; initial load only.', 1;
IF EXISTS (SELECT 1 FROM dbo.dim_club) THROW 51000, 'Target dim_club is not empty; initial load only.', 1;
IF EXISTS (SELECT 1 FROM dbo.dim_competition) THROW 51000, 'Target dim_competition is not empty; initial load only.', 1;
IF EXISTS (SELECT 1 FROM dbo.dim_date) THROW 51000, 'Target dim_date is not empty; initial load only.', 1;
IF EXISTS (SELECT 1 FROM dbo.dim_saison) THROW 51000, 'Target dim_saison is not empty; initial load only.', 1;
IF EXISTS (SELECT 1 FROM dbo.fact_performance) THROW 51000, 'Target fact_performance is not empty; initial load only.', 1;
IF EXISTS (SELECT 1 FROM dbo.fact_valorisation) THROW 51000, 'Target fact_valorisation is not empty; initial load only.', 1;
IF NOT EXISTS (SELECT 1 FROM stg.dim_joueur) THROW 51001, 'Empty staging table: dim_joueur', 1;
IF NOT EXISTS (SELECT 1 FROM stg.dim_club) THROW 51001, 'Empty staging table: dim_club', 1;
IF NOT EXISTS (SELECT 1 FROM stg.dim_competition) THROW 51001, 'Empty staging table: dim_competition', 1;
IF NOT EXISTS (SELECT 1 FROM stg.dim_date) THROW 51001, 'Empty staging table: dim_date', 1;
IF NOT EXISTS (SELECT 1 FROM stg.dim_saison) THROW 51001, 'Empty staging table: dim_saison', 1;
IF NOT EXISTS (SELECT 1 FROM stg.fact_performance) THROW 51001, 'Empty staging table: fact_performance', 1;
IF NOT EXISTS (SELECT 1 FROM stg.fact_valorisation) THROW 51001, 'Empty staging table: fact_valorisation', 1;
INSERT dbo.dim_joueur (player_id, nom, date_naissance, pays_naissance, citoyennete, poste, sous_poste, statut_reperage) SELECT player_id, nom, date_naissance, pays_naissance, citoyennete, poste, sous_poste, statut_reperage FROM stg.dim_joueur;
INSERT dbo.dim_club (club_id, nom_club, domestic_competition_id, championnat, pays, est_europeen) SELECT club_id, nom_club, domestic_competition_id, championnat, pays, est_europeen FROM stg.dim_club;
INSERT dbo.dim_competition (competition_id, nom_competition, type_competition, pays, confederation) SELECT competition_id, nom_competition, type_competition, pays, confederation FROM stg.dim_competition;
INSERT dbo.dim_saison (saison, libelle) SELECT saison, libelle FROM stg.dim_saison;
INSERT dbo.dim_date (date_sk, date_complete, annee, trimestre, mois, nom_mois, jour) SELECT date_sk, date_complete, annee, trimestre, mois, nom_mois, jour FROM stg.dim_date;
-- The reporting status lives in DIM_JOUEUR, not redundantly in the fact.
IF EXISTS (SELECT 1 FROM stg.fact_performance f JOIN dbo.dim_joueur j ON j.player_id=f.player_id
 WHERE f.statut_reperage<>j.statut_reperage)
 THROW 51002, 'Player scouting status differs between source fact and dimension.', 1;

INSERT dbo.fact_performance
 (appearance_id, game_id, joueur_sk, club_sk, competition_sk, saison_sk, date_sk,
  minutes_jouees, buts, passes_decisives, cartons_jaunes, cartons_rouges)
SELECT f.appearance_id,f.game_id,j.joueur_sk,c.club_sk,k.competition_sk,s.saison_sk,d.date_sk,
 f.minutes_jouees,f.buts,f.passes_decisives,f.cartons_jaunes,f.cartons_rouges
FROM stg.fact_performance f
JOIN dbo.dim_joueur j ON f.player_id=j.player_id
JOIN dbo.dim_club c ON f.club_id=c.club_id
JOIN dbo.dim_competition k ON f.competition_id=k.competition_id
JOIN dbo.dim_saison s ON f.saison=s.saison
JOIN dbo.dim_date d ON f.date_sk=d.date_sk;

INSERT dbo.fact_valorisation (joueur_sk,date_sk,valeur_marchande_eur)
SELECT j.joueur_sk,d.date_sk,f.valeur_marchande_eur
FROM stg.fact_valorisation f
JOIN dbo.dim_joueur j ON f.player_id=j.player_id
JOIN dbo.dim_date d ON f.date_sk=d.date_sk;
IF (SELECT COUNT_BIG(*) FROM dbo.dim_joueur) <> (SELECT COUNT_BIG(*) FROM stg.dim_joueur) THROW 51003, 'Row reconciliation failed: dim_joueur', 1;
IF (SELECT COUNT_BIG(*) FROM dbo.dim_club) <> (SELECT COUNT_BIG(*) FROM stg.dim_club) THROW 51003, 'Row reconciliation failed: dim_club', 1;
IF (SELECT COUNT_BIG(*) FROM dbo.dim_competition) <> (SELECT COUNT_BIG(*) FROM stg.dim_competition) THROW 51003, 'Row reconciliation failed: dim_competition', 1;
IF (SELECT COUNT_BIG(*) FROM dbo.dim_date) <> (SELECT COUNT_BIG(*) FROM stg.dim_date) THROW 51003, 'Row reconciliation failed: dim_date', 1;
IF (SELECT COUNT_BIG(*) FROM dbo.dim_saison) <> (SELECT COUNT_BIG(*) FROM stg.dim_saison) THROW 51003, 'Row reconciliation failed: dim_saison', 1;
IF (SELECT COUNT_BIG(*) FROM dbo.fact_performance) <> (SELECT COUNT_BIG(*) FROM stg.fact_performance) THROW 51003, 'Row reconciliation failed: fact_performance', 1;
IF (SELECT COUNT_BIG(*) FROM dbo.fact_valorisation) <> (SELECT COUNT_BIG(*) FROM stg.fact_valorisation) THROW 51003, 'Row reconciliation failed: fact_valorisation', 1;
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT > 0 ROLLBACK;
 THROW;
END CATCH;
GO
