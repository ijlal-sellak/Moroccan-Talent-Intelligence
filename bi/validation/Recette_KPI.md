# Recette des KPI : SQL Server et Power BI

Exécutée le 23/12/2026 par [`recette_kpi.py`](recette_kpi.py). Les valeurs Power BI viennent du modèle ouvert dans Power BI Desktop, interrogé en DAX ; les valeurs SQL viennent de [`10_Business_KPI_Queries.sql`](../../sql/reporting/10_Business_KPI_Queries.sql).

**165 comparaisons réussies sur 165** : 11 cas, 15 KPI. Tolérance relative : 1e-9.

« Vide » signifie valeur absente. Quand aucune ligne n'existe, SQL compte 0 et Power BI affiche une cellule vide : la recette l'accepte et le signale.

## Sans filtre

| KPI | SQL Server | Power BI | Écart | Statut |
|---|---:|---:|---:|---|
| Joueurs actifs | 278 | 278 | 0 | PASS |
| Apparitions | 22 263 | 22 263 | 0 | PASS |
| Minutes jouées | 1 442 971 | 1 442 971 | 0 | PASS |
| Minutes par apparition | 64,8148 | 64,8148 | 0 | PASS |
| Buts | 2 651 | 2 651 | 0 | PASS |
| Passes décisives | 2 183 | 2 183 | 0 | PASS |
| Cartons jaunes | 3 280 | 3 280 | 0 | PASS |
| Cartons rouges | 97 | 97 | 0 | PASS |
| Buts par 90 min | 0,1653 | 0,1653 | -0 | PASS |
| Passes décisives par 90 min | 0,1362 | 0,1362 | 0 | PASS |
| Dernière valeur marchande | vide | vide | – | PASS |
| Valeur marchande moyenne | 4 911 096,2567 | 4 911 096,2567 | 0 | PASS |
| Valeur marchande maximale | 80 000 000 | 80 000 000 | 0 | PASS |
| Valeur marchande totale à date | 918 375 000 | 918 375 000 | 0 | PASS |
| Évolution sur 12 mois | 0,2 | 0,2 | -0 | PASS |

## Hakim Ziyech (performance et valeurs)

| KPI | SQL Server | Power BI | Écart | Statut |
|---|---:|---:|---:|---|
| Joueurs actifs | 1 | 1 | 0 | PASS |
| Apparitions | 416 | 416 | 0 | PASS |
| Minutes jouées | 30 106 | 30 106 | 0 | PASS |
| Minutes par apparition | 72,3702 | 72,3702 | 0 | PASS |
| Buts | 118 | 118 | 0 | PASS |
| Passes décisives | 138 | 138 | 0 | PASS |
| Cartons jaunes | 56 | 56 | 0 | PASS |
| Cartons rouges | 0 | 0 | 0 | PASS |
| Buts par 90 min | 0,3528 | 0,3528 | 0 | PASS |
| Passes décisives par 90 min | 0,4125 | 0,4125 | -0 | PASS |
| Dernière valeur marchande | 3 000 000 | 3 000 000 | 0 | PASS |
| Valeur marchande moyenne | 3 000 000 | 3 000 000 | 0 | PASS |
| Valeur marchande maximale | 50 000 000 | 50 000 000 | 0 | PASS |
| Valeur marchande totale à date | 3 000 000 | 3 000 000 | 0 | PASS |
| Évolution sur 12 mois | -0,3333 | -0,3333 | 0 | PASS |

## Achraf Hakimi (performance et valeurs)

| KPI | SQL Server | Power BI | Écart | Statut |
|---|---:|---:|---:|---|
| Joueurs actifs | 1 | 1 | 0 | PASS |
| Apparitions | 323 | 323 | 0 | PASS |
| Minutes jouées | 25 564 | 25 564 | 0 | PASS |
| Minutes par apparition | 79,1455 | 79,1455 | -0 | PASS |
| Buts | 46 | 46 | 0 | PASS |
| Passes décisives | 69 | 69 | 0 | PASS |
| Cartons jaunes | 51 | 51 | 0 | PASS |
| Cartons rouges | 2 | 2 | 0 | PASS |
| Buts par 90 min | 0,1619 | 0,1619 | -0 | PASS |
| Passes décisives par 90 min | 0,2429 | 0,2429 | -0 | PASS |
| Dernière valeur marchande | 80 000 000 | 80 000 000 | 0 | PASS |
| Valeur marchande moyenne | 80 000 000 | 80 000 000 | 0 | PASS |
| Valeur marchande maximale | 80 000 000 | 80 000 000 | 0 | PASS |
| Valeur marchande totale à date | 80 000 000 | 80 000 000 | 0 | PASS |
| Évolution sur 12 mois | 0 | 0 | 0 | PASS |

## Joueur avec performance seule : Malcom Edjouma

