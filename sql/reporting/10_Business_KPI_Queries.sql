/* 10_Business_KPI_Queries.sql — valeurs SQL de référence des 15 KPI (à comparer aux mesures DAX).
   Filtres facultatifs : NULL = pas de filtre. Mêmes conventions que bi/dax/README.md :
   - date d'analyse D = @fin, ou la dernière valorisation du DW ;
   - valeur en vigueur = dernière estimation du joueur dans les 12 mois précédant D (une seule par joueur) ;
   - évolution = même cohorte de joueurs, valeur en vigueur à D et à D - 12 mois. */
USE DW_MoroccanTalent;
GO
SET NOCOUNT ON;
DECLARE @joueur NVARCHAR(150)=NULL,@saison SMALLINT=NULL,@poste NVARCHAR(80)=NULL,@debut DATE=NULL,@fin DATE=NULL;
-- Paramètres transmis par le script de recette : ne pas déplacer la ligne suivante
--PARAMETRES--
DECLARE @D DATE=(SELECT MAX(d.date_complete) FROM dbo.fact_valorisation v JOIN dbo.dim_date d ON d.date_sk=v.date_sk);
IF @fin<@D SET @D=@fin;
DECLARE @D0 DATE=DATEADD(MONTH,-12,@D);

SELECT f.*,j.nom INTO #p FROM dbo.fact_performance f JOIN dbo.dim_joueur j ON j.joueur_sk=f.joueur_sk JOIN dbo.dim_saison s ON s.saison_sk=f.saison_sk JOIN dbo.dim_date d ON d.date_sk=f.date_sk
WHERE (@joueur IS NULL OR j.nom=@joueur) AND (@saison IS NULL OR s.saison=@saison) AND (@poste IS NULL OR j.poste=@poste)
  AND (@debut IS NULL OR d.date_complete>=@debut) AND (@fin IS NULL OR d.date_complete<=@fin);
SELECT v.joueur_sk,d.date_complete dt,v.valeur_marchande_eur val INTO #v FROM dbo.fact_valorisation v JOIN dbo.dim_joueur j ON j.joueur_sk=v.joueur_sk JOIN dbo.dim_date d ON d.date_sk=v.date_sk
WHERE (@joueur IS NULL OR j.nom=@joueur) AND (@poste IS NULL OR j.poste=@poste);

SELECT joueur_sk,val INTO #fin FROM(SELECT *,ROW_NUMBER() OVER(PARTITION BY joueur_sk ORDER BY dt DESC) r FROM #v WHERE dt<=@D  AND dt>DATEADD(MONTH,-12,@D))  x WHERE r=1;
SELECT joueur_sk,val INTO #deb FROM(SELECT *,ROW_NUMBER() OVER(PARTITION BY joueur_sk ORDER BY dt DESC) r FROM #v WHERE dt<=@D0 AND dt>DATEADD(MONTH,-12,@D0)) x WHERE r=1;
SELECT joueur_sk,val INTO #der FROM(SELECT *,ROW_NUMBER() OVER(PARTITION BY joueur_sk ORDER BY dt DESC) r FROM #v WHERE dt<=@D) x WHERE r=1;

SELECT kpi AS KPI,nom AS Mesure,valeur AS Valeur FROM(
 SELECT 1 kpi,N'Joueurs actifs' nom,CONVERT(FLOAT,COUNT(DISTINCT joueur_sk)) valeur FROM #p
 UNION ALL SELECT 2,N'Apparitions',COUNT(*) FROM #p
 UNION ALL SELECT 3,N'Minutes jouées',SUM(CONVERT(FLOAT,minutes_jouees)) FROM #p
 UNION ALL SELECT 4,N'Minutes par apparition',SUM(CONVERT(FLOAT,minutes_jouees))/NULLIF(COUNT(*),0) FROM #p
 UNION ALL SELECT 5,N'Buts',SUM(buts) FROM #p
 UNION ALL SELECT 6,N'Passes décisives',SUM(passes_decisives) FROM #p
 UNION ALL SELECT 7,N'Cartons jaunes',SUM(cartons_jaunes) FROM #p
 UNION ALL SELECT 8,N'Cartons rouges',SUM(cartons_rouges) FROM #p
 UNION ALL SELECT 9,N'Buts par 90 min',90.0*SUM(buts)/NULLIF(SUM(CONVERT(FLOAT,minutes_jouees)),0) FROM #p
 UNION ALL SELECT 10,N'Passes décisives par 90 min',90.0*SUM(passes_decisives)/NULLIF(SUM(CONVERT(FLOAT,minutes_jouees)),0) FROM #p
 UNION ALL SELECT 11,N'Dernière valeur marchande',CASE WHEN COUNT(*)=1 THEN CONVERT(FLOAT,MAX(val)) END FROM #der
 UNION ALL SELECT 12,N'Valeur marchande moyenne',AVG(CONVERT(FLOAT,val)) FROM #fin
 UNION ALL SELECT 13,N'Valeur marchande maximale',MAX(CONVERT(FLOAT,val)) FROM #v WHERE dt<=@D AND (@debut IS NULL OR dt>=@debut)
 UNION ALL SELECT 14,N'Valeur marchande totale à date',SUM(CONVERT(FLOAT,val)) FROM #fin
 UNION ALL SELECT 15,N'Évolution de la valeur sur 12 mois',(SUM(CONVERT(FLOAT,f.val))-SUM(CONVERT(FLOAT,d.val)))/NULLIF(SUM(CONVERT(FLOAT,d.val)),0) FROM #fin f JOIN #deb d ON d.joueur_sk=f.joueur_sk WHERE d.val>0
) k ORDER BY kpi;
GO
