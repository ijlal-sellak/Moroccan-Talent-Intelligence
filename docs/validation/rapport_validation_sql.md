# Rapport de validation SQL

Produit par [`09_Validation.sql`](../../sql/validation/09_Validation.sql), exécuté le 23/12/2026 sur `DW_MoroccanTalent` (SQL Server 2022, base locale migrée).

**46 tests réussis sur 46, aucun échec.**

Les volumes et totaux attendus viennent des CSV exportés de KNIME et du recalcul pandas, pas de la base elle-même.

| Famille | Test | Résultat attendu | Résultat obtenu | Statut | Commentaire |
|---|---|---:|---:|---|---|
| Volume | dim_joueur (DW) | 50149 | 50149 | PASS | référence : export CSV contrôlé |
| Volume | dim_club (DW) | 796 | 796 | PASS | référence : export CSV contrôlé |
| Volume | dim_competition (DW) | 65 | 65 | PASS | référence : export CSV contrôlé |
| Volume | dim_date (DW) | 9665 | 9665 | PASS | référence : export CSV contrôlé |
| Volume | dim_saison (DW) | 18 | 18 | PASS | référence : export CSV contrôlé |
| Volume | fact_performance (DW) | 22263 | 22263 | PASS | référence : export CSV contrôlé |
| Volume | fact_valorisation (DW) | 5720 | 5720 | PASS | référence : export CSV contrôlé |
| Volume | dim_joueur (staging = DW) | 50149 | 50149 | PASS |  |
| Volume | dim_club (staging = DW) | 796 | 796 | PASS |  |
| Volume | dim_competition (staging = DW) | 65 | 65 | PASS |  |
| Volume | dim_date (staging = DW) | 9665 | 9665 | PASS |  |
| Volume | dim_saison (staging = DW) | 18 | 18 | PASS |  |
| Volume | fact_performance (staging = DW) | 22263 | 22263 | PASS |  |
| Volume | fact_valorisation (staging = DW) | 5720 | 5720 | PASS |  |
| Contenu | fact_performance : lignes différentes staging/DW | 0 | 0 | PASS | comparaison de toutes les colonnes, dans les deux sens |
| Contenu | fact_valorisation : lignes différentes staging/DW | 0 | 0 | PASS | dans les deux sens |
| Contenu | dim_joueur : lignes différentes staging/DW | 0 | 0 | PASS |  |
| Contenu | dim_club : lignes différentes staging/DW | 0 | 0 | PASS |  |
| Contenu | dim_competition : lignes différentes staging/DW | 0 | 0 | PASS |  |
| Schéma | PK de fact_performance | 5 colonnes | 5 colonnes | PASS | joueur, club, competition, date, saison |
| Schéma | PK de fact_valorisation | 2 colonnes | 2 colonnes | PASS | joueur, date |
| Schéma | Anciennes clés performance_sk / valorisation_sk | 0 | 0 | PASS | supprimées par la migration |
| Schéma | Clés étrangères actives et vérifiées | 7 | 7 | PASS |  |
| Schéma | Relations directes entre les deux faits | 0 | 0 | PASS |  |
| Schéma | Contraintes CHECK actives et vérifiées | 6 | 6 | PASS |  |
| Unicité | Doublons joueur-match | 0 | 0 | PASS |  |
| Unicité | Doublons joueur-date (valorisation) | 0 | 0 | PASS |  |
| Unicité | Doublons de clés métier (5 dimensions) | 0 | 0 | PASS |  |
| Intégrité | Références orphelines des faits | 0 | 0 | PASS |  |
| Mesures | Mesures négatives | 0 | 0 | PASS |  |
| Mesures | Apparitions de plus de 120 minutes | 0 | 0 | PASS |  |
| Mesures | Total des minutes | 1442971 | 1442971 | PASS |  |
| Mesures | Total des buts | 2651 | 2651 | PASS |  |
| Mesures | Total des passes décisives | 2183 | 2183 | PASS |  |
| Mesures | Cartons jaunes | 3280 | 3280 | PASS |  |
| Mesures | Cartons rouges | 97 | 97 | PASS |  |
| Dates | Jours manquants dans le calendrier | 0 | 0 | PASS | 2000-01-20 à 2026-07-06 |
| Dates | date_sk différent de date_complete | 0 | 0 | PASS |  |
| Métier | Profils liés au Maroc | 387 | 387 | PASS | citoyenneté, naissance, ou les deux |
| Métier | Joueurs distincts dans fact_performance | 278 | 278 | PASS |  |
| Métier | Joueurs distincts dans fact_valorisation | 357 | 357 | PASS |  |
| Métier | Faits de joueurs « Non identifié » | 0 | 0 | PASS |  |
| Métier | Apparitions hors clubs classés européens | 0 | 0 | PASS | club de l'apparition |
| Anomalie connue | Clubs sans championnat (code COL1) | 20 | 20 | PASS | attributs laissés NULL : rien n'est inventé |
| Anomalie connue | Clubs sans championnat, autre code | 0 | 0 | PASS |  |
| Anomalie connue | Apparitions touchées par COL1 | 0 | 0 | PASS |  |

## Migration et chargement

| Test | Résultat attendu | Résultat obtenu | Statut | Commentaire |
|---|---|---|---|---|
| Contrôles avant migration | 13 PASS | 13 PASS | PASS | `01_PreMigration_Checks.sql` |
| Migration sans sauvegarde récente | refus | refus | PASS | erreur 52011 |
| Erreur pendant la migration | retour à l’état initial | état initial | PASS | testé sur une copie |
| Clés V1 archivées | 22 263 | 22 263 | PASS | schéma `mig` |
| Création d’une base V2 neuve | 46 PASS | 46 PASS | PASS | mêmes objets que la base migrée |
| Staging après KNIME et CSV | 0 ligne différente | 0 | PASS | sept tables |
| Rechargement KNIME, trois fois | 0 ajout, 0 modification | 0 / 0 | PASS | aucun doublon |
| Migration sur le PC du membre 1 | – | – | NOT EXECUTED | à faire avec le [guide de reproduction](../implementation/guide_reproduction.md) |

## Limites

- Les 46 tests prouvent la cohérence avec l’export contrôlé, pas l’exactitude des données de Transfermarkt.
- 20 clubs (code `COL1`) n’ont ni pays ni championnat dans la source. Aucune apparition étudiée n’est concernée.
