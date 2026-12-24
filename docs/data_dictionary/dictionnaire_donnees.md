# Dictionnaire de données

Décrit les sept tables `dbo` de `DW_MoroccanTalent` après migration (modèle V2). La colonne « Observé » vient des données chargées. Types et contraintes : [`04_Create_Dimensions.sql`](../../sql/dimensions/04_Create_Dimensions.sql), [`05_Create_Facts.sql`](../../sql/facts/05_Create_Facts.sql), [`06_Constraints_Indexes.sql`](../../sql/facts/06_Constraints_Indexes.sql).

PK : clé primaire. FK : clé étrangère. UQ : unicité. NULL signifie « inconnu », jamais zéro.

## dim_joueur

Grain : un joueur. Clé métier : `player_id`. 50 149 lignes.

| Colonne | Type | NULL | Clé | Source | Définition | Observé |
|---|---|---|---|---|---|---|
| `joueur_sk` | INT IDENTITY | non | PK | SQL Server | Clé technique, attribuée au premier chargement puis conservée | une valeur par ligne |
| `player_id` | INT | non | UQ | players.player_id | Identifiant source | 50 149 valeurs distinctes |
| `nom` | NVARCHAR(150) | non |  | players.name | Nom affiché ; non unique | 48 825 valeurs distinctes |
| `date_naissance` | DATE | oui |  | players.date_of_birth | Sert aux calculs d’âge | 1968-07-31 à 2011-02-23 ; 49 NULL (0,1 %) |
| `pays_naissance` | NVARCHAR(100) | oui |  | players.country_of_birth | Pays de naissance déclaré | 211 valeurs distinctes ; 5 885 NULL (11,7 %) |
| `citoyennete` | NVARCHAR(100) | oui |  | players.country_of_citizenship | Citoyenneté déclarée | 202 valeurs distinctes ; 269 NULL (0,5 %) |
| `poste` | NVARCHAR(80) | non |  | players.position | Attack, Midfield, Defender, Goalkeeper, Missing | 5 valeurs distinctes |
| `sous_poste` | NVARCHAR(100) | oui |  | players.sub_position | Poste détaillé | 13 valeurs distinctes ; 586 NULL (1,2 %) |
| `statut_reperage` | NVARCHAR(100) | non |  | calculé dans KNIME 03 | Lien déclaré avec le Maroc ; ne prouve pas l’éligibilité FIFA | 4 valeurs distinctes |

## dim_club

Grain : un club. Clé métier : `club_id`. 796 lignes.

| Colonne | Type | NULL | Clé | Source | Définition | Observé |
|---|---|---|---|---|---|---|
| `club_sk` | INT IDENTITY | non | PK | SQL Server | Clé technique | une valeur par ligne |
| `club_id` | INT | non | UQ | clubs.club_id | Identifiant source | 796 valeurs distinctes |
| `nom_club` | NVARCHAR(150) | non |  | clubs.name | Nom du club | 796 valeurs distinctes |
| `domestic_competition_id` | NVARCHAR(30) | non |  | clubs.domestic_competition_id | Code du championnat domestique ; sans FK car COL1 est absent de competitions | 32 valeurs distinctes |
| `championnat` | NVARCHAR(150) | oui |  | competitions.name | Championnat domestique ; NULL pour les 20 clubs COL1 | 28 valeurs distinctes ; 20 NULL (2,5 %) |
| `pays` | NVARCHAR(100) | oui |  | competitions.country_name | Pays du championnat | 31 valeurs distinctes ; 20 NULL (2,5 %) |
| `est_europeen` | BIT | oui |  | competitions.confederation | 1 si confédération `europa` ; inclut Turquie et Russie | 2 valeurs distinctes ; 20 NULL (2,5 %) |

## dim_competition

Grain : une compétition. Clé métier : `competition_id`. 65 lignes.

| Colonne | Type | NULL | Clé | Source | Définition | Observé |
|---|---|---|---|---|---|---|
| `competition_sk` | INT IDENTITY | non | PK | SQL Server | Clé technique | une valeur par ligne |
| `competition_id` | NVARCHAR(30) | non | UQ | competitions.competition_id | Code source | 65 valeurs distinctes |
| `nom_competition` | NVARCHAR(150) | non |  | competitions.name | Nom ; peut se répéter entre pays | 62 valeurs distinctes |
| `type_competition` | NVARCHAR(100) | non |  | competitions.type | Championnat, coupe, coupe internationale, sélections, autre | 5 valeurs distinctes |
| `pays` | NVARCHAR(100) | oui |  | competitions.country_name | NULL pour les compétitions internationales | 31 valeurs distinctes ; 12 NULL (18,5 %) |
| `confederation` | NVARCHAR(30) | non |  | competitions.confederation | Confédération | 5 valeurs distinctes |

## dim_date

Grain : un jour. Clé métier : `date_complete`. 9 665 lignes.

