/* 09_Validation.sql — recette technique du Data Warehouse V2 (lecture seule).
   Résultat : Test | Attendu | Obtenu | Statut | Commentaire. Les volumes attendus valent pour le snapshot du 22/12/2026. */
USE DW_MoroccanTalent;
GO
SET NOCOUNT ON;
DECLARE @r TABLE(n INT IDENTITY,famille NVARCHAR(30),test NVARCHAR(120),attendu NVARCHAR(40),obtenu NVARCHAR(40),commentaire NVARCHAR(200));

-- 1. Volumes : référence CSV / staging / DW
INSERT @r SELECT N'Volume',t+N' (DW)',a,o,N'référence : export CSV contrôlé' FROM (VALUES
 (N'dim_joueur','50149',(SELECT COUNT(*) FROM dbo.dim_joueur)),(N'dim_club','796',(SELECT COUNT(*) FROM dbo.dim_club)),
 (N'dim_competition','65',(SELECT COUNT(*) FROM dbo.dim_competition)),(N'dim_date','9665',(SELECT COUNT(*) FROM dbo.dim_date)),
 (N'dim_saison','18',(SELECT COUNT(*) FROM dbo.dim_saison)),(N'fact_performance','22263',(SELECT COUNT(*) FROM dbo.fact_performance)),
 (N'fact_valorisation','5720',(SELECT COUNT(*) FROM dbo.fact_valorisation))) x(t,a,o);
INSERT @r SELECT N'Volume',t+N' (staging = DW)',a,o,N'' FROM (VALUES
 (N'dim_joueur',(SELECT COUNT(*) FROM stg.dim_joueur),(SELECT COUNT(*) FROM dbo.dim_joueur)),(N'dim_club',(SELECT COUNT(*) FROM stg.dim_club),(SELECT COUNT(*) FROM dbo.dim_club)),
 (N'dim_competition',(SELECT COUNT(*) FROM stg.dim_competition),(SELECT COUNT(*) FROM dbo.dim_competition)),(N'dim_date',(SELECT COUNT(*) FROM stg.dim_date),(SELECT COUNT(*) FROM dbo.dim_date)),
 (N'dim_saison',(SELECT COUNT(*) FROM stg.dim_saison),(SELECT COUNT(*) FROM dbo.dim_saison)),(N'fact_performance',(SELECT COUNT(*) FROM stg.fact_performance),(SELECT COUNT(*) FROM dbo.fact_performance)),
 (N'fact_valorisation',(SELECT COUNT(*) FROM stg.fact_valorisation),(SELECT COUNT(*) FROM dbo.fact_valorisation))) x(t,a,o);

-- 2. Contenu : chaque ligne de staging se retrouve à l'identique dans le DW (clés résolues), et réciproquement
INSERT @r SELECT N'Contenu',N'fact_performance : lignes différentes staging/DW','0',COUNT(*),N'comparaison de toutes les colonnes, dans les deux sens' FROM (
 (SELECT appearance_id,game_id,player_id,club_id,competition_id,saison,date_sk,minutes_jouees,buts,passes_decisives,cartons_jaunes,cartons_rouges FROM stg.fact_performance
  EXCEPT SELECT f.appearance_id,f.game_id,j.player_id,c.club_id,k.competition_id,s.saison,f.date_sk,f.minutes_jouees,f.buts,f.passes_decisives,f.cartons_jaunes,f.cartons_rouges
  FROM dbo.fact_performance f JOIN dbo.dim_joueur j ON j.joueur_sk=f.joueur_sk JOIN dbo.dim_club c ON c.club_sk=f.club_sk JOIN dbo.dim_competition k ON k.competition_sk=f.competition_sk JOIN dbo.dim_saison s ON s.saison_sk=f.saison_sk)
 UNION ALL
 (SELECT f.appearance_id,f.game_id,j.player_id,c.club_id,k.competition_id,s.saison,f.date_sk,f.minutes_jouees,f.buts,f.passes_decisives,f.cartons_jaunes,f.cartons_rouges
  FROM dbo.fact_performance f JOIN dbo.dim_joueur j ON j.joueur_sk=f.joueur_sk JOIN dbo.dim_club c ON c.club_sk=f.club_sk JOIN dbo.dim_competition k ON k.competition_sk=f.competition_sk JOIN dbo.dim_saison s ON s.saison_sk=f.saison_sk
  EXCEPT SELECT appearance_id,game_id,player_id,club_id,competition_id,saison,date_sk,minutes_jouees,buts,passes_decisives,cartons_jaunes,cartons_rouges FROM stg.fact_performance)) d;
