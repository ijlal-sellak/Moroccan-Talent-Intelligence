# Modèle sémantique

Source : [`MTI.SemanticModel`](../dashboards/MTI.SemanticModel/definition/). Mode import. Seules les sept tables `dbo` sont chargées ; `stg` et `mig` ne le sont pas.

![Modèle dans Power BI Desktop](../screenshots/05_modele_semantique.png)

## Relations

| Dimension (1) | Fait (N) | Clé | Filtre |
|---|---|---|---|
| `dim_joueur` | `fact_performance` | `joueur_sk` | dimension vers fait |
| `dim_club` | `fact_performance` | `club_sk` | dimension vers fait |
| `dim_competition` | `fact_performance` | `competition_sk` | dimension vers fait |
| `dim_date` | `fact_performance` | `date_sk` | dimension vers fait |
| `dim_saison` | `fact_performance` | `saison_sk` | dimension vers fait |
| `dim_joueur` | `fact_valorisation` | `joueur_sk` | dimension vers fait |
| `dim_date` | `fact_valorisation` | `date_sk` | dimension vers fait |

Aucune relation bidirectionnelle, aucune relation entre faits. Les clés et les colonnes des faits sont masquées : on passe par les mesures.

## Population affichée

Un filtre de rapport verrouillé garde les 387 joueurs liés au Maroc (`Périmètre = Population étudiée`). Les 50 149 joueurs du référentiel ne sont pas présentés comme des talents marocains.

## Ajouts au modèle

| Élément | Rôle |
|---|---|
| Colonnes calculées | poste en français, saison `2025/26`, championnat avec pays, trimestre, mois et année, périmètre |
| Hiérarchies | Calendrier ; Pays et club ; Type et compétition |
| `Seuil minutes` | minimum de minutes des classements par 90 min, 450 par défaut |
| `Tranches de valeur` | regroupement des joueurs par valeur |
| Paramètres `Serveur`, `Base` | connexion modifiable sans toucher aux requêtes |

Pages masquées : `Profil du joueur` (extraction) et `Infobulle joueur`.