| Colonne | Type | NULL | Clé | Source | Définition | Observé |
|---|---|---|---|---|---|---|
| `date_sk` | INT | non | PK | calculé | Date au format AAAAMMJJ | 9 665 valeurs distinctes |
| `date_complete` | DATE | non | UQ | calendrier généré | Jour | 2000-01-20 à 2026-07-06 |
| `annee` | SMALLINT | non |  | calculé | Année | 27 valeurs distinctes |
| `trimestre` | TINYINT | non |  | calculé | 1 à 4 | 4 valeurs distinctes |
| `mois` | TINYINT | non |  | calculé | 1 à 12 | 12 valeurs distinctes |
| `nom_mois` | NVARCHAR(20) | non |  | calculé | Mois en français | 12 valeurs distinctes |
| `jour` | TINYINT | non |  | calculé | Jour du mois | 31 valeurs distinctes |

## dim_saison

Grain : une saison. Clé métier : `saison`. 18 lignes.

| Colonne | Type | NULL | Clé | Source | Définition | Observé |
|---|---|---|---|---|---|---|
| `saison_sk` | INT IDENTITY | non | PK | SQL Server | Clé technique | une valeur par ligne |
| `saison` | SMALLINT | non | UQ | games.season | Année de début : 2025 = 2025/26 | 18 valeurs distinctes |
| `libelle` | NVARCHAR(20) | non |  | games.season | Même valeur en texte ; Power BI affiche 2025/26 | 18 valeurs distinctes |

## fact_performance

Grain : un joueur dans un match. Clé métier : `appearance_id`, et le couple `joueur_sk` + `game_id`. 22 263 lignes.

| Colonne | Type | NULL | Clé | Source | Définition | Observé |
|---|---|---|---|---|---|---|
| `appearance_id` | NVARCHAR(50) | non | UQ | appearances.appearance_id | Identifiant source de l’apparition | 22 263 valeurs distinctes |
| `game_id` | INT | non | UQ (avec joueur_sk) | appearances.game_id | Match : dimension dégénérée | 17 137 valeurs distinctes |
| `joueur_sk` | INT | non | PK, FK | appearances.player_id | Vers `dim_joueur` | 278 valeurs distinctes |
| `club_sk` | INT | non | PK, FK | appearances.player_club_id | Club de l’apparition, pas le club actuel | 251 valeurs distinctes |
| `competition_sk` | INT | non | PK, FK | appearances.competition_id | Vers `dim_competition` | 41 valeurs distinctes |
| `date_sk` | INT | non | PK, FK | games.date | Vers `dim_date` | 3 092 valeurs distinctes |
| `saison_sk` | INT | non | PK, FK | games.season | Vers `dim_saison` | 14 valeurs distinctes |
| `minutes_jouees` | SMALLINT | non |  | appearances.minutes_played | Additive | 1 à 120 |
| `buts` | SMALLINT | non |  | appearances.goals | Additive | 0 à 5 |
| `passes_decisives` | SMALLINT | non |  | appearances.assists | Additive | 0 à 4 |
| `cartons_jaunes` | SMALLINT | non |  | appearances.yellow_cards | Additive | 0 à 2 |
| `cartons_rouges` | SMALLINT | non |  | appearances.red_cards | Additive | 0 à 1 |

## fact_valorisation

Grain : une estimation par joueur et par date. Clé métier : couple `joueur_sk` + `date_sk`. 5 720 lignes.

| Colonne | Type | NULL | Clé | Source | Définition | Observé |
|---|---|---|---|---|---|---|
| `joueur_sk` | INT | non | PK, FK | player_valuations.player_id | Vers `dim_joueur` | 357 valeurs distinctes |
| `date_sk` | INT | non | PK, FK | player_valuations.date | Vers `dim_date` | 1 292 valeurs distinctes |
| `valeur_marchande_eur` | DECIMAL(18,2) | non |  | player_valuations.market_value_in_eur | Estimation en euros ; jamais additive dans le temps | 10 000 à 80 000 000 € |

## Valeurs de statut_reperage

| Valeur | Joueurs | Population étudiée |
|---|---:|---|
| Non identifié | 49 762 | non |
| Citoyenneté marocaine | 265 | oui |
| Citoyenneté et naissance marocaines | 114 | oui |
| Naissance au Maroc - à vérifier | 8 | oui |

Les 387 joueurs des trois statuts liés au Maroc forment la population étudiée. Les autres restent dans le référentiel et n’ont aucun fait.

## Tables techniques

| Table | Rôle |
|---|---|
| `stg.*` (7 tables) | Copie des tables KNIME avant chargement ; vidée à chaque lot |
| `stg.journal_chargement` | Étape, début, fin, statut, lignes ajoutées ou modifiées, message d’erreur |
| `mig.fact_performance_cles_v1`, `mig.fact_valorisation_cles_v1` | Anciennes clés techniques, conservées par la migration ; absentes d’une base neuve |
