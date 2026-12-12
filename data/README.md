# Données brutes — Moroccan Talent Intelligence

## 1. Provenance et Version
- **Source** : Kaggle « Football Data from Transfermarkt » (auteur : davidcariboo)
- **Date de téléchargement** : Décembre 2026
- **Snapshot (Fraîcheur des données)** : D'après la documentation officielle du dataset, les données s'arrêtent au :
  - Matchs (`games`) : 06/07/2026
  - Apparitions (`appearances`) : 28/06/2026
  - Valorisations (`player_valuations`) : 12/06/2026

## 2. Volumétrie
| Fichier | Lignes | Colonnes |
|---|---|---|
| appearances.csv | 1 894 350 | 13 |
| clubs.csv | 796 | 17 |
| competitions.csv | 65 | 11 |
| countries.csv | 124 | 8 |
| games.csv | 88 958 | 23 |
| national_teams.csv | 124 | 17 |
| player_valuations.csv | 656 301 | 6 |
| players.csv | 50 149 | 26 |

## 3. Empreintes SHA-256
*Ces empreintes permettent de garantir que tous les membres du groupe utilisent exactement les mêmes fichiers (même version).*
*(Copiez-collez ici les hashs complets générés dans votre notebook à l'Étape 2)*

## 4. Limites connues et Précautions d'usage
- **Données historiques** : Le dataset ne sera plus mis à jour (pipeline stoppé en juillet 2026). Le tableau de bord devra afficher cette date de fraîcheur.
- **Repérage "Maroc"** : 379 joueurs ont la citoyenneté marocaine (dont 276 avec au moins 1 match). Attention aux faux positifs (ex: "Comoros"). La citoyenneté ne prouve pas l'éligibilité FIFA.
- **Périmètre Europe** : Il sera déterminé séparément via le pays de la ligue du club.
- **Intégrité des données** : 0 doublon sur les clés primaires. Cependant, la table `games` contient environ 14 % d'identifiants de clubs introuvables dans `clubs` (probablement des divisions amateures). Le Membre 3 (ETL) devra gérer ces orphelins.