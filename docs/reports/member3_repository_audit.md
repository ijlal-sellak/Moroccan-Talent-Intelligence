# Audit local — membre 3 — 16 décembre 2026

## Dépôt et contributions

- Racine : `C:\Users\sdour\Moroccan-Talent-Intelligence`.
- Départ sur `main`, commit `48798a5` ; passage sur la branche **déjà existante** `feature/member3-data-quality`, commit `418e880`.
- `git rev-list --left-right --count HEAD...main` : `0 2`. La branche membre 3 est en retard de deux commits ; aucun merge/rebase réalisé.
- Fichier non suivi initial : dossier imbriqué `Moroccan-Talent-Intelligence/`, contenant une autre copie du projet. Il n'a pas été modifié.
- Inventaire suivi parcouru avec `git ls-files`, arborescence locale et recherche récursive. Aucun AGENTS.md trouvé dans le dépôt. Dossiers `sql/staging`, `sql/dimensions`, `sql/facts`, `sql/views`, `sql/validation` : placeholders, aucun `.sql`. Dossiers KNIME, docs et tests : placeholders avant cette contribution.
- Le README racine propose encore Pentaho et un benchmark ; il n'est pas modifié ici. La contribution membre 3 applique le choix final KNIME fourni par l'utilisateur. Signaler à l'équipe la mise à jour future de cette documentation générale.
- Membre 1 : aucun script SQL local analysable ; impossible de confirmer les attributs physiques des sept tables de la constellation.
- Membre 2 : `notebooks/01_data_profiling.ipynb` est vide sur la branche membre 3. La version sur `main` a été lue via `git show`, ainsi que `data/README.md` sur main et l'inventaire des captures session_01. Elle décrit chargement, SHA-256, doublons/nulls, clés, orphelins, bornes temporelles et repérage Maroc. Ses volumes ne sont pas des mesures de cette exécution.
- Points repris/améliorés : hash complet, contrôles de conflits de clés distincts des doublons, jetons Maroc exacts sans faux positif Comoros, jointures plusieurs-vers-un contrôlées, club historique, absence de déduction d'éligibilité officielle. Le notebook 01 n'a pas été modifié.

## Recherche des entrées et outils

Aucun des six CSV dans le dépôt, y compris la copie imbriquée. Recherche de `players.csv` dans Downloads, Documents, Desktop, OneDrive, le dossier utilisateur data et transfer-work : aucun résultat. Les recherches sont limitées à ces emplacements ; cela ne prouve pas leur absence de tous les disques ou archives locales. Une demande de chemin a été adressée à l'utilisateur.

Fichiers manquants du dossier source configuré : **players.csv, clubs.csv, competitions.csv, appearances.csv, games.csv, player_valuations.csv**. Les colonnes attendues dans le code restent un contrat provisoire ; aucune colonne réelle n'a été prétendument observée.

KNIME : absent de PATH et non trouvé dans les emplacements inspectés de Program Files, AppData/Local/Programs et dossiers utilisateur de premier niveau. Une installation portable ailleurs reste possible. Aucun `.knwf` fabriqué, aucune exécution native revendiquée. Aucun accès SQL Server ni chargement DW.

## Problèmes rencontrés et résolution

- Lancement PowerShell sandbox impossible, erreur Windows 740 : commandes relancées avec le mécanisme d'élévation autorisé.
- Encodage console Windows lors de la lecture du notebook : corrigé par `python -X utf8`.
- Venv existant sans dépendances DQ : dépendances installées dans ce venv. Première tentative pip interrompue par un délai réseau ; installation via le fichier requirements réussie.
- Graphique sans CSV : colonne de compteurs vide de type object incompatible avec nlargest ; conversion numérique explicite ajoutée.
- Table joueurs vide après rejet de schéma : booléens de repérage convertis explicitement en bool ; test de régression ajouté.
- Avertissement pandas de concaténation de rejets vides : concaténation évitée pour les sorties vides et types de rejets harmonisés.
- Avertissements Jupyter Windows/TCP : exécution locale terminée ; aucun échec de cellule.

## Preuves finales

- `docs/reports/member3_tests.txt` : 10 tests réussis sur fixtures synthétiques temporaires.
- `docs/reports/member3_verification.json` : 5 cellules notebook exécutées, deux classeurs relus, versions enregistrées.
- `pip check` : `No broken requirements found.`
- Aucun fichier suivi préexistant modifié ; nouveaux fichiers seulement. Le contrôle Git des espaces n'a signalé aucune erreur sur les différences suivies ; la revue avant commit doit également inclure les fichiers nouvellement ajoutés.
- Rapport réel : six fichiers manquants, contrôles dépendants NOT_RUN. Le mapping physique est vide et explicitement bloqué. Aucune validation sur le snapshot Transfermarkt, le DDL ou KNIME natif n'est déclarée.

Voir `etl/knime/README_MEMBER3.md` pour la liste exhaustive des fichiers, les commandes, les captures demandées et les actions manuelles restantes.
