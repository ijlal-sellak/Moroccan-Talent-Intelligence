# 07_Load_SQL_Server

Charge les sept tables livrées par les workflows 03 à 05 dans `DW_MoroccanTalent`. Exécuté trois fois le 23 décembre 2026 dans KNIME Analytics Platform 5.12.0, contre une instance SQL Server 2022 locale.

![Workflow exécuté](execution_reelle.png)

## Principe

KNIME n'attribue aucune clé technique : il remplit le schéma `stg`, puis appelle deux procédures SQL qui résolvent les clés et chargent le schéma `dbo`.

| Étape | Nœud | Rôle |
|---|---|---|
| 1 | `Microsoft SQL Server Connector` | connexion unique, partagée par tous les nœuds, authentification Windows |
| 2 | `DB SQL Executor` | `EXEC stg.usp_Vider_Staging` |
| 3 | 7 `Table Reader` + 7 `DB Writer` | ajout dans `stg.*`, dans l'ordre joueur, compétition, club, date, saison, performance, valorisation |
| 4 | `DB SQL Executor` | `EXEC dbo.usp_Charger_Dimensions` |
| 5 | `DB SQL Executor` | `EXEC dbo.usp_Charger_Faits` |
| 6 | 2 `DB Query Reader` | journal du chargement ; volumes staging et DW côte à côte |

L'ordre est imposé par des liaisons de variables de flux.

## Préparer un ordinateur

1. Créer la base et les procédures : voir le [guide de reproduction](../../../../docs/implementation/guide_reproduction.md).
2. Activer TCP/IP pour l'instance (SQL Server Configuration Manager), port 1433, puis redémarrer le service.
3. Télécharger `mssql-jdbc-12.8.1.jre11.jar` et `mssql-jdbc_auth-12.8.1.x64.dll` (Maven Central, `com.microsoft.sqlserver`). Les placer dans un même dossier, hors du dépôt.
4. Ajouter ce dossier à la variable d'environnement `PATH` de l'utilisateur, puis relancer KNIME. Sans cela, KNIME affiche « Ce pilote n'est pas configuré pour l'authentification intégrée ».
5. Dans KNIME, `Preferences > KNIME > Databases > Add` :

| Champ | Valeur |
|---|---|
| ID | `mssql-jdbc-12.8.1` |
| Database type | `mssqlserver` |
| URL template | `jdbc:sqlserver://<host>:<port>;databaseName=[database];integratedSecurity=true;encrypt=true;trustServerCertificate=true` |
| Classpath | le `.jar` et la `.dll` téléchargés |

6. Importer `07_Load_SQL_Server.knwf`. Adapter le serveur dans le connecteur et le chemin des sept `Table Reader`.
7. `Execute all`.

`trustServerCertificate=true` convient à une instance locale. Pour un serveur distant, installer un certificat reconnu et passer cette option à `false`. Utiliser `localhost` : `127.0.0.1` échoue avec l'authentification Windows.

Le fichier [`config.example.json`](config.example.json) récapitule les paramètres, sans secret.

## Résultats mesurés

| Exécution | Durée | Nœuds terminés | Dimensions ajoutées / modifiées | Faits ajoutés / modifiés |
|---|---:|---:|---|---|
| 1 | 7 s | 20 / 20 | 0 / 0 | 0 / 0 |
| 2 | 16 s | 20 / 20 | 0 / 0 | 0 / 0 |
| 3 | 6 s | 20 / 20 | 0 / 0 | 0 / 0 |

La base contenait déjà les données : les trois exécutions prouvent que le rechargement ne crée aucun doublon. Le chargement d'une base vide par les mêmes procédures a été validé séparément (46 tests sur 46). Après la première exécution KNIME, le staging a été comparé ligne à ligne aux CSV (aucun écart) et `09_Validation.sql` a rendu 46 PASS, 0 FAIL.

## Erreurs et reprise

Chaque procédure s'exécute dans une transaction : une ligne orpheline ou une clé en double annule tout le chargement. L'erreur est écrite dans `stg.journal_chargement` et le nœud KNIME passe au rouge. Après correction, relancer tout le workflow : il commence par vider le staging.