| KPI | SQL Server | Power BI | Écart | Statut |
|---|---:|---:|---:|---|
| Joueurs actifs | 1 | 1 | 0 | PASS |
| Apparitions | 25 | 25 | 0 | PASS |
| Minutes jouées | 1 106 | 1 106 | 0 | PASS |
| Minutes par apparition | 44,24 | 44,24 | 0 | PASS |
| Buts | 3 | 3 | 0 | PASS |
| Passes décisives | 4 | 4 | 0 | PASS |
| Cartons jaunes | 3 | 3 | 0 | PASS |
| Cartons rouges | 0 | 0 | 0 | PASS |
| Buts par 90 min | 0,2441 | 0,2441 | 0 | PASS |
| Passes décisives par 90 min | 0,3255 | 0,3255 | 0 | PASS |
| Dernière valeur marchande | vide | vide | – | PASS |
| Valeur marchande moyenne | vide | vide | – | PASS |
| Valeur marchande maximale | vide | vide | – | PASS |
| Valeur marchande totale à date | vide | vide | – | PASS |
| Évolution sur 12 mois | vide | vide | – | PASS |

## Joueur avec valorisations seules : Abderrazak Hamdallah

| KPI | SQL Server | Power BI | Écart | Statut |
|---|---:|---:|---:|---|
| Joueurs actifs | 0 | vide | – | PASS (0 en SQL, vide en DAX) |
| Apparitions | 0 | vide | – | PASS (0 en SQL, vide en DAX) |
| Minutes jouées | vide | vide | – | PASS |
| Minutes par apparition | vide | vide | – | PASS |
| Buts | vide | vide | – | PASS |
| Passes décisives | vide | vide | – | PASS |
| Cartons jaunes | vide | vide | – | PASS |
| Cartons rouges | vide | vide | – | PASS |
| Buts par 90 min | vide | vide | – | PASS |
| Passes décisives par 90 min | vide | vide | – | PASS |
| Dernière valeur marchande | 1 000 000 | 1 000 000 | 0 | PASS |
| Valeur marchande moyenne | 1 000 000 | 1 000 000 | 0 | PASS |
| Valeur marchande maximale | 6 500 000 | 6 500 000 | 0 | PASS |
| Valeur marchande totale à date | 1 000 000 | 1 000 000 | 0 | PASS |
| Évolution sur 12 mois | -0,4444 | -0,4444 | 0 | PASS |

## Joueur sans aucun fait : Adil Benzariouh

| KPI | SQL Server | Power BI | Écart | Statut |
|---|---:|---:|---:|---|
| Joueurs actifs | 0 | vide | – | PASS (0 en SQL, vide en DAX) |
| Apparitions | 0 | vide | – | PASS (0 en SQL, vide en DAX) |
| Minutes jouées | vide | vide | – | PASS |
| Minutes par apparition | vide | vide | – | PASS |
| Buts | vide | vide | – | PASS |
| Passes décisives | vide | vide | – | PASS |
| Cartons jaunes | vide | vide | – | PASS |
| Cartons rouges | vide | vide | – | PASS |
| Buts par 90 min | vide | vide | – | PASS |
| Passes décisives par 90 min | vide | vide | – | PASS |
| Dernière valeur marchande | vide | vide | – | PASS |
| Valeur marchande moyenne | vide | vide | – | PASS |
| Valeur marchande maximale | vide | vide | – | PASS |
| Valeur marchande totale à date | vide | vide | – | PASS |
| Évolution sur 12 mois | vide | vide | – | PASS |

## Adil Hermach (poste manquant)

| KPI | SQL Server | Power BI | Écart | Statut |
|---|---:|---:|---:|---|
| Joueurs actifs | 1 | 1 | 0 | PASS |
| Apparitions | 9 | 9 | 0 | PASS |
| Minutes jouées | 611 | 611 | 0 | PASS |
| Minutes par apparition | 67,8889 | 67,8889 | 0 | PASS |
| Buts | 0 | 0 | 0 | PASS |
| Passes décisives | 1 | 1 | 0 | PASS |
| Cartons jaunes | 3 | 3 | 0 | PASS |
| Cartons rouges | 0 | 0 | 0 | PASS |
| Buts par 90 min | 0 | 0 | 0 | PASS |
| Passes décisives par 90 min | 0,1473 | 0,1473 | 0 | PASS |
| Dernière valeur marchande | 350 000 | 350 000 | 0 | PASS |
| Valeur marchande moyenne | vide | vide | – | PASS |
| Valeur marchande maximale | 3 200 000 | 3 200 000 | 0 | PASS |
| Valeur marchande totale à date | vide | vide | – | PASS |
| Évolution sur 12 mois | vide | vide | – | PASS |

## Saison 2022/23

