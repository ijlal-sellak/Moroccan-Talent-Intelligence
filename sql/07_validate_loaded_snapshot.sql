USE DW_MoroccanTalent;
GO
SET XACT_ABORT ON;
-- Run only after initial snapshot load. Expected rows are archive-specific.
SELECT 'dim_joueur' AS table_name, COUNT_BIG(*) AS actual_rows, 50149 AS expected_rows, CASE WHEN COUNT_BIG(*)=50149 THEN 'PASS' ELSE 'FAIL' END AS status FROM dbo.dim_joueur
UNION ALL
SELECT 'dim_club' AS table_name, COUNT_BIG(*) AS actual_rows, 796 AS expected_rows, CASE WHEN COUNT_BIG(*)=796 THEN 'PASS' ELSE 'FAIL' END AS status FROM dbo.dim_club
UNION ALL
SELECT 'dim_competition' AS table_name, COUNT_BIG(*) AS actual_rows, 65 AS expected_rows, CASE WHEN COUNT_BIG(*)=65 THEN 'PASS' ELSE 'FAIL' END AS status FROM dbo.dim_competition
UNION ALL
SELECT 'dim_date' AS table_name, COUNT_BIG(*) AS actual_rows, 9665 AS expected_rows, CASE WHEN COUNT_BIG(*)=9665 THEN 'PASS' ELSE 'FAIL' END AS status FROM dbo.dim_date
UNION ALL
SELECT 'dim_saison' AS table_name, COUNT_BIG(*) AS actual_rows, 18 AS expected_rows, CASE WHEN COUNT_BIG(*)=18 THEN 'PASS' ELSE 'FAIL' END AS status FROM dbo.dim_saison
UNION ALL
SELECT 'fact_performance' AS table_name, COUNT_BIG(*) AS actual_rows, 22263 AS expected_rows, CASE WHEN COUNT_BIG(*)=22263 THEN 'PASS' ELSE 'FAIL' END AS status FROM dbo.fact_performance
UNION ALL
SELECT 'fact_valorisation' AS table_name, COUNT_BIG(*) AS actual_rows, 5720 AS expected_rows, CASE WHEN COUNT_BIG(*)=5720 THEN 'PASS' ELSE 'FAIL' END AS status FROM dbo.fact_valorisation;
GO
-- Compare source and target measures, independent of surrogate keys.
SELECT 'stg' AS layer, SUM(CONVERT(BIGINT,minutes_jouees)) AS minutes, SUM(CONVERT(BIGINT,buts)) AS goals, SUM(CONVERT(BIGINT,passes_decisives)) AS assists FROM stg.fact_performance
UNION ALL
SELECT 'dbo', SUM(CONVERT(BIGINT,minutes_jouees)),SUM(CONVERT(BIGINT,buts)),SUM(CONVERT(BIGINT,passes_decisives)) FROM dbo.fact_performance;
-- Market value sum is ONLY a technical reconciliation, not a business KPI.
SELECT 'stg' AS layer,SUM(valeur_marchande_eur) AS reconciliation FROM stg.fact_valorisation
UNION ALL SELECT 'dbo',SUM(valeur_marchande_eur) FROM dbo.fact_valorisation;
GO
