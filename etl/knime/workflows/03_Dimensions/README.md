# 03_Dimensions

## Workflow livré

Fichier : [`03_Dimensions.knwf`](../03_Dimensions.knwf), 35 nœuds, exécuté.

| Table | Lignes | Clé métier |
|---|---:|---|
| `dim_joueur` | 50 149 | `player_id` |
| `dim_club` | 796 | `club_id` |
| `dim_competition` | 65 | `competition_id` |
| `dim_date` | 9 665 | `date_sk` (entier yyyyMMdd, clé de comparaison locale) |
| `dim_saison` | 18 | `saison` |

- `dim_joueur.statut_reperage` distingue citoyenneté marocaine, naissance au Maroc (à vérifier), les deux, ou « Non identifié ».
- `dim_club.est_europeen` vient de la confédération du championnat domestique : `europa` donne 1 ; `afrika`, `asien`, `amerika`, etc. donnent 0 ; vide si inconnue. **Écart avec la règle métier 9** : voir [Point à trancher](../README.md#point-à-trancher--turquie-et-russie).
- Les bornes de `dim_date` (2000-01-20 et 2026-07-06) sont saisies dans `Date&Time Range Creator`. Les `GroupBy` de contrôle affichent les dates min/max ; si les CSV changent, comparer et corriger les bornes.
- Aucune clé technique SQL n'est générée.

## Spécification initiale (16 décembre 2026)

Conservée comme référence : le workflow livré s'en écarte là où la section précédente l'indique. Les identifiants de nœuds ci-dessous ne sont pas ceux du fichier `.knwf`.

Entrées : clean_players, clean_clubs, clean_competitions, clean_games, clean_player_valuations. Sorties de référence : cinq dimensions par clés métier. Le renommage physique reste bloqué jusqu'au DDL.

| ID / nœud exact | Configuration | Connexions |
|---|---|---|
| D01 Table Reader (cinq instances) | chaque clean_<table>.table | vers branches ci-dessous |
| D02 Column Filter | players : colonnes utiles observées + player_id + pays + traçabilité | players → D02 → D03 |
| D03 String Manipulation (deux instances) | trim/lower des pays ; tokeniser les séparateurs pour comparer des jetons complets | → D04 |
| D04 Rule Engine (trois instances) | citoyenneté Maroc, naissance Maroc, union ; règles de jetons exacts de Python | → D05 |
| D05 Table Writer | reference_DimJoueur.table | fin joueur |
| D06 Table Creator | liste explicite EUROPE et REVIEW copiée du moteur ; une ligne par pays normalisé | → D08 droite |
| D07 String Manipulation | competitions.country_name en trim/lower | competitions → D07 → D08 gauche |
| D08 motif J | pays → périmètre ; non-appariés non vides = OUTSIDE_OR_UNMAPPED, vides = UNKNOWN | → D09 |
| D09 Table Writer | reference_DimCompetition.table | fin compétition |
| D10 motif J | clubs.domestic_competition_id → competitions.competition_id | clubs + D08 → D10 |
| D11 Table Writer | reference_DimClub.table avec europe_scope ; pas d'inférence historique de championnat | D10 → D11 |
| D12 Column Filter + Concatenate | sélectionner date dans games et valuations puis concaténer les deux colonnes Local Date | → D13 |
| D13 GroupBy | sans groupe ; min et max date | → D14 |
| D14 Table Row to Variable | min/max comme variables | → D15 variables |
| D15 Create Date&Time Range | début min, fin max incluses, pas 1 jour ; ne pas exécuter si aucune date | → D16 |
| D16 Extract Date&Time Fields | année, mois, jour ; date entière en clé métier | → D17 |
| D17 Table Writer | reference_DimDate.table | fin date |
| D18 Column Filter + Duplicate Row Filter | games.season seulement ; valeurs distinctes non nulles | games → D18 → D19 |
| D19 Table Writer | reference_DimSaison.table | fin saison |

La table pays est un parent unique pour D08, mais les pays non appariés ne sont pas des rejets : adapter J5/J6 pour les conserver avec leur statut. Pour le repérage des nationalités multiples, `String Manipulation` peut remplacer `[;,/|]` par un séparateur unique puis `Rule Engine` utiliser une regex bornée aux jetons ; vérifier avec `Comoros`, `France; Morocco`, `Maroc` et les valeurs manquantes.

Après validation du DDL uniquement : `Column Rename` et `Column Filter` selon chaque attribut du mapping ; `DB Query Reader` pour les clés existantes et motif J pour contrôler leur unicité. La génération d'identités est réservée au chargement SQL autorisé, suivie de leur relecture. Ni `Counter Generation` ni un ordre de tri local ne constituent une clé technique persistante.
