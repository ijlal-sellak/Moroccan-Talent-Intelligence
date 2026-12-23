# Benchmark des outils ETL et BI

## 1. Comparaison qualitative

Source : document de l’équipe « Benchmark et choix des solutions ETL et BI ». Ces appréciations viennent de la documentation et de l’usage, pas de mesures.

| Critère | Pentaho PDI | KNIME | Power BI | Tableau |
|---|---|---|---|---|
| Catégorie | ETL | ETL | BI | BI |
| Import CSV | Oui | Oui | Oui | Oui |
| Connexion SQL Server | Oui | Oui | Oui | Oui |
| Nettoyage | Oui | Oui | Limité pour un ETL complexe | Limité pour un ETL complexe |
| Jointures et transformations | Oui | Oui | Oui | Oui |
| KPI | Limité | Possible | Oui | Oui |
| Tableaux de bord | Non spécialisé | Oui, par ses visualisations | Oui | Oui |
| Python | Oui | Oui | Sous conditions | Sous conditions |
| Accès gratuit | Selon l’édition | Version Desktop | Power BI Desktop | Tableau Public, avec limites |

Pondérations retenues par l’équipe : fonctionnalités 20 %, facilité d’utilisation 15 %, connectivité 15 %, qualité 15 %, intégration 15 %, performance 10 %, coût 10 %. Aucune note chiffrée n’a été attribuée. Aucun score global n’est donc publié.

## 2. Mesures KNIME

Machine : Intel Core i7-1165G7, 15,7 Go de RAM, Windows 11, KNIME 5.12.0 avec 8 Go alloués. Durées lues dans le journal de KNIME, à la seconde près.

| Workflow | Nœuds | Durée | Exécutions complètes |
|---|---:|---:|---:|
| 01 Extraction | 24 | non mesurée | 0 |
| 02 Qualité | 87 | 316 s | 1 |
| 03 Dimensions | 35 | 38 s | 1 |
| 04 Performance | 18 | 27 s | 1 |
| 05 Valorisation | 10 | 6 s | 1 |
| 06 Validation | 100 | 28 s | 1 |
| 07 Chargement SQL | 20 | 7 s (médiane de 7, 16 et 6 s) | 3 |

Le contrôle qualité prend l’essentiel du temps : il lit les 1,9 million d’apparitions et les contrôle contre les autres tables.

## 3. Mesures Pentaho

**NOT EXECUTED.** Pentaho n’est pas installé et aucun prototype n’existe dans le dépôt. Aucune durée n’est estimée.

## 4. Décision

| Outil | Pourquoi il convient au projet |
|---|---|
| KNIME | Version locale gratuite, workflows lisibles, rejets visibles, connexion SQL Server vérifiée |
| Power BI | Modèle en constellation natif, DAX pour les valeurs à date, connexion SQL Server vérifiée |

## 5. Limites et suite

- Une seule exécution pour les workflows 02 à 06 : l’ordre de grandeur est fiable, pas la seconde.
- La vitesse de KNIME et de Pentaho n’a pas été comparée.
- Pour conclure sur la vitesse : reproduire le workflow 04 dans Pentaho, sur 10 000 puis 100 000 apparitions, trois fois après une exécution de chauffe.
