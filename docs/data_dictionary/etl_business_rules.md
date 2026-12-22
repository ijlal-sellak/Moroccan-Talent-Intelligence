# Règles ETL — membre 3

Statut : référence Python exécutable ; workflows KNIME construits et exécutés le 22 décembre 2026, avec un écart sur la règle 9 (Turquie et Russie) et des éléments non réalisés, décrits dans [`etl/knime/workflows/README.md`](../../etl/knime/workflows/README.md). Aucun DDL du membre 1 disponible dans cette copie. Les noms physiques, longueurs, nullabilités, clés techniques, contraintes et mesures SQL ne sont donc pas validés. Le classeur `data_mapping.xlsx` sépare les colonnes observées, les propositions logiques et le mapping physique (vide tant que bloqué).

## Contrats et granularités

| Source attendue | Clé candidate | Grain attendu | Utilisation |
|---|---|---|---|
| players | player_id | un profil | DimJoueur |
| clubs | club_id | un club | DimClub |
| competitions | competition_id | une compétition | DimCompetition |
| games | game_id | un match | date, saison, compétition et participants |
| appearances | appearance_id ; unicité supplémentaire player_id/game_id | un joueur dans un match | FactPerformance |
| player_valuations | player_id/date | une estimation par joueur et jour | FactValorisation |

Ces clés et les colonnes de `REQUIRED` sont des attentes à vérifier, pas un inventaire de CSV indisponibles. Les colonnes supplémentaires sont conservées dans les exports normalisés et répertoriées dans le rapport. Un fichier illisible ou absent n'arrête pas les contrôles indépendants. Un schéma incomplet bloque ses lignes et les traitements dépendants. `NOT_RUN` n'est jamais un succès.

## Ordre et transformations

1. Lire les CSV UTF-8, séparateur virgule, guillemets doubles, en chaînes. Seule la chaîne vide est nulle à la lecture : un nom tel que `NA` ne doit pas disparaître. Calculer le SHA-256 complet, conserver les chemins et numéros de lignes (en-tête = ligne 1). La copie originale n'est jamais réécrite.
2. Supprimer les espaces de bordure. Identifiants numériques : retirer uniquement un suffixe `.0` exact et les zéros de tête, conserver une chaîne sans passage par flottant. Rejeter négatifs, zéro, décimaux non entiers et texte. `competition_id` et `appearance_id` restent textuels ; ne pas transformer `FR1` en numérique. Les identifiants nuls obligatoires sont rejetés.
3. Compter séparément les doublons exacts originaux, les doublons après normalisation et les clés répétées. Un doublon entièrement identique conserve une ligne et trace les copies. Si une clé porte plusieurs contenus distincts, rejeter toutes les versions. Aucun choix arbitraire de la première valorisation ou somme de valeurs concurrentes. Répéter ce contrôle sur le couple joueur/match, indépendamment d'appearance_id.
4. Convertir les dates ISO 8601 et normaliser au jour. Dates impossibles ou ambiguës : rejet, sans supposer jour/mois. Date de match ou valorisation absente : rejet. Dates facultatives absentes : NULL. Les bornes observées sont calculées ; aucune borne historique du notebook 01 n'est présumée.
5. Convertir les numériques explicitement. Rejeter texte invalide, infinis, négatifs et fractions dans les compteurs. Ne pas remplacer des minutes, buts, cartons ou valeurs marchandes manquants par zéro. Une estimation de zéro est conservée comme telle ; elle n'est pas un NULL. Une valeur extrême positive n'est pas supprimée sur la seule base de sa taille. Saison entière comprise entre 1800 et 2200 : garde technique, pas preuve d'une saison sportive cohérente. Les plages réelles restent à examiner.
6. Contrôler toutes les relations déclarées dans `RELATIONS`, avec un décompte de lignes orphelines. Pour l'acceptation, appliquer les dépendances compétition → club → match → apparition, puis joueur → valorisation. Une clé parente absente ou rejetée bloque l'enfant. Les NULL sont également bloquants sur ces liens. L'absence du club actuel d'un profil, d'un club adversaire du match ou d'un club de valorisation est auditée mais ne supprime pas automatiquement le profil ou l'historique valide.
7. Joindre plusieurs-vers-un seulement : les parents doivent être uniques et non nuls. Vérifier `appearances.date = games.date`, la compétition identique et l'appartenance du club historique aux deux participants du match. Rejeter les divergences. Ne jamais remplacer `player_club_id` par le club actuel de `players`. Les deux champs représentent des temporalités différentes.
8. Normaliser les libellés de pays par espaces/casse pour la comparaison. Repérage Maroc par jetons exacts séparés par virgule, point-virgule, barre verticale ou `/`, parmi `Morocco`, `Maroc`, `MAR`, `MA`. Produire deux booléens indépendants citoyenneté/naissance puis leur union. `Comoros` ne correspond pas. Les formes non reconnues nécessitent une table d'alias contrôlée ; aucune recherche approximative. Le repérage ne confirme pas l'éligibilité FIFA.
9. Europe : relier le club historique à son championnat domestique puis à `competitions.country_name`. La liste géographique versionnée est `EUROPE` dans le moteur. Les pays transcontinentaux et Chypre sont `REVIEW`, les absences `UNKNOWN`, le reste `OUTSIDE_OR_UNMAPPED` (ne pas prétendre que tout libellé inconnu désigne un pays hors Europe). Le filtrage ne retient que `EUROPE`. Une compétition internationale sans pays ne doit pas être interprétée comme un pays de club. Limite : le championnat domestique du référentiel clubs peut être contemporain ; le dataset disponible ne prouve pas son historique. Documenter cette approximation lors de la validation métier.
10. Construire DimDate sur chaque jour entre min et max des dates valides de games et player_valuations, jours bissextiles inclus. `date_key_reference = YYYYMMDD` est une clé de comparaison locale ; le DDL décidera si la clé SQL suit ce format ou une identité. DimSaison : valeurs source distinctes ; ne pas déduire systématiquement une frontière au 1er juillet ni un libellé N/N+1.
11. Produire FactPerformance à une ligne joueur/match, dans le périmètre profils liés au Maroc ET club européen. `FactPerformance_all_valid` permet de mesurer l'exclusion de périmètre. Garder les clés métier joueur, club historique, compétition du match, date, saison et les mesures sources. Une apparition acceptée représente un compteur d'apparition de 1 si cette mesure existe dans le DDL.
12. FactValorisation : profils liés au Maroc, toutes dates ; une ligne joueur/jour, mesure en EUR. La table n'a que les relations DimJoueur et DimDate. Aucune attribution de club historique supposée et aucun filtre européen à une date que les sources ne permettent pas de prouver. Les valeurs ne sont pas additives dans le temps ; comparer une dernière valeur à une autre date, avec dénominateur non nul pour un taux.

