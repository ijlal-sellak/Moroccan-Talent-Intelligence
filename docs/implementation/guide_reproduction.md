# Reproduire le projet sur un autre ordinateur

Ce guide mène des CSV au tableau de bord. Il convient aussi au PC du membre 1, qui possède déjà une base V1 : suivre alors le cas B à l’étape 3.

Le cas A sans KNIME a été testé du début à l’étape 5 le 23/12/2026, sur une base jetable de cet ordinateur : 46 tests réussis. Le guide n’a pas encore été exécuté sur un deuxième ordinateur.

## 1. Installer

| Logiciel | Version utilisée |
|---|---|
| SQL Server Developer | 2022 |
| `sqlcmd` ou SSMS | – |
| KNIME Analytics Platform, extension Database | 5.12.0 |
| Power BI Desktop | 2.157 |

L’authentification Windows est utilisée partout. Aucun mot de passe n’est nécessaire ni enregistré.

## 2. Récupérer le code et les données

```powershell
git clone https://github.com/ijlal-sellak/moroccan-talent-intelligence.git
```

Placer dans `data/raw/` : `players.csv`, `clubs.csv`, `competitions.csv`, `games.csv`, `appearances.csv`, `player_valuations.csv`. Le lien et les volumes attendus sont dans [`data/README.md`](../../data/README.md).

Les CSV déjà préparés (`member3_tables_csv.zip`) circulent entre membres, hors de Git. Avec eux, on peut passer directement à l’étape 3.

## 3. Préparer la base

Lancer les commandes depuis la racine du dépôt. Remplacer `localhost` si l’instance a un autre nom.

### Cas A : aucune base `DW_MoroccanTalent`

```powershell
$scripts = 'sql\01_create_database.sql','sql\04_create_staging.sql','sql\dimensions\04_Create_Dimensions.sql','sql\facts\05_Create_Facts.sql','sql\facts\06_Constraints_Indexes.sql','sql\loading\07_Load_Dimensions.sql','sql\loading\08_Load_Facts.sql'
foreach ($s in $scripts) { sqlcmd -S localhost -E -C -b -I -f 65001 -i $s; if ($LASTEXITCODE) { "ECHEC : $s"; break } }
```

### Cas B : une base V1 existe déjà

Ne pas la supprimer. Exécuter ces fichiers un par un et s’arrêter à la première erreur :

| Ordre | Fichier | Résultat attendu |
|---:|---|---|
| 1 | `sql\migration\01_PreMigration_Checks.sql` | aucun FAIL |
| 2 | `sql\migration\02_Backup_Instructions.sql` | chemin d’un fichier `.bak` vérifié |
| 3 | `sql\migration\03_Migrate_Dimensional_Model.sql` | migration validée |
| 4 | `sql\loading\07_Load_Dimensions.sql` | procédures créées ; chargement lancé si le staging contient des données |
| 5 | `sql\loading\08_Load_Facts.sql` | idem pour les faits |

```powershell
sqlcmd -S localhost -E -C -b -I -f 65001 -i sql\migration\01_PreMigration_Checks.sql
```

L’étape 3 refuse de démarrer sans sauvegarde de moins de 24 heures. Elle annule tout en cas d’erreur. La commande de restauration est à la fin du fichier 02.

## 4. Charger les données

**Avec KNIME.** Exécuter les workflows 01 à 06, puis [07](../../etl/knime/workflows/07_Load_SQL_Server/README.md), qui demande un pilote JDBC et TCP/IP. Adapter les chemins des nœuds `Table Reader`, `CSV Reader` et `Table Writer`.

**Sans KNIME**, à partir des sept CSV préparés :

```powershell
.\sql\loading\charger_staging_depuis_csv.ps1 -Serveur localhost -DossierCsv data\processed\member3\csv
```

```powershell
sqlcmd -S localhost -E -C -b -d DW_MoroccanTalent -Q "EXEC dbo.usp_Charger_Dimensions; EXEC dbo.usp_Charger_Faits;"
```

Relancer le chargement ne crée pas de doublon.

## 5. Valider

```powershell
sqlcmd -S localhost -E -C -b -I -f 65001 -W -s "|" -i sql\validation\09_Validation.sql
```

Attendu : 46 lignes `PASS`, aucune `FAIL`.

## 6. Ouvrir et actualiser le tableau de bord

Suivre le [guide Power BI](guide_power_bi.md).

## Problèmes connus

| Message ou symptôme | Solution |
|---|---|
| « Ce pilote n’est pas configuré pour l’authentification intégrée » | Ajouter le dossier de `mssql-jdbc_auth` au `PATH`, puis relancer KNIME |
| Connexion refusée sur le port 1433 | Activer TCP/IP dans SQL Server Configuration Manager et redémarrer le service |
| Échec avec `127.0.0.1` | Utiliser `localhost` |
| `sqlcmd` : « les options -E et -U/-P s’excluent » | Lancer la commande dans PowerShell, pas dans Git Bash |
| Erreur 52011 pendant la migration | Exécuter d’abord le fichier 02 |
