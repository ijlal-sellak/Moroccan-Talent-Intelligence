# 02_Data_Quality

## Workflow livré

Fichier : [`02_Data_Quality.knwf`](../02_Data_Quality.knwf), 87 nœuds, exécuté.

Pour chaque source : suppression des espaces de bordure, doublons, unicité des clés, dates, puis `rejection_reason`. `VALID` part vers `clean_<table>`, le reste vers `rejects_<table>`. Les références sont ensuite contrôlées par `Reference Row Splitter` ; les orphelins reçoivent `ORPHAN_REFERENCE` dans `rejects_fk_appearances`, et les autres rejets de référence vont dans `rejects_fk_games` et `rejects_fk_player_valuations`.

| Source | Lignes brutes | Acceptées | Rejetées |
|---|---:|---:|---:|
| players | 50 149 | 50 149 | 0 |
| clubs | 796 | 796 | 0 |
| competitions | 65 | 65 | 0 |
| games | 88 958 | 87 744 | 1 214 (compétition absente) |
| appearances | 1 894 350 | 1 869 461 | 24 889 |
| player_valuations | 656 301 | 656 301 | 0 |

Rejets de `appearances`, dans l'ordre des contrôles : 2 joueurs, 14 200 matchs, 10 687 clubs et 0 compétition introuvables.

Les liaisons de variables de flux (lignes rouges) entre écrivains et lecteurs imposent l'ordre : une table est écrite avant d'être relue. Les conserver.

Non réalisé : `run_id`, rapport Excel des contrôles, contrôle que le club de l'apparition participe au match. Ce dernier point a été vérifié hors KNIME, dans pandas, sur les 22 263 lignes de `fact_performance` : aucun écart.

## Spécification initiale (16 décembre 2026)

Conservée comme référence : le workflow livré s'en écarte là où la section précédente l'indique. Les identifiants de nœuds ci-dessous ne sont pas ceux du fichier `.knwf`.

Entrées : les tables E15 et le statut de schéma. Sorties : `clean_<table>.table`, `rejects_<table>.table`, contrôles agrégés. Exécuter le motif ci-dessous pour chaque source, puis les relations dans l'ordre compétition → club → games → appearances / player_valuations.

| ID / nœud exact | Configuration | Connexions |
|---|---|---|
| Q01 Table Reader | raw_<table>.table | → Q02 |
| Q02 String Manipulation (par colonne) | `strip($col$)` ; conserver copie brute pour les rejets ; IDs : regex selon les règles Python sans conversion flottante | → Q03 |
| Q03 Missing Value | remplacer seulement les textes descriptifs optionnels si une règle validée l'exige ; par défaut garder manquants. Jamais zéro pour mesures ou clés | → Q04 |
| Q04 Duplicate Row Filter | comparer toutes colonnes métier, exclure source_row/source_file/run_id ; première occurrence conservée | → Q05 ; branche copies → R |
| Q05 GroupBy | clé candidate ; Count des lignes distinctes de Q04 | Q04 → Q05 → Q06 droite |
| Q06 Joiner | Q04 LEFT OUTER Q05 sur clé ; Q05 est unique par construction | → Q07 |
| Q07 Rule Engine | clé manquante ou count > 1 → KEY_CONFLICT ; sinon VALID | → Q08 |
| Q08 Rule-based Row Splitter | VALID vers conversion ; le reste → R | → Q09 |
| Q09 String to Date&Time | colonnes date, date_of_birth, *_date ; format ISO du snapshot, sortie Local Date ; échec → missing en conservant brut | → Q10 |
| Q10 String to Number | mesures en Double ou Long selon contrat ; invalide → missing ; conserver brut | → Q11 |
| Q11 Rule Engine (par règle) | brut présent/converti manquant, numérique < 0 ou non fini, compteur fractionnaire, clé/date/mesure obligatoire manquante → INVALID | → Q12 |
| Q12 Rule-based Row Splitter | statuts tous valides → Q13 ; sinon → R | → Q13 |
| Q13 motif J du guide commun | FK listées dans RELATIONS ; parent nettoyé et unique ; distinguer relations bloquantes et audit seul | → Q14 |
| Q14 Table Writer | clean_<table>.table | sortie validée |
| Q15 GroupBy + Excel Writer | compter par règle/statut/table ; feuille checks | branches de contrôle → Q15 |

Pour extraire les copies exactes de Q04 de manière explicite, joindre la table avant Q04 avec les `source_row` conservés, et prendre la sortie non appariée. Cette différence de lignes est R/EXACT_DUPLICATE. Répéter le motif Q05–Q08 sur `(player_id, game_id)` pour appearances et sur `(player_id, date normalisée)` pour les valorisations. Effectuer à nouveau le contrôle de doublons après normalisation des dates et IDs : des chaînes différentes peuvent désigner la même clé.

Joiner appearances→games : comparer dates et competitions puis `player_club_id` égal à `home_club_id` OU `away_club_id`. `Rule Engine` produit GAME_INCONSISTENCY, `Rule-based Row Splitter` envoie ces lignes vers R. Le club actuel n'intervient pas.

Les règles exactes, colonnes numériques et cas NULL sont dans `etl_business_rules.md` et le moteur Python ; utiliser les mêmes constantes. Pour détecter un infini dans KNIME, vérifier les représentations acceptées par String to Number et les exclure explicitement avant la conversion (`inf`, `-inf`, `infinity`, etc.). Ne pas laisser une erreur de conversion devenir un zéro.
