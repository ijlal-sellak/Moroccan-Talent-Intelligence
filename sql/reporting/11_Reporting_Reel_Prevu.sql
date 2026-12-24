/* 11 - Reporting Réel / Prévu / Écart, pour un mois et en cumul depuis juillet.
   Lecture seule. Changer @saison et @mois pour une autre période.

   PRÉVU : le projet n'a pas de budget. Le prévu est une référence calculée :
   la moyenne des 3 saisons précédentes, sur le même mois et le même cumul.
   Joueurs actifs : au moins une apparition retenue dans fact_performance.
   Cartons rouges : non exploitables en 2025/26. La source entière n'en contient que 7
   pour cette saison, contre environ 500 les saisons précédentes.
   Valeur : une seule estimation par joueur, la dernière des 12 mois avant la date. */
USE DW_MoroccanTalent;
SET NOCOUNT ON;

DECLARE @saison int = 2025;              -- 2025 = saison 2025/26
DECLARE @mois   int = 5;                 -- mai
DECLARE @date_valeur date = '20260605';  -- date d'analyse du tableau de bord

/* 1. Performance : une ligne par saison et par poste, plus un total (poste = 'Total') */
WITH base AS (
    SELECT s.saison, j.joueur_sk, d.mois,
           CASE WHEN j.poste IN ('Goalkeeper','Defender','Midfield','Attack') THEN j.poste ELSE 'Missing' END AS poste,
           f.minutes_jouees, f.buts, f.passes_decisives, f.cartons_jaunes, f.cartons_rouges
    FROM dbo.fact_performance f
    JOIN dbo.dim_joueur j ON j.joueur_sk = f.joueur_sk
    JOIN dbo.dim_saison s ON s.saison_sk = f.saison_sk
    JOIN dbo.dim_date   d ON d.date_sk   = f.date_sk
    WHERE s.saison BETWEEN @saison - 3 AND @saison
      AND d.date_complete >= DATEFROMPARTS(s.saison, 7, 1)
      AND d.date_complete <= EOMONTH(DATEFROMPARTS(s.saison + CASE WHEN @mois < 7 THEN 1 ELSE 0 END, @mois, 1))
), periodes AS (
    SELECT 'Cumul' AS periode, * FROM base
    UNION ALL
    SELECT 'Mois', * FROM base WHERE mois = @mois
), agregats AS (
    SELECT periode, saison, COALESCE(poste, 'Total') AS poste,
           COUNT(DISTINCT joueur_sk) AS joueurs, COUNT(*) AS apparitions,
           SUM(CAST(minutes_jouees AS int)) AS minutes,
           SUM(CAST(buts AS int)) AS buts, SUM(CAST(passes_decisives AS int)) AS passes,
           SUM(CAST(cartons_jaunes AS int)) AS jaunes, SUM(CAST(cartons_rouges AS int)) AS rouges
    FROM periodes
    GROUP BY GROUPING SETS ((periode, saison, poste), (periode, saison))
), lignes AS (
    SELECT a.periode, a.saison, a.poste, v.indicateur, v.valeur
    FROM agregats a
    CROSS APPLY (VALUES ('joueurs', a.joueurs), ('apparitions', a.apparitions), ('minutes', a.minutes),
                        ('buts', a.buts), ('passes', a.passes), ('jaunes', a.jaunes), ('rouges', a.rouges)) v(indicateur, valeur)
)
SELECT indicateur, poste, periode,
       SUM(CASE WHEN saison = @saison THEN valeur ELSE 0 END) AS reel,
       CAST(SUM(CASE WHEN saison < @saison THEN valeur ELSE 0 END) / 3.0 AS decimal(18,4)) AS prevu
FROM lignes
GROUP BY indicateur, poste, periode
ORDER BY indicateur, poste, periode;

/* 2. Valeur marchande en vigueur à la même date, chaque année */
WITH annees AS (
    SELECT n, DATEADD(year, -n, @date_valeur) AS date_ref FROM (VALUES (0),(1),(2),(3)) v(n)
), derniere AS (
    SELECT a.n, v.joueur_sk, v.valeur_marchande_eur AS valeur,
           ROW_NUMBER() OVER (PARTITION BY a.n, v.joueur_sk ORDER BY d.date_complete DESC) AS rang
    FROM annees a
    JOIN dbo.dim_date d ON d.date_complete <= a.date_ref AND d.date_complete > DATEADD(month, -12, a.date_ref)
    JOIN dbo.fact_valorisation v ON v.date_sk = d.date_sk
)
SELECT COALESCE(j.poste, 'Total') AS poste,
       SUM(CASE WHEN n = 0 THEN 1 ELSE 0 END) AS joueurs_reel,
       CAST(SUM(CASE WHEN n > 0 THEN 1 ELSE 0 END) / 3.0 AS decimal(18,4)) AS joueurs_prevu,
       SUM(CASE WHEN n = 0 THEN valeur ELSE 0 END) AS valeur_reel,
       CAST(SUM(CASE WHEN n > 0 THEN valeur ELSE 0 END) / 3.0 AS decimal(18,2)) AS valeur_prevu
FROM derniere x JOIN dbo.dim_joueur j ON j.joueur_sk = x.joueur_sk
WHERE rang = 1
GROUP BY ROLLUP (j.poste)
ORDER BY poste;
