-- DEMONSTRATION MTI : selectionner un bloc, puis F5
USE DW_MoroccanTalent;

-- 1. Les meilleurs buteurs
SELECT TOP 5 j.nom, COUNT(*) AS apparitions, SUM(f.buts) AS buts, SUM(f.passes_decisives) AS passes
FROM dbo.fact_performance f
JOIN dbo.dim_joueur j ON j.joueur_sk = f.joueur_sk
GROUP BY j.nom
ORDER BY buts DESC;

-- 2. Un match de Hakimi : le fait relie a ses dimensions
SELECT j.nom, c.nom_club, d.date_complete, f.minutes_jouees, f.buts
FROM dbo.fact_performance f
JOIN dbo.dim_joueur j ON j.joueur_sk = f.joueur_sk
JOIN dbo.dim_club   c ON c.club_sk   = f.club_sk
JOIN dbo.dim_date   d ON d.date_sk   = f.date_sk
WHERE j.nom = 'Achraf Hakimi' AND f.date_sk = 20251025;

-- 3. Le volume des deux tables de faits
SELECT 'fact_performance' AS table_faits, COUNT(*) AS lignes FROM dbo.fact_performance
UNION ALL
SELECT 'fact_valorisation', COUNT(*) FROM dbo.fact_valorisation;
