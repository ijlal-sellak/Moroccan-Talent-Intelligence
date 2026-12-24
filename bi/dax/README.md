# Les 15 KPI

Mesures DAX du modèle [`MTI.SemanticModel`](../dashboards/MTI.SemanticModel/definition/tables/_Mesures.tmdl), table `_Mesures`. Les valeurs SQL équivalentes sont dans [`10_Business_KPI_Queries.sql`](../../sql/reporting/10_Business_KPI_Queries.sql). La [recette](../validation/Recette_KPI.md) compare les deux : 165 résultats identiques sur 165.

## Règles communes

- **Donnée absente** : la mesure reste vide. Elle ne devient jamais zéro.
- **Division par zéro** : `DIVIDE` renvoie une valeur vide.
- **Date d’analyse** : fin de la période choisie, sans dépasser la dernière valorisation du data warehouse (05/06/2026).
- **Valeur en vigueur** : dernière estimation du joueur dans les 12 mois qui précèdent la date d’analyse. Une seule par joueur.
- **Filtres** : saison, club et compétition n’agissent pas sur les valeurs, car `fact_valorisation` n’a pas ces clés.

## Cinq notions de valeur à ne pas confondre

| | Notion | Mesure |
|---|---|---|
| A | Estimation datée exactement du dernier jour de la période | `Valeur à la date exacte` |
| B | Dernière estimation connue à une date, pour un joueur | KPI 11 |
| C | Moyenne de toutes les estimations de la période | `Moyenne des observations historiques` |
| D | Moyenne des valeurs en vigueur, une par joueur | KPI 12 |
| E | Total des valeurs en vigueur, une par joueur | KPI 14 |

Additionner tout l’historique compterait un même joueur à chaque estimation. Aucune mesure ne le fait.

## Fiches

### KPI 1 — Joueurs actifs

Joueurs distincts ayant au moins une apparition dans la sélection.

```dax
Joueurs actifs =
DISTINCTCOUNT(fact_performance[joueur_sk])
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_performance` | joueur, club, compétition, date, saison | joueurs | `#,0` | vide sans apparition | `COUNT(DISTINCT joueur_sk)` |

Limite : Compte seulement les joueurs apparus dans un club européen : 278 sur 387.

### KPI 2 — Apparitions

Nombre d’apparitions (un joueur dans un match).

```dax
Apparitions =
COUNTROWS(fact_performance)
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_performance` | joueur, club, compétition, date, saison | apparitions | `#,0` | vide sans apparition | `COUNT(*)` |

Limite : Un joueur resté sur le banc n’a pas de ligne.

### KPI 3 — Minutes jouées

Total des minutes jouées.

```dax
Minutes jouées =
SUM(fact_performance[minutes_jouees])
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_performance` | joueur, club, compétition, date, saison | minutes | `#,0` | vide sans apparition | `SUM(minutes_jouees)` |

Limite : Maximum observé : 120 minutes par match.

### KPI 4 — Minutes par apparition

Minutes jouées / apparitions. Vide sans apparition.

```dax
Minutes par apparition =
DIVIDE([Minutes jouées], [Apparitions])
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_performance` | joueur, club, compétition, date, saison | minutes | `#,0.0` | vide sans apparition | `SUM(minutes) / NULLIF(COUNT(*),0)` |

Limite : Ce n’est pas un taux de disponibilité.

### KPI 5 — Buts

Total des buts.

```dax
Buts =
SUM(fact_performance[buts])
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_performance` | joueur, club, compétition, date, saison | buts | `#,0` | vide sans apparition | `SUM(buts)` |

Limite : Comparer à poste égal.

### KPI 6 — Passes décisives

Total des passes décisives.

```dax
Passes décisives =
SUM(fact_performance[passes_decisives])
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_performance` | joueur, club, compétition, date, saison | passes | `#,0` | vide sans apparition | `SUM(passes_decisives)` |

Limite : Définition de Transfermarkt.

### KPI 7 — Cartons jaunes

Total des cartons jaunes.

