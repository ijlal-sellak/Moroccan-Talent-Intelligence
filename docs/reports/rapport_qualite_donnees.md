# Rapport de qualité des données

Contrôles exécutés dans KNIME le 22/12/2026 sur les six CSV, puis dans SQL Server le 23/12/2026. Ce rapport remplace les résultats `NOT_RUN` de `data_quality_report.xlsx`, produits avant l’arrivée des fichiers.

## Lignes acceptées et rejetées

| Source | Lues | Acceptées | Rejetées | Taux de rejet |
|---|---:|---:|---:|---:|
| players | 50 149 | 50 149 | 0 | 0 % |
| clubs | 796 | 796 | 0 | 0 % |
| competitions | 65 | 65 | 0 | 0 % |
| games | 88 958 | 87 744 | 1 214 | 1,36 % |
| appearances | 1 894 350 | 1 869 461 | 24 889 | 1,31 % |
| player_valuations | 656 301 | 656 301 | 0 | 0 % |
| **Total** | **2 690 619** | **2 664 516** | **26 103** | **0,97 %** |

Pour chaque source, lignes lues = acceptées + rejetées.

## Motifs de rejet

| Source | Motif | Lignes |
|---|---|---:|
| games | compétition absente du référentiel | 1 214 |
| appearances | match introuvable ou rejeté | 14 200 |
| appearances | club introuvable | 10 687 |
| appearances | joueur introuvable | 2 |

Les rejets sont conservés avec leur motif dans les tables `rejects_*`. Aucun n’est corrigé à la main.

## Dimensions de la qualité

| Dimension | Contrôle | Résultat |
|---|---|---|
| Unicité | clés des 5 dimensions et des 2 faits | 0 doublon |
| Complétude | clés et mesures des faits | 0 valeur manquante |
| Intégrité | faits vers dimensions | 0 orphelin |
| Validité | mesures négatives, minutes supérieures à 120 | 0 |
| Cohérence | date et compétition de l’apparition identiques à celles du match | 0 écart |
| Cohérence | club de l’apparition participant au match (22 263 lignes, hors KNIME) | 0 écart |
| Fidélité | CSV, staging et data warehouse | 0 ligne différente |

## Valeurs manquantes dans les dimensions

| Colonne | Manquantes | Traitement |
|---|---:|---|
| `dim_joueur.pays_naissance` | 5 885 (11,7 %) | NULL conservé |
| `dim_joueur.sous_poste` | 586 (1,2 %) | NULL conservé |
| `dim_joueur.citoyennete` | 269 (0,5 %) | NULL conservé |
| `dim_joueur.date_naissance` | 49 (0,1 %) | NULL conservé ; âge vide |
| `dim_competition.pays` | 12 | normal pour une compétition internationale |
| `dim_club.championnat`, `pays`, `est_europeen` | 20 | code `COL1` absent de la source ; aucune valeur inventée |

## Points à connaître

- **Repérage du Maroc.** Un joueur sans citoyenneté ni pays de naissance renseignés ne peut pas être repéré. Les 387 profils sont donc un minimum.
- **Turquie et Russie.** Leurs clubs sont comptés comme européens, car leur confédération est `europa` : 2 113 et 354 apparitions. La règle métier 9 les exclurait et laisserait 19 796 apparitions au lieu de 22 263. L’équipe doit confirmer l’une des deux définitions.
- **Cartons rouges en 2025/26.** La source entière n’en contient que 7 pour cette saison, contre environ 500 les saisons précédentes. Pour nos joueurs, le total est 0 : il faut le lire comme « non disponible ». Le total de 97 cartons rouges du tableau de bord ne couvre donc pas correctement cette saison.
- **Clubs absents.** Dans les matchs acceptés, 12 523 clubs à domicile et 10 935 clubs à l’extérieur ne figurent pas dans `clubs`. Cela n’affecte pas les faits, qui utilisent le club du joueur.
