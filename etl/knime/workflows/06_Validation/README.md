# 06_Validation

## Workflow livré

Fichier : [`06_Validation.knwf`](../06_Validation.knwf), 100 nœuds, exécuté.

| Contrôle | Résultat |
|---|---|
| Unicité des clés (5 dimensions, 2 faits) | 0 doublon |
| Clés manquantes (7 tables) | 0 |
| Relations faits → dimensions (5 + 2) | 0 ligne non appariée |
| Mesures manquantes ou négatives, minutes > 120 | 0 anomalie |
| Brut = accepté + rejeté (6 sources) | égalité pour les six |

Information, sans rejet : dans les matchs acceptés, 12 523 clubs à domicile et 10 935 clubs à l'extérieur sont absents de `clean_clubs`.

Sorties : `kpi_performance_joueur_saison` (1 039 lignes), `kpi_valorisation_joueur` (357 joueurs), et deux tables d'anomalies, vides.

Lecture : les contrôles se lisent dans les tables de sortie des nœuds (0 ligne attendue). L'égalité des volumes se compare à partir des `Extract Table Dimension` ; aucun nœud n'affiche PASS ou FAIL.

La comparaison avec les CSV a été faite hors KNIME, dans pandas : nombre de lignes des faits et des KPI, et un échantillon de valeurs KPI. Non réalisé : comparaison complète clé par clé avec le moteur `member3_quality.py`, rapport Excel.

## Spécification initiale (16 décembre 2026)

Conservée comme référence : le workflow livré s'en écarte là où la section précédente l'indique. Les identifiants de nœuds ci-dessous ne sont pas ceux du fichier `.knwf`.

Entrées : inventaire, contrôles/rejets, dimensions, deux faits et références Python du même snapshot. Sorties : rapport ETL, écarts de comparaison, décision de disponibilité pour revue. Aucun chargement n'est déclenché.

| ID / nœud exact | Configuration | Connexions |
|---|---|---|
| C01 Table Reader (par sortie) | tables de lot | vers agrégats |
| C02 GroupBy (par table) | sans groupe, Count des lignes ; en parallèle Count Distinct des clés métier | C01 → C02 |
| C03 Joiner | rapprocher volumes raw, clean, rejects par table | C02 → C03 |
| C04 Math Formula | input - clean - rejects = 0 ; clean facts - included_scope - excluded_scope = 0 | C03 → C04 |
| C05 Rule Engine | écarts non nuls → FAIL ; dépendance indisponible → NOT_RUN ; sinon PASS | C04 → C05 |
| C06 motif J (par FK) | contrôles des cinq relations Performance et des deux Valorisation | faits + dimensions → C06 |
| C07 GroupBy | clés joueur/match et joueur/date ; count > 1 interdit | faits → C07 |
| C08 CSV Reader (par référence Python) | lire uniquement les fichiers listés dans manifest.json pour ce run ; types explicites conformes | → C09 |
| C09 Joiner | FULL OUTER KNIME/Python sur clé métier ; comparer toutes les mesures ; signaler les non-appariés des deux côtés | sorties KNIME + C08 → C09 |
| C10 Rule Engine | valeur différente, NULL asymétrique ou clé absente → MISMATCH ; montants tolérance décimale selon type SQL confirmé | C09 → C10 |
| C11 GroupBy | compter par table/règle/statut ; sommes minutes/buts/assists à périmètre identique | C05/C06/C07/C10 → C11 |
| C12 Excel Writer | feuilles inventory, checks, reconciliation, comparison, rejects_summary ; écraser seulement le rapport du lot | C11 → C12 |

Comparer les ensembles de clés et les mesures, pas seulement le nombre de lignes. Vérifier aussi les dates extrêmes, les NULL et les collisions de clés normalisées. Dans la construction manuelle, ouvrir le manifeste JSON pour sélectionner les références de cette exécution ; ne pas lire un export ancien qui subsiste sur disque.

Captures à conserver : les six workflows avec statuts visibles, configuration CSV Reader et chemins variables (sans secrets), séparation valides/rejets, cinq recherches de clés Performance, deux recherches Valorisation, bilan de C12 et comparaison Python sans écarts. Capturer séparément le schéma SQL confirmé et le test de connexion après configuration autorisée.

Critère de livraison réelle : CSV présents et hashes cohérents ; schémas validés ; réconciliation exacte ; aucun conflit de clé accepté ; aucune FK obligatoire non résolue ; même résultat Python/KNIME ; mapping de chaque attribut SQL validé. NOT_RUN empêche une déclaration de validation complète. Le chargement du DW partagé exige l'autorisation du propriétaire.
