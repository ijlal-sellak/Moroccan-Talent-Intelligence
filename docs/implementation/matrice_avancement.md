# Matrice d’avancement

État au 23/12/2026, vérifié sur les fichiers et par exécution. FAIT : exécuté et contrôlé. PARTIEL : utilisable, avec une réserve. À FAIRE : non réalisé.

| Phase | Livrable | État | Preuve ou réserve |
|---|---|---|---|
| 1 Audit | Cette matrice | FAIT | – |
| 2 ETL | Workflows KNIME 01 à 06 | FAIT | 26 103 rejets motivés, 0 anomalie en sortie |
| 3 Chargement | Workflow KNIME 07 | FAIT | trois exécutions, 20 nœuds sur 20 |
| 4 Modèle | Modèle V2 et migration | FAIT | base locale migrée après sauvegarde |
| 4 Modèle | Migration sur le PC du membre 1 | À FAIRE | [guide](guide_reproduction.md), cas B |
| 5 Validation | Tests du data warehouse | FAIT | [46 sur 46](../validation/rapport_validation_sql.md) |
| 6 Power BI | Modèle sémantique | FAIT | 7 relations, 1 vers N |
| 7 Power BI | 15 KPI en DAX | FAIT | [fiches](../../bi/dax/README.md) |
| 8 Power BI | Quatre pages | FAIT | [captures](../../bi/screenshots/) |
| 9 Recette | SQL contre Power BI | FAIT | [165 sur 165](../../bi/validation/Recette_KPI.md) |
| 10 Benchmark | KNIME | PARTIEL | mesuré, sauf le workflow 01 |
| 10 Benchmark | Pentaho | À FAIRE | NOT EXECUTED, faute de prototype |
| 11 Documents | Rapport, présentation, guides | FAIT | à relire par l’équipe |
| 12 Livraison | Fusion dans `main` | À FAIRE | après accord de l’équipe |

## Décisions attendues de l’équipe

1. Compter ou non les clubs turcs et russes comme européens.
2. Confirmer les contributions, en particulier la partie BI : voir [contributions](../reports/contributions.md).
3. Choisir la licence ou les conditions de partage des données avant de diffuser le fichier PBIX.