```dax
Cartons jaunes =
SUM(fact_performance[cartons_jaunes])
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_performance` | joueur, club, compétition, date, saison | cartons | `#,0` | vide sans apparition | `SUM(cartons_jaunes)` |

### KPI 8 — Cartons rouges

Total des cartons rouges. Donnée presque absente de la source en 2025/26 : ne pas interpréter le 0 de cette saison.

```dax
Cartons rouges =
SUM(fact_performance[cartons_rouges])
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_performance` | joueur, club, compétition, date, saison | cartons | `#,0` | vide sans apparition | `SUM(cartons_rouges)` |

### KPI 9 — Buts par 90 min

Buts x 90 / minutes jouées. Vide si aucune minute. Peu fiable sous 450 minutes.

```dax
Buts par 90 min =
DIVIDE([Buts] * 90, [Minutes jouées])
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_performance` | joueur, club, compétition, date, saison | buts par 90 min | `0.00` | vide sans minute | `90.0*SUM(buts)/NULLIF(SUM(minutes),0)` |

Limite : Instable avec peu de minutes : les classements exigent 450 minutes par défaut.

### KPI 10 — Passes décisives par 90 min

Passes décisives x 90 / minutes jouées. Vide si aucune minute. Peu fiable sous 450 minutes.

```dax
Passes décisives par 90 min =
DIVIDE([Passes décisives] * 90, [Minutes jouées])
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_performance` | joueur, club, compétition, date, saison | passes par 90 min | `0.00` | vide sans minute | `90.0*SUM(passes)/NULLIF(SUM(minutes),0)` |

Limite : Même réserve que le KPI 9.

### KPI 11 — Dernière valeur marchande

Dernière estimation connue à la date d’analyse, pour un seul joueur. Vide si plusieurs joueurs.

```dax
Dernière valeur marchande =
VAR D = [Date d'analyse]
VAR NbJoueurs = CALCULATE(DISTINCTCOUNT(fact_valorisation[joueur_sk]), REMOVEFILTERS(dim_date), dim_date[Date] <= D)
VAR DerniereCle = CALCULATE(MAX(fact_valorisation[date_sk]), REMOVEFILTERS(dim_date), dim_date[Date] <= D)
RETURN
    IF(
        NbJoueurs = 1,
        CALCULATE(SUM(fact_valorisation[valeur_marchande_eur]), REMOVEFILTERS(dim_date), fact_valorisation[date_sk] = DerniereCle)
    )
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_valorisation` | joueur, date | euros | `#,0 "€"` | vide si aucun ou plusieurs joueurs | dernière ligne par `ROW_NUMBER()` |

Limite : Peut être ancienne : lire la date affichée à côté.

### KPI 12 — Valeur marchande moyenne

Moyenne des valeurs en vigueur : une valeur par joueur, la dernière des 12 mois précédant la date d’analyse.

```dax
Valeur marchande moyenne =
DIVIDE([Valeur marchande totale à date], [Joueurs valorisés])
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_valorisation` | joueur, date | euros | `#,0 "€"` | vide si aucun joueur valorisé | `AVG` des valeurs en vigueur |

Limite : Tirée vers le haut par quelques joueurs ; médiane au 05/06/2026 : 1 M€.

### KPI 13 — Valeur marchande maximale

Plus haute estimation observée sur la période sélectionnée.

```dax
Valeur marchande maximale =
MAX(fact_valorisation[valeur_marchande_eur])
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_valorisation` | joueur, date | euros | `#,0 "€"` | vide sans estimation | `MAX(valeur_marchande_eur)` |

Limite : Record de la période, pas valeur actuelle.

### KPI 14 — Valeur marchande totale à date

Somme des valeurs en vigueur : une seule valeur par joueur. Ne somme jamais l’historique.

```dax
Valeur marchande totale à date =
VAR D = [Date d'analyse]
RETURN
    CALCULATE(
        SUMX(
            VALUES(fact_valorisation[joueur_sk]),
            VAR DerniereCle = CALCULATE(MAX(fact_valorisation[date_sk]))
            RETURN CALCULATE(SUM(fact_valorisation[valeur_marchande_eur]), fact_valorisation[date_sk] = DerniereCle)
        ),
        REMOVEFILTERS(dim_date),
        dim_date[Date] <= D && dim_date[Date] > EDATE(D, -12)
    )
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_valorisation` | joueur, date | euros | `#,0 "€"` | vide si aucun joueur valorisé | `SUM` des valeurs en vigueur |