| KPI | SQL Server | Power BI | Écart | Statut |
|---|---:|---:|---:|---|
| Joueurs actifs | 82 | 82 | 0 | PASS |
| Apparitions | 1 796 | 1 796 | 0 | PASS |
| Minutes jouées | 108 290 | 108 290 | 0 | PASS |
| Minutes par apparition | 60,2951 | 60,2951 | -0 | PASS |
| Buts | 190 | 190 | 0 | PASS |
| Passes décisives | 168 | 168 | 0 | PASS |
| Cartons jaunes | 230 | 230 | 0 | PASS |
| Cartons rouges | 17 | 17 | 0 | PASS |
| Buts par 90 min | 0,1579 | 0,1579 | -0 | PASS |
| Passes décisives par 90 min | 0,1396 | 0,1396 | -0 | PASS |
| Dernière valeur marchande | vide | vide | – | PASS |
| Valeur marchande moyenne | 4 911 096,2567 | 4 911 096,2567 | 0 | PASS |
| Valeur marchande maximale | 80 000 000 | 80 000 000 | 0 | PASS |
| Valeur marchande totale à date | 918 375 000 | 918 375 000 | 0 | PASS |
| Évolution sur 12 mois | 0,2 | 0,2 | -0 | PASS |

## Poste : attaquants

| KPI | SQL Server | Power BI | Écart | Statut |
|---|---:|---:|---:|---|
| Joueurs actifs | 100 | 100 | 0 | PASS |
| Apparitions | 8 011 | 8 011 | 0 | PASS |
| Minutes jouées | 459 266 | 459 266 | 0 | PASS |
| Minutes par apparition | 57,3294 | 57,3294 | 0 | PASS |
| Buts | 1 490 | 1 490 | 0 | PASS |
| Passes décisives | 955 | 955 | 0 | PASS |
| Cartons jaunes | 840 | 840 | 0 | PASS |
| Cartons rouges | 22 | 22 | 0 | PASS |
| Buts par 90 min | 0,292 | 0,292 | 0 | PASS |
| Passes décisives par 90 min | 0,1871 | 0,1871 | 0 | PASS |
| Dernière valeur marchande | vide | vide | – | PASS |
| Valeur marchande moyenne | 5 610 384,6154 | 5 610 384,6154 | 0 | PASS |
| Valeur marchande maximale | 50 000 000 | 50 000 000 | 0 | PASS |
| Valeur marchande totale à date | 364 675 000 | 364 675 000 | 0 | PASS |
| Évolution sur 12 mois | 0,2355 | 0,2355 | -0 | PASS |

## Période 01/07/2020 - 30/06/2022

| KPI | SQL Server | Power BI | Écart | Statut |
|---|---:|---:|---:|---|
| Joueurs actifs | 104 | 104 | 0 | PASS |
| Apparitions | 3 500 | 3 500 | 0 | PASS |
| Minutes jouées | 227 055 | 227 055 | 0 | PASS |
| Minutes par apparition | 64,8729 | 64,8729 | -0 | PASS |
| Buts | 412 | 412 | 0 | PASS |
| Passes décisives | 274 | 274 | 0 | PASS |
| Cartons jaunes | 473 | 473 | 0 | PASS |
| Cartons rouges | 17 | 17 | 0 | PASS |
| Buts par 90 min | 0,1633 | 0,1633 | 0 | PASS |
| Passes décisives par 90 min | 0,1086 | 0,1086 | -0 | PASS |
| Dernière valeur marchande | vide | vide | – | PASS |
| Valeur marchande moyenne | 2 131 950,6726 | 2 131 950,6726 | -0 | PASS |
| Valeur marchande maximale | 70 000 000 | 70 000 000 | 0 | PASS |
| Valeur marchande totale à date | 475 425 000 | 475 425 000 | 0 | PASS |
| Évolution sur 12 mois | -0,0547 | -0,0547 | 0 | PASS |

## Milieux, saison 2025/26

| KPI | SQL Server | Power BI | Écart | Statut |
|---|---:|---:|---:|---|
| Joueurs actifs | 42 | 42 | 0 | PASS |
| Apparitions | 785 | 785 | 0 | PASS |
| Minutes jouées | 44 801 | 44 801 | 0 | PASS |
| Minutes par apparition | 57,0713 | 57,0713 | -0 | PASS |
| Buts | 68 | 68 | 0 | PASS |
| Passes décisives | 76 | 76 | 0 | PASS |
| Cartons jaunes | 124 | 124 | 0 | PASS |
| Cartons rouges | 0 | 0 | 0 | PASS |
| Buts par 90 min | 0,1366 | 0,1366 | 0 | PASS |
| Passes décisives par 90 min | 0,1527 | 0,1527 | 0 | PASS |
| Dernière valeur marchande | vide | vide | – | PASS |
| Valeur marchande moyenne | 4 774 583,3333 | 4 774 583,3333 | -0 | PASS |
| Valeur marchande maximale | 50 000 000 | 50 000 000 | 0 | PASS |
| Valeur marchande totale à date | 286 475 000 | 286 475 000 | 0 | PASS |
| Évolution sur 12 mois | 0,3391 | 0,3391 | -0 | PASS |
