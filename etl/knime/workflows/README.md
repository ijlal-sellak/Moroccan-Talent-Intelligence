# Construction manuelle des six workflows

Aucun exécutable KNIME n'a été localisé dans PATH, Program Files ou les emplacements utilisateur inspectés. Aucun workflow natif n'a été généré ou exécuté. Les guides ci-dessous sont des spécifications de construction, pas des fichiers `.knwf`. Les paramètres physiques de mapping attendent le DDL et les CSV.

Construire dans l'ordre : [01](01_Extraction/README.md), [02](02_Data_Quality/README.md), [03](03_Dimensions/README.md), [04](04_FactPerformance/README.md), [05](05_FactValorisation/README.md), [06](06_Validation/README.md). Installer KNIME Analytics Platform, son extension Database et le pilote JDBC Microsoft si nécessaire. Noter la version exacte dans le rapport d'exécution ; l'interface des nœuds peut varier selon cette version.

## Paramètres communs

Utiliser un `Variable Creator` par workflow pour `raw_dir`, `work_dir`, `run_id`, `sql_server`, `sql_port`, `sql_database`, `sql_schema`. `run_id` doit être identique pour toute une chaîne et différent pour un autre lot. Utiliser `String to Path (Variable)` pour transformer les chemins de fichiers en variables Path puis les lier à l'onglet Flow Variables des lecteurs/écrivains. `raw_dir` est un chemin local configuré ; ne pas le figer au chemin de l'auteur. Les sorties de lot sont sous `work_dir/run_id/`. Exporter en UTF-8, virgule, en-têtes, guillemets doubles, dates ISO, sans ajout à un ancien lot.

Les tables intermédiaires peuvent être transmises par `Table Writer` / `Table Reader` (types KNIME préservés). Pour comparer avec Python, ajouter `CSV Writer` sur les sorties finales. Conserver `source_file`, `source_row`, `run_id` jusqu'à la validation. Numéroter les lignes à partir de 2 avec `Counter Generation` avant filtrage. Les numéros ci-dessous sont des identifiants de construction à mettre dans les annotations de nœuds ; ils ne prétendent pas être des identifiants natifs sérialisés.

## Motifs communs à reproduire

**J : jointure contrôlée**, pour chaque jointure parent/enfant des guides :

| Nœud | Configuration | Connexion |
|---|---|---|
| J1 GroupBy | Grouper les clés parentes, Count sur la clé | parent → J1 |
| J2 Rule Engine | `MISSING $key$ => "INVALID"`; `$count$ != 1 => "INVALID"`; sinon `"VALID"` (adapter une règle par composante de clé) | J1 → J2 |
| J3 Row Filter | Ne garder que INVALID ; si non vide, bloquer l'exécution manuellement et corriger le parent | J2 → J3 |
| J4 Joiner | LEFT OUTER, clés exactes typées identiquement ; sortie des non-appariés activée, colonnes parentes renommées | enfant + parent vérifié → J4 |
| J5 Rule Engine | FK parent manquante → UNRESOLVED_FK | sortie jointe → J5 |
| J6 Rule-based Row Splitter | règle statut valide sur sortie haute ; rejet sur basse | J5 → J6 |

Ne lancer J4 que lorsque J3 est vide. Aucun `Joiner` ne doit être configuré en produit cartésien. Contrôler que la sortie LEFT OUTER a le même nombre de lignes que l'enfant. Pour des clés composites, sélectionner toutes les composantes dans GroupBy et Joiner.

**R : rejet** : `Constant Value Column` pour `rejection_reason`, `Concatenate` des branches, puis `Table Writer` vers `rejects_<table>.table`. Une ligne exclue doit quitter le flux valide immédiatement pour éviter son double comptage. Les contrôles DQ peuvent se recouvrir, les branches de rejets doivent être disjointes.

## SQL Server — configuration préparée, aucun chargement

`Credentials Configuration` → port de variables du `Microsoft SQL Server Connector`. Saisir les identifiants à l'exécution sans enregistrer de mot de passe. Lier serveur, port (1433 par défaut), base et schéma aux variables ; activer `encrypt=true`, `trustServerCertificate=false`, utiliser un certificat reconnu. Ne pas publier un workflow contenant des identifiants enregistrés. Un compte de lecture suffit pour la première validation.

Connector → `DB Query Reader` : `SELECT 1 AS connection_ok` pour le test manuel de connectivité, puis lecture des dimensions et de `INFORMATION_SCHEMA.COLUMNS`. Les noms de tables doivent provenir du DDL confirmé. Ne pas ajouter de `DB Writer` ou `DB SQL Executor` de mutation avant accord pour le DW partagé. Les sorties SQL attendues sont les correspondances clés métier → clés techniques réellement persistées.

Les chemins configurables et les variables Path suivent le [guide officiel de fichiers KNIME](https://docs.knime.com/ap/latest/analytics_platform_file_handling_guide/). La connexion et les variables d'identifiants sont décrites dans le [guide officiel Database](https://docs.knime.com/ap/5.8/db_extension_guide/). Les détails de nommage et de mapping SQL restent à compléter localement ; aucune conformité native n'a été testée.