## Clés techniques et chargement futur

Les fichiers `reference_*` sont des références par clés métier, pas des tables prêtes à charger dans le schéma physique. Les dimensions exportées contiennent le référentiel accepté complet pour simplifier les recherches. Après réception du DDL : renseigner **chaque** colonne cible dans `validated_mapping`, type SQL exact, PK/FK, conversion, règle, NULL, rejet et statut. Ajouter les attributs techniques et les attributs cibles absents de la source ; ne pas les masquer.

Lire les clés techniques existantes de SQL Server, vérifier une seule correspondance par clé métier, insérer les nouveaux membres dans une transaction autorisée, puis relire les clés générées. Ne jamais utiliser un compteur KNIME comme clé persistante ; une relance changerait les relations. Rechercher les cinq clés pour FactPerformance, uniquement joueur/date pour FactValorisation. Bloquer toute recherche non résolue. Une ligne « inconnu » de clé 0/-1 est interdite sans contrat du membre 1.

Rejouabilité SQL à implémenter après DDL : contraintes uniques sur les clés métier des dimensions et sur joueur/match et joueur/date des faits ; staging de lot ; transaction ; UPDATE contrôlé puis INSERT des absents ; sérialisation ou verrouillage approprié pour éviter deux insertions concurrentes ; rollback sur anomalie. Les corrections historiques nécessitent une politique SCD explicite. Aucun chargement automatique n'est livré ou exécuté.

## Rejets, traçabilité et contrôles

`rejects_<table>.csv` contient `source_row` et `rejection_reason`. Les rejets de normalisation conservent les valeurs lues ; ceux des jointures conservent les valeurs normalisées. Le numéro de ligne et le hash du fichier permettent de retrouver l'original. Plusieurs raisons locales peuvent concerner la même ligne ; une ligne rejetée n'est pas comptée deux fois dans la réconciliation. Les rejets de relations utilisent la première dépendance bloquante.

Pour chaque table : entrée = acceptés + rejetés, avant filtrage de périmètre. Les sorties de référence peuvent être recalculées sans append. Le manifeste donne les fichiers de référence produits par le dernier run ; ne jamais consommer un ancien fichier absent du manifeste. Les CSV normalisés/rejets ne sont pas des preuves de validation physique SQL. Le rapport Excel ne contient que les inventaires et agrégats, sans dépassement de la limite Excel par les millions de rejets potentiels.

Le moteur charge les tables en mémoire ; tester le snapshot intégral sur une machine disposant de RAM suffisante. Le contrôle des dates suppose des dates ISO sans mélange de fuseaux. Un format ou encodage différent nécessite une adaptation explicite du contrat, suivie des tests.
