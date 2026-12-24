# Architecture et modèle dimensionnel

![Chaîne de traitement](architecture_globale.png)

KNIME prépare les données et remplit le staging. SQL Server attribue les clés techniques, contrôle et stocke. Power BI importe les sept tables `dbo` et calcule les KPI.

## Pourquoi une constellation

Le projet mesure deux processus dont le grain diffère : jouer un match et recevoir une estimation de valeur. Une seule table de faits répéterait chaque valeur pour chaque match. Deux faits partagent donc les dimensions joueur et date, sans relation directe entre eux.

| Table | Grain | Lignes |
|---|---|---:|
| `fact_performance` | un joueur dans un match | 22 263 |
| `fact_valorisation` | une estimation par joueur et par date | 5 720 |
| `dim_joueur` | un joueur | 50 149 |
| `dim_club` | un club | 796 |
| `dim_competition` | une compétition | 65 |
| `dim_date` | un jour, du 20/01/2000 au 06/07/2026 | 9 665 |
| `dim_saison` | une saison | 18 |

## Schéma logique

![Schéma logique](schema_logique.png)

## Schéma physique

![Schéma physique](schema_physique.png)

## Clés

![Clés primaires et étrangères](schema_pk_fk.png)

| Fait | Clé primaire | Autres unicités |
|---|---|---|
| `fact_performance` | `joueur_sk, club_sk, competition_sk, date_sk, saison_sk` | `appearance_id` ; `joueur_sk, game_id` |
| `fact_valorisation` | `joueur_sk, date_sk` | – |

La clé composite de `fact_performance` suppose qu’un joueur ne joue pas deux matchs le même jour, pour le même club et dans la même compétition. C’est vrai sur les 22 263 lignes. Si un futur fichier contredit cette règle, le chargement s’arrête et rien n’est écrit.

## Choix de conception

| Choix | Raison |
|---|---|
| Clés techniques attribuées par SQL Server | Une relance de KNIME ne change pas les relations |
| Club de l’apparition, pas le club actuel | Le club actuel fausserait l’historique |
| `fact_valorisation` sans club | La source ne garantit pas le club à la date de l’estimation |
| `game_id` conservé dans le fait | Il identifie le match sans créer une dimension vide |
| Saison séparée de la date | Une saison couvre deux années civiles |
| `domestic_competition_id` sans clé étrangère | Le code `COL1` (20 clubs) n’existe pas dans la source des compétitions |
| Dimensions en SCD type 1 | Une correction remplace l’ancienne valeur ; la source ne date pas les changements |

## Du modèle V1 au modèle V2

Le modèle V1 de la branche `feature/data-warehouse` utilisait `performance_sk` et `valorisation_sk` comme clés primaires. La V2 les remplace par les clés composites demandées. Les scripts V1 (`sql/01` à `sql/07`) sont conservés. [`sql/migration/`](../../sql/migration/) convertit une base V1 sans supprimer de ligne et archive les anciennes clés dans le schéma `mig`.

Détail des colonnes : [dictionnaire de données](../data_dictionary/dictionnaire_donnees.md). Tests : [rapport de validation](../validation/rapport_validation_sql.md).