INSERT @r SELECT N'Contenu',N'fact_valorisation : lignes différentes staging/DW','0',COUNT(*),N'dans les deux sens' FROM (
 (SELECT player_id,date_sk,valeur_marchande_eur FROM stg.fact_valorisation EXCEPT SELECT j.player_id,f.date_sk,f.valeur_marchande_eur FROM dbo.fact_valorisation f JOIN dbo.dim_joueur j ON j.joueur_sk=f.joueur_sk)
 UNION ALL
 (SELECT j.player_id,f.date_sk,f.valeur_marchande_eur FROM dbo.fact_valorisation f JOIN dbo.dim_joueur j ON j.joueur_sk=f.joueur_sk EXCEPT SELECT player_id,date_sk,valeur_marchande_eur FROM stg.fact_valorisation)) d;
INSERT @r SELECT N'Contenu',N'dim_joueur : lignes différentes staging/DW','0',COUNT(*),N'' FROM (SELECT player_id,nom,date_naissance,pays_naissance,citoyennete,poste,sous_poste,statut_reperage FROM stg.dim_joueur EXCEPT SELECT player_id,nom,date_naissance,pays_naissance,citoyennete,poste,sous_poste,statut_reperage FROM dbo.dim_joueur) d;
INSERT @r SELECT N'Contenu',N'dim_club : lignes différentes staging/DW','0',COUNT(*),N'' FROM (SELECT club_id,nom_club,domestic_competition_id,championnat,pays,est_europeen FROM stg.dim_club EXCEPT SELECT club_id,nom_club,domestic_competition_id,championnat,pays,est_europeen FROM dbo.dim_club) d;
INSERT @r SELECT N'Contenu',N'dim_competition : lignes différentes staging/DW','0',COUNT(*),N'' FROM (SELECT competition_id,nom_competition,type_competition,pays,confederation FROM stg.dim_competition EXCEPT SELECT competition_id,nom_competition,type_competition,pays,confederation FROM dbo.dim_competition) d;

-- 3. Schéma
INSERT @r SELECT N'Schéma',N'PK de fact_performance',N'5 colonnes',CONCAT(COUNT(*),N' colonnes'),N'joueur, club, competition, date, saison' FROM sys.index_columns ic JOIN sys.indexes i ON i.object_id=ic.object_id AND i.index_id=ic.index_id WHERE i.is_primary_key=1 AND i.object_id=OBJECT_ID('dbo.fact_performance');
INSERT @r SELECT N'Schéma',N'PK de fact_valorisation',N'2 colonnes',CONCAT(COUNT(*),N' colonnes'),N'joueur, date' FROM sys.index_columns ic JOIN sys.indexes i ON i.object_id=ic.object_id AND i.index_id=ic.index_id WHERE i.is_primary_key=1 AND i.object_id=OBJECT_ID('dbo.fact_valorisation');
INSERT @r SELECT N'Schéma',N'Anciennes clés performance_sk / valorisation_sk','0',COUNT(*),N'supprimées par la migration' FROM sys.columns WHERE name IN('performance_sk','valorisation_sk') AND object_id IN(OBJECT_ID('dbo.fact_performance'),OBJECT_ID('dbo.fact_valorisation'));
INSERT @r SELECT N'Schéma',N'Clés étrangères actives et vérifiées','7',COUNT(*),N'' FROM sys.foreign_keys WHERE schema_id=SCHEMA_ID('dbo') AND is_disabled=0 AND is_not_trusted=0;
INSERT @r SELECT N'Schéma',N'Relations directes entre les deux faits','0',COUNT(*),N'' FROM sys.foreign_keys WHERE parent_object_id IN(OBJECT_ID('dbo.fact_performance'),OBJECT_ID('dbo.fact_valorisation')) AND referenced_object_id IN(OBJECT_ID('dbo.fact_performance'),OBJECT_ID('dbo.fact_valorisation'));
INSERT @r SELECT N'Schéma',N'Contraintes CHECK actives et vérifiées','6',COUNT(*),N'' FROM sys.check_constraints WHERE schema_id=SCHEMA_ID('dbo') AND is_disabled=0 AND is_not_trusted=0;

