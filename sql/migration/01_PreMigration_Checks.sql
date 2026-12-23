/* 01_PreMigration_Checks.sql — contrôles préalables à la migration V1 -> V2.
   Lecture seule. Ne modifie ni table ni donnée. Un FAIL interdit la migration. */
USE DW_MoroccanTalent;
GO
SET NOCOUNT ON;

IF COL_LENGTH('dbo.fact_performance','performance_sk') IS NULL OR COL_LENGTH('dbo.fact_valorisation','valorisation_sk') IS NULL
    THROW 52001, N'Schéma V1 non détecté : performance_sk ou valorisation_sk absente (migration déjà faite ?).', 1;

DECLARE @r TABLE (n INT IDENTITY, test NVARCHAR(140), attendu NVARCHAR(40), obtenu NVARCHAR(200), statut VARCHAR(12));

-- A. Unicité des futures clés primaires composites
INSERT @r SELECT N'Doublons sur (joueur, club, competition, date, saison)', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM (SELECT 1 x FROM dbo.fact_performance GROUP BY joueur_sk,club_sk,competition_sk,date_sk,saison_sk HAVING COUNT(*)>1) d;
INSERT @r SELECT N'Doublons sur (joueur, match)', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM (SELECT 1 x FROM dbo.fact_performance GROUP BY joueur_sk,game_id HAVING COUNT(*)>1) d;
INSERT @r SELECT N'Doublons sur appearance_id', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM (SELECT 1 x FROM dbo.fact_performance GROUP BY appearance_id HAVING COUNT(*)>1) d;
INSERT @r SELECT N'Doublons sur valorisation (joueur, date)', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM (SELECT 1 x FROM dbo.fact_valorisation GROUP BY joueur_sk,date_sk HAVING COUNT(*)>1) d;

-- B. NULL dans les futures clés
INSERT @r SELECT N'NULL dans les clés de fact_performance', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM dbo.fact_performance WHERE joueur_sk IS NULL OR club_sk IS NULL OR competition_sk IS NULL OR date_sk IS NULL OR saison_sk IS NULL OR game_id IS NULL OR appearance_id IS NULL;
INSERT @r SELECT N'NULL dans les clés de fact_valorisation', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM dbo.fact_valorisation WHERE joueur_sk IS NULL OR date_sk IS NULL;

-- C. Clés étrangères orphelines (recalculées, sans se fier aux contraintes)
INSERT @r SELECT N'Lignes orphelines de fact_performance', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM dbo.fact_performance f
LEFT JOIN dbo.dim_joueur j ON j.joueur_sk=f.joueur_sk LEFT JOIN dbo.dim_club c ON c.club_sk=f.club_sk
LEFT JOIN dbo.dim_competition k ON k.competition_sk=f.competition_sk LEFT JOIN dbo.dim_date d ON d.date_sk=f.date_sk
LEFT JOIN dbo.dim_saison s ON s.saison_sk=f.saison_sk
WHERE j.joueur_sk IS NULL OR c.club_sk IS NULL OR k.competition_sk IS NULL OR d.date_sk IS NULL OR s.saison_sk IS NULL;
INSERT @r SELECT N'Lignes orphelines de fact_valorisation', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM dbo.fact_valorisation f LEFT JOIN dbo.dim_joueur j ON j.joueur_sk=f.joueur_sk LEFT JOIN dbo.dim_date d ON d.date_sk=f.date_sk
WHERE j.joueur_sk IS NULL OR d.date_sk IS NULL;

-- D. Dépendances aux anciennes clés techniques
INSERT @r SELECT N'Clés étrangères visant les anciennes clés', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM sys.foreign_key_columns WHERE COL_NAME(referenced_object_id,referenced_column_id) IN ('performance_sk','valorisation_sk');
INSERT @r SELECT N'Vues, procédures ou fonctions les utilisant', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM sys.sql_modules WHERE definition LIKE '%performance[_]sk%' OR definition LIKE '%valorisation[_]sk%';
INSERT @r SELECT N'Index (hors clé primaire) les utilisant', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM sys.index_columns ic JOIN sys.indexes i ON i.object_id=ic.object_id AND i.index_id=ic.index_id
WHERE i.is_primary_key=0 AND COL_NAME(ic.object_id,ic.column_id) IN ('performance_sk','valorisation_sk');

-- E. Types : une FK doit avoir exactement le type de la PK visée
INSERT @r SELECT N'FK dont le type diffère de la PK visée', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM sys.foreign_key_columns fc
JOIN sys.columns a ON a.object_id=fc.parent_object_id AND a.column_id=fc.parent_column_id
JOIN sys.columns b ON b.object_id=fc.referenced_object_id AND b.column_id=fc.referenced_column_id
WHERE a.system_type_id<>b.system_type_id OR a.max_length<>b.max_length;
INSERT @r SELECT N'Contraintes désactivées ou non vérifiées', N'0', COUNT(*), IIF(COUNT(*)=0,'PASS','FAIL')
FROM (SELECT is_disabled,is_not_trusted FROM sys.foreign_keys UNION ALL SELECT is_disabled,is_not_trusted FROM sys.check_constraints) x
WHERE is_disabled=1 OR is_not_trusted=1;

SELECT n, test, attendu, obtenu, statut FROM @r ORDER BY n;

-- Inventaire avant migration
SELECT t.name AS table_dbo, SUM(p.rows) AS lignes FROM sys.tables t JOIN sys.partitions p ON p.object_id=t.object_id AND p.index_id IN (0,1)
WHERE t.schema_id=SCHEMA_ID('dbo') GROUP BY t.name ORDER BY t.name;
SELECT type_desc, name FROM sys.objects WHERE type IN ('V','P','FN','IF','TF','TR') AND is_ms_shipped=0;

IF EXISTS (SELECT 1 FROM @r WHERE statut='FAIL') THROW 52002, N'Précontrôles en échec : ne pas migrer.', 1;
PRINT N'Précontrôles réussis. Étape suivante : 02_Backup_Instructions.sql';
GO
