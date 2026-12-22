# 01_Extraction

## Workflow livré

Fichier : [`01_Extraction.knwf`](../01_Extraction.knwf), 24 nœuds, exécuté.

Six branches `CSV Reader` → `Counter Generation` → `Column Renamer` → `Table Writer`, une par CSV. Sorties : `raw_players`, `raw_clubs`, `raw_competions` (orthographe réelle du fichier, reprise dans 02 et 06), `raw_games`, `raw_appearances`, `raw_player_valuations`.

Non réalisé par rapport à la spécification : variables de chemin et `run_id`, inventaire des fichiers, contrôle automatique des colonnes attendues, calcul SHA-256.

## Spécification initiale (16 décembre 2026)

Conservée comme référence : le workflow livré s'en écarte là où la section précédente l'indique. Les identifiants de nœuds ci-dessous ne sont pas ceux du fichier `.knwf`.

Entrées : dossier local configuré, les six noms de `KEYS` et les colonnes de `REQUIRED` dans `member3_quality.py`. Sorties : six tables brutes, inventaire des fichiers, écarts de schéma. Les colonnes attendues doivent être confirmées par le snapshot réel.

| ID / nœud exact | Configuration | Connexions |
|---|---|---|
| E01 Variable Creator | raw_dir, work_dir, run_id | variables → E02 et lecteurs |
| E02 List Files/Folders | raw_dir, fichiers seulement, filtre `*.csv`, pas de récursion | E02 → E03 |
| E03 Path to String | chemin en chaîne pour inventaire | E03 → E05 |
| E04 Table Creator | six lignes : players.csv, clubs.csv, competitions.csv, appearances.csv, games.csv, player_valuations.csv ; chemin complet attendu | E04 → E05 gauche |
| E05 Joiner | attendu LEFT OUTER trouvé sur chemin complet | E03 → droite ; E05 → E06 |
| E06 Rule Engine | chemin trouvé absent → MISSING, sinon AVAILABLE | E06 → E07 |
| E07 Excel Writer | feuille inventory dans rapport de lot | fin branche inventaire |
| E10 CSV Reader (six instances) | fichier lié à une variable Path ; UTF-8, virgule, header, quote double ; toutes colonnes String, chaîne vide manquante ; ne pas limiter les lignes | E01 variables → E10 |
| E11 Counter Generation | source_row : début 2, pas 1 | E10 → E11 |
| E12 Constant Value Column (deux instances) | source_file et run_id | E11 → E12a → E12b |
| E13 Extract Column Header | noms des colonnes lues ; comparer à Table Creator contenant REQUIRED, via Joiner | branche E10 → E13 → E14 |
| E14 Joiner | attendu LEFT OUTER observé sur nom de colonne, sortir non-appariés | REQUIRED + E13 → E14 |
| E15 Table Writer (six instances) | `raw_<table>.table` | E12b → E15 |

Si E06 contient MISSING, ne pas lancer le lecteur correspondant : exécuter les autres branches et marquer les traitements dépendants NOT_RUN. Si E14 a des colonnes attendues non appariées, mettre le fichier en quarantaine de schéma. Les colonnes supplémentaires sont documentées et conservées. Ne pas ignorer les erreurs de parsing du CSV Reader.

Le calcul SHA-256 de référence est fourni par le moteur Python (rapport inventory). Pour une construction entièrement native, utiliser la fonction de hash de fichier disponible dans la version installée après vérification ; ne pas remplacer SHA-256 par un hash des cellules. Tant que ce nœud n'est pas validé, joindre le manifeste Python au rapport KNIME et indiquer cette dépendance.