-- 4. Unicité et intégrité (recalculées)
INSERT @r SELECT N'Unicité',N'Doublons joueur-match','0',COUNT(*),N'' FROM(SELECT 1 x FROM dbo.fact_performance GROUP BY joueur_sk,game_id HAVING COUNT(*)>1) d;
INSERT @r SELECT N'Unicité',N'Doublons joueur-date (valorisation)','0',COUNT(*),N'' FROM(SELECT 1 x FROM dbo.fact_valorisation GROUP BY joueur_sk,date_sk HAVING COUNT(*)>1) d;
INSERT @r SELECT N'Unicité',N'Doublons de clés métier (5 dimensions)','0',SUM(n),N'' FROM(
 SELECT COUNT(*)-COUNT(DISTINCT player_id) n FROM dbo.dim_joueur UNION ALL SELECT COUNT(*)-COUNT(DISTINCT club_id) FROM dbo.dim_club UNION ALL SELECT COUNT(*)-COUNT(DISTINCT competition_id) FROM dbo.dim_competition
 UNION ALL SELECT COUNT(*)-COUNT(DISTINCT date_complete) FROM dbo.dim_date UNION ALL SELECT COUNT(*)-COUNT(DISTINCT saison) FROM dbo.dim_saison) d;
INSERT @r SELECT N'Intégrité',N'Références orphelines des faits','0',
 (SELECT COUNT(*) FROM dbo.fact_performance f WHERE NOT EXISTS(SELECT 1 FROM dbo.dim_joueur d WHERE d.joueur_sk=f.joueur_sk) OR NOT EXISTS(SELECT 1 FROM dbo.dim_club d WHERE d.club_sk=f.club_sk) OR NOT EXISTS(SELECT 1 FROM dbo.dim_competition d WHERE d.competition_sk=f.competition_sk) OR NOT EXISTS(SELECT 1 FROM dbo.dim_date d WHERE d.date_sk=f.date_sk) OR NOT EXISTS(SELECT 1 FROM dbo.dim_saison d WHERE d.saison_sk=f.saison_sk))
 +(SELECT COUNT(*) FROM dbo.fact_valorisation f WHERE NOT EXISTS(SELECT 1 FROM dbo.dim_joueur d WHERE d.joueur_sk=f.joueur_sk) OR NOT EXISTS(SELECT 1 FROM dbo.dim_date d WHERE d.date_sk=f.date_sk)),N'';

