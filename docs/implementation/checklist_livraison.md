# Checklist de livraison

| # | Livrable | Emplacement | État |
|---:|---|---|---|
| 1 | Matrice d’avancement | `docs/implementation/matrice_avancement.md` | OK |
| 2 | Architecture et modèle | `docs/architecture/modele_dimensionnel.md` | OK |
| 3 | Schéma logique | `docs/architecture/schema_logique.png` | OK |
| 4 | Schéma physique | `docs/architecture/schema_physique.png` | OK |
| 5 | Diagramme PK/FK | `docs/architecture/schema_pk_fk.png` | OK |
| 6 | Dictionnaire de données | `docs/data_dictionary/dictionnaire_donnees.md` | OK |
| 7 | Mapping source-cible | `docs/data_dictionary/Mapping_Source_Cible_MTI.xlsx` | OK |
| 8 | Rapport de qualité | `docs/reports/rapport_qualite_donnees.md` | OK |
| 9 | Workflows KNIME 01 à 06 | `etl/knime/workflows/` | OK |
| 10 | Workflow KNIME 07 | `etl/knime/workflows/07_Load_SQL_Server.knwf` | OK |
| 11 | Création du modèle V2 | `sql/dimensions/`, `sql/facts/` | OK |
| 12 | Migration V1 vers V2 | `sql/migration/` | OK |
| 13 | Chargement | `sql/loading/` | OK |
| 14 | Validation SQL | `sql/validation/09_Validation.sql` | OK |
| 15 | Rapport de validation | `docs/validation/rapport_validation_sql.md` | OK |
| 16 | Requêtes KPI | `sql/reporting/10_Business_KPI_Queries.sql` | OK |
| 17 | Projet Power BI | `bi/dashboards/MTI.pbip` | OK |
| 18 | Fichier PBIX | hors Git, contient les données | à remettre séparément |
| 19 | Modèle sémantique | `bi/semantic_model/README.md` | OK |
| 20 | Fiches des 15 KPI | `bi/dax/README.md` | OK |
| 21 | Thème | `bi/themes/MTI_theme.json` | OK |
| 22 | Captures et PDF du rapport | `bi/screenshots/` | OK |
| 23 | Recette des KPI | `bi/validation/Recette_KPI.md` | OK |
| 24 | Benchmark | `benchmark/` | Pentaho NOT EXECUTED |
| 25 | Guide de reproduction | `docs/implementation/guide_reproduction.md` | OK |
| 26 | Guide Power BI | `docs/implementation/guide_power_bi.md` | OK |
| 27 | Rapport final | `docs/reports/Rapport_Final_MTI.docx` | à relire |
| 28 | Présentation et script oral | `docs/presentation/` | à répéter |
| 29 | Contributions | `docs/reports/contributions.md` | à confirmer |

## Avant la soutenance

- [ ] Relire le rapport et confirmer les contributions.
- [ ] Trancher la question Turquie et Russie.
- [ ] Exécuter la migration sur le PC du membre 1, si la démonstration s’y déroule.
- [ ] Copier `MTI.pbix` sur l’ordinateur de démonstration et l’ouvrir une fois.
- [ ] Garder `bi/screenshots/MTI_rapport.pdf` comme solution de secours.
- [ ] Répéter avec un chronomètre.
- [ ] Valider en équipe la fusion dans `main`.