Limite : Exclut les joueurs sans estimation depuis 12 mois (170 sur 357).

### KPI 15 — Évolution sur 12 mois

Variation des valeurs en vigueur entre D - 12 mois et D, pour les joueurs valorisés aux deux dates.

```dax
Évolution sur 12 mois =
VAR Cohorte = FILTER(
    ADDCOLUMNS(
        CALCULATETABLE(VALUES(fact_valorisation[joueur_sk]), REMOVEFILTERS(dim_date)),
        "@fin", [Valeur marchande totale à date],
        "@debut", [Valeur en vigueur 12 mois avant]
    ),
    NOT ISBLANK([@fin]) && [@debut] > 0
)
RETURN DIVIDE(SUMX(Cohorte, [@fin]) - SUMX(Cohorte, [@debut]), SUMX(Cohorte, [@debut]))
```

| Table de faits | Dimensions qui filtrent | Unité | Format | Donnée absente | Référence SQL |
|---|---|---|---|---|---|
| `fact_valorisation` | joueur, date | % | `+0.0 %;-0.0 %;0.0 %` | vide sans joueur commun aux deux dates | même cohorte, `SUM(D) / SUM(D-12 mois) - 1` |

Limite : Ignore les joueurs entrés ou sortis entre les deux dates.

## Mesures complémentaires

| Mesure | Rôle |
|---|---|
| `Date d'analyse` | Dernière valorisation du data warehouse, plafonnée par la fin de la période sélectionnée. |
| `Joueurs valorisés` | Joueurs ayant une estimation dans les 12 mois précédant la date d’analyse. |
| `Valeur en vigueur 12 mois avant` | Somme des valeurs en vigueur 12 mois avant la date d’analyse. |
| `Variation sur 12 mois` | Écart en euros entre D - 12 mois et D, même cohorte que l’évolution en pourcentage. |
| `Date de la dernière valorisation` | Date de la dernière estimation connue à la date d’analyse. |
| `Nombre d'estimations` | Estimations enregistrées sur la période. |
| `Valeur à la date exacte` | Notion A. Estimations datées exactement du dernier jour de la période. Vide si aucune. |
| `Moyenne des observations historiques` | Notion C. Moyenne de toutes les estimations de la période, à ne pas confondre avec le KPI 12. |
| `Âge à la date d'analyse` | Âge révolu du joueur sélectionné à la date d’analyse. Vide sans date de naissance. |
| `Âge à la valorisation` | Âge révolu du joueur à la date de sa dernière valorisation. |
| `Contributions offensives` | Buts + passes décisives. |
| `Seuil appliqué` | Minutes minimales choisies ; 450 par défaut. |
| `Buts par 90 min (seuil)` | Buts par 90 minutes, seulement si le joueur atteint le seuil de minutes. |
| `Joueurs par tranche` | Joueurs dont la valeur en vigueur tombe dans la tranche. |
| `Dernière valeur (carte)` | Texte de la carte KPI 11. |
| `Titre joueur` | Titre de la page de profil. |
| `Message joueur` | Explique ce qui manque pour le joueur choisi. |
| `Note de valeur` | Rappelle la date et la portée des valeurs. |
| `Note de sélection` | Décrit la population et la période affichées. |
| `Titre ratio` | Titre du classement avec seuil. |
| `Apparitions (carte)` | Texte de carte : tiret quand la donnée manque. |
| `Minutes jouées (carte)` | Texte de carte : tiret quand la donnée manque. |
| `Buts (carte)` | Texte de carte : tiret quand la donnée manque. |
| `Passes décisives (carte)` | Texte de carte : tiret quand la donnée manque. |
| `Valeur maximale (carte)` | Texte de carte : tiret quand la donnée manque. |