-- 5. Mesures et dates
INSERT @r SELECT N'Mesures',N'Mesures négatives','0',(SELECT COUNT(*) FROM dbo.fact_performance WHERE minutes_jouees<0 OR buts<0 OR passes_decisives<0 OR cartons_jaunes<0 OR cartons_rouges<0)+(SELECT COUNT(*) FROM dbo.fact_valorisation WHERE valeur_marchande_eur<0),N'';
INSERT @r SELECT N'Mesures',N'Apparitions de plus de 120 minutes','0',COUNT(*),N'' FROM dbo.fact_performance WHERE minutes_jouees>120;
INSERT @r SELECT N'Mesures',N'Total des minutes','1442971',SUM(CONVERT(BIGINT,minutes_jouees)),N'' FROM dbo.fact_performance;
INSERT @r SELECT N'Mesures',N'Total des buts','2651',SUM(buts),N'' FROM dbo.fact_performance;
INSERT @r SELECT N'Mesures',N'Total des passes décisives','2183',SUM(passes_decisives),N'' FROM dbo.fact_performance;
INSERT @r SELECT N'Mesures',N'Cartons jaunes','3280',SUM(cartons_jaunes),N'' FROM dbo.fact_performance;
INSERT @r SELECT N'Mesures',N'Cartons rouges','97',SUM(cartons_rouges),N'' FROM dbo.fact_performance;
INSERT @r SELECT N'Dates',N'Jours manquants dans le calendrier','0',DATEDIFF(DAY,MIN(date_complete),MAX(date_complete))+1-COUNT(*),CONCAT(MIN(date_complete),N' à ',MAX(date_complete)) FROM dbo.dim_date;
INSERT @r SELECT N'Dates',N'date_sk différent de date_complete','0',COUNT(*),N'' FROM dbo.dim_date WHERE date_sk<>CONVERT(INT,CONVERT(CHAR(8),date_complete,112));

-- 6. Périmètre métier
INSERT @r SELECT N'Métier',N'Profils liés au Maroc','387',COUNT(*),N'citoyenneté, naissance, ou les deux' FROM dbo.dim_joueur WHERE statut_reperage<>N'Non identifié';
INSERT @r SELECT N'Métier',N'Joueurs distincts dans fact_performance','278',COUNT(DISTINCT joueur_sk),N'' FROM dbo.fact_performance;
INSERT @r SELECT N'Métier',N'Joueurs distincts dans fact_valorisation','357',COUNT(DISTINCT joueur_sk),N'' FROM dbo.fact_valorisation;
INSERT @r SELECT N'Métier',N'Faits de joueurs « Non identifié »','0',(SELECT COUNT(*) FROM dbo.fact_performance f JOIN dbo.dim_joueur j ON j.joueur_sk=f.joueur_sk WHERE j.statut_reperage=N'Non identifié')+(SELECT COUNT(*) FROM dbo.fact_valorisation f JOIN dbo.dim_joueur j ON j.joueur_sk=f.joueur_sk WHERE j.statut_reperage=N'Non identifié'),N'';
INSERT @r SELECT N'Métier',N'Apparitions hors clubs classés européens','0',COUNT(*),N'club de l''apparition' FROM dbo.fact_performance f JOIN dbo.dim_club c ON c.club_sk=f.club_sk WHERE ISNULL(c.est_europeen,0)=0;
INSERT @r SELECT N'Anomalie connue',N'Clubs sans championnat (code COL1)','20',COUNT(*),N'attributs laissés NULL : rien n''est inventé' FROM dbo.dim_club WHERE championnat IS NULL AND pays IS NULL AND est_europeen IS NULL AND domestic_competition_id=N'COL1';
INSERT @r SELECT N'Anomalie connue',N'Clubs sans championnat, autre code','0',COUNT(*),N'' FROM dbo.dim_club WHERE (championnat IS NULL OR pays IS NULL OR est_europeen IS NULL) AND domestic_competition_id<>N'COL1';
INSERT @r SELECT N'Anomalie connue',N'Apparitions touchées par COL1','0',COUNT(*),N'' FROM dbo.fact_performance f JOIN dbo.dim_club c ON c.club_sk=f.club_sk WHERE c.domestic_competition_id=N'COL1';

SELECT famille AS Famille,test AS Test,attendu AS Attendu,obtenu AS Obtenu,IIF(attendu=obtenu,'PASS','FAIL') AS Statut,commentaire AS Commentaire FROM @r ORDER BY n;
IF EXISTS(SELECT 1 FROM @r WHERE attendu<>ISNULL(obtenu,N'')) THROW 54001,N'Au moins un test en échec.',1;
GO
