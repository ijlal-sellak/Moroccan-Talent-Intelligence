# 08_Reporting

Crée dans KNIME le reporting réel et prévu de mai 2026 et de la saison 2025/26, au format PDF. Exécuté le 25 décembre 2026 dans KNIME Analytics Platform 5.12.0, sur la base locale `DW_MoroccanTalent`.

Résultat : [`Reporting_MTI_KNIME.pdf`](../../../../docs/reports/Reporting_MTI_KNIME.pdf), une page qui contient seulement le tableau.

![Workflow exécuté](execution_reelle.png)

## Principe

| Étape | Nœud | Rôle |
|---|---|---|
| 1 | `Microsoft SQL Server Connector` | connexion au data warehouse, authentification Windows |
| 2 | `DB Query Reader` | performances réelles et prévues, mois et cumul |
| 3 | 4 `Math Formula` | écart = réel − prévu ; écart % = réel / prévu − 1 |
| 4 | `String Manipulation` | format français, vert si favorable, rouge si défavorable |
| 5 | `Column Filter`, `Column Resorter`, `String to Html` | colonnes affichées, ordre, texte vers HTML |
| 6 | composant `Tableau` | mise en page avec `Table View` et `Text View` |
| 7 | `Report Template Creator`, `Report PDF Writer` | page A4, fichier PDF |

Le workflow lit la base et ne la modifie pas. Prévu = moyenne des trois saisons précédentes sur la même période : ce n'est pas un budget.

## Exécuter

1. Préparer le pilote SQL Server : étapes 1 à 5 du [guide 07](../07_Load_SQL_Server/README.md).
2. Vérifier que l'extension `KNIME Reporting` est installée.
3. Importer `08_Reporting.knwf`.
4. Adapter le serveur dans le connecteur et le chemin du PDF dans `Report PDF Writer`. Le chemin livré est `C:\Users\sdour\Documents\Reporting_MTI_Tableau.pdf`.
5. `Execute all`. Le PDF existant est remplacé.

## Changer de période

La saison et le mois sont au début de la requête « Réel et prévu ». Les en-têtes « mai 2026 » et « 2025/26 » sont dans le composant `Tableau`.

## Résultats mesurés

| Contrôle | Résultat |
|---|---|
| Nœuds terminés | 17 sur 17 |
| Lignes du tableau comparées à la version précédente du rapport, en deux pages | identiques |

Le `.knwf` contient le workflow exécuté, réinitialisé et sans données. Sa réimportation n'a pas été testée.

## Si l'exécution reste bloquée

Pendant les essais, la lecture SQL est restée en attente deux fois : une machine virtuelle occupait la mémoire de l'ordinateur et SQL Server n'en avait plus assez. Fermer les machines virtuelles et les applications lourdes, puis relancer. La requête limite déjà sa mémoire.
