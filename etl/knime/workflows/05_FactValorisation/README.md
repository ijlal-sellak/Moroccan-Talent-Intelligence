# 05_FactValorisation

## Workflow livré

Fichier : [`05_FactValorisation.knwf`](../05_FactValorisation.knwf), 10 nœuds, exécuté.

`clean_player_valuations` → joueur (`dim_joueur`) → profils liés au Maroc → `fact_valorisation`.

- **Sortie : 5 720 lignes**, une par joueur et date, égales au recalcul pandas depuis les CSV.
- Colonnes : `player_id`, `date_sk`, `valeur_marchande_eur`.
- Aucun club, championnat ni filtre européen, conformément à la règle métier 12.

L'unicité joueur/date est contrôlée dans 02 puis dans 06. Les statistiques de valeur sont produites dans 06. Non réalisé : export CSV, recherche des clés SQL.

## Spécification initiale (16 décembre 2026)

Conservée comme référence : le workflow livré s'en écarte là où la section précédente l'indique. Les identifiants de nœuds ci-dessous ne sont pas ceux du fichier `.knwf`.

Entrées : clean_player_valuations, DimJoueur, DimDate. Sortie : une estimation EUR par joueur/jour, liée uniquement aux deux dimensions. Périmètre des profils liés au Maroc, toutes dates ; aucun club ni championnat attribué par supposition.

| ID / nœud exact | Configuration | Connexions |
|---|---|---|
| V01 Table Reader (trois instances) | valorisations et deux dimensions | → V02 et recherches |
| V02 Column Filter | player_id, date, market_value_in_eur, traçabilité | valuations → V02 |
| V03 Duplicate Row Filter | colonnes métier identiques, une ligne conservée ; copies vers rejets tracés | V02 → V03 |
| V04 GroupBy | player_id/date ; Count et Count Distinct market_value_in_eur | V03 → V04 |
| V05 Joiner + Rule Engine + Rule-based Row Splitter | rattacher V04 à V03 ; count > 1 ou valeurs distinctes > 1 → KEY_CONFLICT ; tout le groupe rejeté | V03 + V04 → V05 |
| V06 motif J | player_id → DimJoueur.player_id ; statut et clé persistée si disponible | V05 + DimJoueur → V06 |
| V07 Row Filter | morocco_link = TRUE ; exclus comptés séparément | V06 → V07 |
| V08 motif J | date → DimDate.date | V07 + DimDate → V08 |
| V09 Column Filter | player_id, date, market_value_in_eur ; puis uniquement FK joueur/date et mesure selon DDL quand validé | V08 → V09 |
| V10 Table Writer + CSV Writer | reference_FactValorisation | V09 → V10 |
| V11 GroupBy | min, max, moyenne, médiane, count de market_value_in_eur ; jamais somme historique comme KPI | branche V09 → V11 → rapport |

Les conversions et rejets de dates, valeurs négatives, invalides et manquantes ont déjà eu lieu dans 02. Réexécuter les contrôles d'unicité après la normalisation au jour. Un doublon contradictoire n'est ni sommé ni arbitré par la valeur maximale. Aucune recherche DimClub, DimCompetition ou DimSaison.
