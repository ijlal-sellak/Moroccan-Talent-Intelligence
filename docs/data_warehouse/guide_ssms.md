# Guide d'implémentation — Microsoft SQL Server et SSMS

## 1. Préparer l'environnement

Le Data Warehouse est créé **dans Microsoft SQL Server** (moteur de base de données). SQL Server Management Studio (SSMS) est l'interface pour gérer ce moteur et exécuter le code T-SQL. KNIME alimente la base ; Power BI l'exploite.

Installer SQL Server Developer pour un environnement non productif et SSMS, ou utiliser l'instance existante. Ouvrir SSMS > Connect > Database Engine ; le nom dépend de l'installation (localhost, .\SQLEXPRESS, ou nom de l'instance). Windows Authentication si disponible. Ne pas désactiver les protections du serveur ni partager des secrets.

Contrôler la connexion avec New Query :
```sql
SELECT @@VERSION AS version_sql, DB_NAME() AS base_courante;
```

Si une version précédente de DW_MoroccanTalent existe, inspecter ses tables et sauvegarder les données si nécessaire avant de décider d'une migration avec l'équipe. Les scripts ne sont pas conçus pour remplacer un schéma existant ; ne pas supprimer les anciennes tables.

## 2. Valider la conception

Consulter docs/schema_constellation.png et docs/mapping_physique.csv. Partager avec les membres 3 et 4. Grain :
- fact_performance : une apparition d'un joueur à un match ; clé métier appearance_id et unicité (joueur_sk, game_id).
- fact_valorisation : une valorisation par joueur et par date ; unicité (joueur_sk, date_sk).

Les clés techniques sont INT IDENTITY pour joueur, club, compétition et saison ; date_sk est déjà un entier YYYYMMDD stable. Les deux faits possèdent un BIGINT IDENTITY. Aucun lien direct entre faits. Les identifiants sources restent dans les dimensions et les CSV de staging. Le statut est dans DIM_JOUEUR : il n'est pas dupliqué dans FACT_PERFORMANCE.

## 3. Créer les tables (ta responsabilité)

Dans SSMS : File > Open > File, sélectionner le fichier, puis F5 (Execute). Exécuter un fichier à la fois, dans cet ordre, vérifier Messages après chaque fichier et arrêter au premier échec.

| Ordre | Script | Résultat attendu |
|---|---|---|
| 1 | sql/01_create_database.sql | DW_MoroccanTalent et schéma stg |
| 2 | sql/02_create_dimensions.sql | 5 dimensions dbo |
| 3 | sql/03_create_facts.sql | 2 faits dbo, 7 FK et index |
| 4 | sql/04_create_staging.sql | 7 tables stg compatibles avec les CSV |
| 5 | sql/06_validate_schema.sql | 7 relations PASS, 7 PK, 0 liens fait-fait |

Dans Object Explorer, rafraîchir Databases et Tables. À ce stade les tables sont vides : la création physique est terminée après validation et documentation. Les 7 tables de staging ne font pas partie du schéma dimensionnel.

Les fichiers 02–04 sont des scripts de première création, non réexécutables sur les mêmes tables. Ils utilisent des transactions pour limiter les créations partielles. Le script 01 peut être relancé. Le script 06 est en lecture/contrôle et peut être relancé.

## 4. Créer le diagramme dans SSMS

Développer DW_MoroccanTalent > Database Diagrams. Si le dossier est disponible et que vos droits le permettent : clic droit > New Database Diagram, accepter les objets de support si autorisé, sélectionner les sept tables dbo, exclure stg. Enregistrer comme Schema_Constellation. Disposer les deux faits et les cinq dimensions, confirmer les sept relations. Si le diagramme SSMS n'est pas disponible, utiliser le PNG/SVG livré et vérifier les relations via le script 06. La création des objets de support peut ajouter une table système interne au diagramme ; les sept tables métiers restent les mêmes.

## 5. Charger les données avec le membre 3 (optionnel pour la conception)

Deux options exclusives pour alimenter stg :

**A — Workflow KNIME** : le membre 3 importe les sept CSV préparés, utilise les noms et types exacts du mapping, et écrit dans les tables stg existantes (pas de mode Create/Replace). Vérifier les valeurs NULL et conserver les clés texte. Les tables doivent être vides pour le snapshot initial.

**B — Chargement de validation sans KNIME** : générer un script d'insertion SQL à partir de l'archive locale grâce à Python standard (aucun pilote ni mot de passe).
Depuis CMD, dans le dossier racine du kit :
```cmd
py docs\generate_staging_import.py "C:\chemin\member3_tables_csv.zip" "%TEMP%\04b_populate_staging.sql"
```
Remplacer C:\chemin par le chemin réel. Ouvrir le fichier généré (env. 9 Mo) avec SSMS et F5. Cette procédure a été testée jusqu'au stade de génération et de conversion des 88 676 lignes, mais pas sur le moteur SQL Server. En cas de difficulté avec un script volumineux, utiliser l'option A. Ne pas versionner le script généré : il contient les données.

Après A **ou** B, exécuter sql/05_load_initial_dw.sql. Le script exige des tables dbo vides, charge d'abord les dimensions, résout les clés étrangères à partir des identifiants source, puis charge les faits. Si des contraintes ou des rapprochements échouent, la transaction est annulée (pas de suppression ni de rejet silencieux). Il ne s'agit pas d'un ETL incrémental. Pour une nouvelle version des données, concevoir une stratégie d'upsert et d'historisation avec le membre 3.

## 6. Contrôler après chargement

Exécuter 06_validate_schema.sql puis 07_validate_loaded_snapshot.sql. Attendus pour CE snapshot :

| Table dbo | Lignes |
|---|---:|
| dim_joueur | 50 149 |
| dim_club | 796 |
| dim_competition | 65 |
| dim_date | 9 665 |
| dim_saison | 18 |
| fact_performance | 22 263 |
| fact_valorisation | 5 720 |

Le rapprochement des sommes de minutes, buts et passes doit donner respectivement 1 442 971, 2 651 et 2 183 pour stg et dbo. La somme des valeurs marchandes dans le contrôle SQL est uniquement une vérification technique, jamais un KPI métier.

Enregistrer des captures des résultats réels (ne pas présenter les attendu comme PASS exécuté). Si les données changent, réauditer les archives et actualiser les valeurs attendues.

## 7. Publier sur GitHub

Dans Windows CMD, à la racine du dépôt existant :
```cmd
git status
git switch main
git pull --ff-only origin main
git switch feature/data-warehouse
```
Si la branche n'existe pas, utiliser git switch -c feature/data-warehouse. Si elle existe déjà, vérifier son état et intégrer main selon le workflow de l'équipe ; ne pas écraser les travaux.

Copier les fichiers SQL dans sql/ ; le diagramme, guide et mapping dans docs/architecture/ ou docs/data_dictionary/ selon votre organisation ; l'audit dans docs/reports/ ou un dossier audit/. Préserver la documentation et les workflows des autres membres. Ne pas écraser leur fichier Excel : compléter le mapping ensemble.

```cmd
git add sql docs
git status
git commit -m "Implement constellation schema and data validation"
git push -u origin feature/data-warehouse
```

Vérifier les fichiers sélectionnés ; exclure les données brutes/préparées, les mots de passe et les scripts générés avec les données. Créer ensuite une pull request sur main.

## 8. Documentation officielle

- SQL Server : https://learn.microsoft.com/sql/
- SSMS : https://learn.microsoft.com/ssms/
- Diagrammes : https://learn.microsoft.com/sql/ssms/visual-db-tools/create-a-new-database-diagram-visual-database-tools

**Statut** : audit CSV réalisé et génération du staging testée. Exécution T-SQL et validation réelle du serveur à faire dans SSMS.
