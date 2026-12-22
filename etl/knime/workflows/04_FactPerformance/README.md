# 04_FactPerformance

## Workflow livré

Fichier : [`04_FactPerformance.knwf`](../04_FactPerformance.knwf), 18 nœuds, exécuté.

`clean_appearances` → joueur (`dim_joueur`) → profils liés au Maroc → match (`clean_games`) → cohérence date et compétition → club historique (`dim_club`) → `est_europeen = 1` → `fact_performance`.

- **Sortie : 22 263 lignes**, une par joueur et match, égales au recalcul pandas depuis les CSV.
- `rejects_fact_performance_match` est vide : aucune incohérence de date ou de compétition avec le match.
- Colonnes : `appearance_id`, `game_id`, `player_id`, `club_id`, `competition_id`, `date_sk`, `saison`, `minutes_jouees`, `buts`, `passes_decisives`, `cartons_jaunes`, `cartons_rouges`, `statut_reperage`.
- Le filtre européen n'exclut aucune ligne. Il conserve 2 467 lignes de clubs turcs et russes, que la règle métier 9 exclurait : voir [Point à trancher](../README.md#point-à-trancher--turquie-et-russie).

Les relations vers les cinq dimensions sont contrôlées dans 06. Non réalisé : export de toutes les performances avant filtrage, export CSV, recherche des clés SQL.

## Spécification initiale (16 décembre 2026)

Conservée comme référence : le workflow livré s'en écarte là où la section précédente l'indique. Les identifiants de nœuds ci-dessous ne sont pas ceux du fichier `.knwf`.

Entrées : clean_appearances, clean_games, les cinq références de dimensions ; pour le chargement futur, correspondances SQL réelles des clés. Sorties : toutes performances valides et performances Maroc/Europe, rejets de recherche, sommes de contrôle.

| ID / nœud exact | Configuration | Connexions |
|---|---|---|
| P01 Table Reader (sept instances) | appearances, games, cinq dimensions | vers jointures |
| P02 motif J | appearances.game_id → games.game_id ; importer season, date_game, competition_id_game, home/away_club_id | appearances + games → P02 |
| P03 Rule Engine + Rule-based Row Splitter | date/compétition identiques, club historique participant ; sinon GAME_INCONSISTENCY | P02 → P03 ; rejets → R |
| P04 motif J | player_id → DimJoueur.player_id ; importer morocco_link | P03 + DimJoueur → P04 |
| P05 motif J | player_club_id → DimClub.club_id ; importer europe_scope du championnat domestique | P04 + DimClub → P05 |
| P06 motif J | games.competition_id → DimCompetition.competition_id ; garder compétition du match | P05 + DimCompetition → P06 |
| P07 motif J | date du match → DimDate.date | P06 + DimDate → P07 |
| P08 motif J | games.season → DimSaison.season | P07 + DimSaison → P08 |
| P09 Table Writer | reference_FactPerformance_all_valid.table | branche P08 → P09 |
| P10 Rule Engine + Rule-based Row Splitter | morocco_link TRUE ET europe_scope EUROPE ; autres → excluded_scope (pas rejets DQ) | P08 → P10 |
| P11 Constant Value Column | appearance_count = 1, mesure conceptuelle à mapper seulement si DDL compatible | P10 valide → P11 |
| P12 Column Filter | player_id, game_id, player_club_id, compétition du match, date, season, minutes_played, goals, assists, yellow_cards, red_cards, traçabilité | P11 → P12 |
| P13 GroupBy | player_id/game_id ; Count ; contrôler que chaque count = 1 | branche P12 → P13 |
| P14 Table Writer + CSV Writer | reference_FactPerformance ; schéma conceptuel, pas de clés SQL fabriquées | P12 → P14 |

Les cinq recherches P04–P08 fourniront les cinq FK physiques seulement après lecture des clés SQL. Toutes les FK doivent être présentes. Le club actuel de players est exclu du calcul historique. Contrôler les volumes avant/après chaque motif J et la somme des minutes/buts/assists avant et après résolution des clés, à périmètre identique.
