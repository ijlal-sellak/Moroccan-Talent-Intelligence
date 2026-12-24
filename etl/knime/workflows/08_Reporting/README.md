# 08_Reporting

Crée dans KNIME le reporting réel et prévu de mai 2026 et de la saison 2025/26, au format PDF. Exécuté le 24 décembre 2026 dans KNIME Analytics Platform 5.12.0, sur la base locale `DW_MoroccanTalent`.

Résultat : [`Reporting_MTI_KNIME.pdf`](../../../../docs/reports/Reporting_MTI_KNIME.pdf), deux pages.

![Workflow exécuté](execution_reelle.png)

## Principe

| Étape | Nœud | Rôle |
|---|---|---|
| 1 | `Microsoft SQL Server Connector` | connexion au data warehouse, authentification Windows |
| 2 | 3 `DB Query Reader` | performances réelles et prévues ; valeur marchande ; chiffres des phrases |
| 3 | 6 `Math Formula` | écart = réel − prévu ; écart % = réel / prévu − 1 |
| 4 | `String Manipulation` | format français, vert si favorable, rouge si défavorable |
| 5 | `Column Filter`, `Column Resorter`, `String to Html` | colonnes affichées, ordre, texte vers HTML |
| 6 | `Table Row to Variable` | place les chiffres dans « Ce qu'il faut retenir » |
| 7 | composants `Page 1` et `Page 2` | mise en page avec `Table View` et `Text View` |
| 8 | `Report Template Creator`, `Report Page Break`, `Report PDF Writer` | page A4, saut de page, fichier PDF |

Le workflow lit la base et ne la modifie pas. Prévu = moyenne des trois saisons précédentes sur la même période : ce n'est pas un budget.

## Exécuter

1. Préparer le pilote SQL Server : étapes 1 à 5 du [guide 07](../07_Load_SQL_Server/README.md).
2. Vérifier que l'extension `KNIME Reporting` est installée.
3. Importer `08_Reporting.knwf`.
4. Adapter le serveur dans le connecteur et le chemin du PDF dans `Report PDF Writer`. Le chemin livré est `C:\Users\sdour\Documents\Reporting_MTI_KNIME.pdf`.
5. `Execute all`. Le PDF existant est remplacé.

## Changer de période

La saison et le mois sont au début de la requête « Réel et prévu » et de la requête « Chiffres des phrases » ; la date de valeur est au début de la requête « Valeur marchande » et dans celle des phrases. Les titres et les commentaires sont dans les composants `Page 1` et `Page 2` : ils sont écrits pour mai 2026 et doivent être relus.

## Résultats mesurés

| Contrôle | Résultat |
|---|---|
| Nœuds terminés | 33 sur 33 |
| Durée de l'exécution livrée | 18 s |
| 30 lignes de chiffres comparées au [premier PDF](../../../../docs/reports/Reporting_MTI_2025_26.pdf) | identiques |
| Phrases « Ce qu'il faut retenir » | identiques |

Le `.knwf` contient le workflow exécuté, réinitialisé et sans données. Sa réimportation n'a pas été testée.

## Si l'exécution reste bloquée

Pendant les essais, la lecture SQL est restée en attente deux fois : une machine virtuelle occupait la mémoire de l'ordinateur et SQL Server n'en avait plus assez. Fermer les machines virtuelles et les applications lourdes, puis relancer. Les requêtes limitent déjà leur mémoire et s'exécutent l'une après l'autre.
