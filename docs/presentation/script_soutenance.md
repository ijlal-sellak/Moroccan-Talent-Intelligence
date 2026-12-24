# Script de soutenance

Durée visée : 14 minutes environ, dont 3 minutes de démonstration, pour un passage de 15 minutes. Diapositives : [`Presentation_MTI.pptx`](Presentation_MTI.pptx). Le texte de chaque diapositive figure aussi dans les notes de l’orateur.

La répartition de la parole reste à décider par l’équipe.

## Plan

| Partie | Diapositives | Durée |
|---|---|---:|
| Introduction | 1 à 3 | 1:10 |
| Sources | 4 | 0:45 |
| Benchmark et outils | 5 à 6 | 1:35 |
| ETL et transformation | 7 à 9 | 2:30 |
| Data warehouse | 10 à 11 | 1:20 |
| Dashboard | 12 à 13 | 3:40 |
| Reporting | 14 à 17 | 2:30 |
| Conclusion | 18 | 0:20 |

## Texte

**1. Moroccan Talent Intelligence** (0:00 à 0:15)

Bonjour. Nous présentons Moroccan Talent Intelligence, un projet décisionnel sur les joueurs liés au Maroc qui évoluent en Europe.

**2. Des talents dispersés, une vision à construire** (0:15 à 0:50)

Les joueurs liés au Maroc évoluent dans de nombreux championnats, et leurs données sont dispersées dans plusieurs fichiers. Notre question : comment en tirer une vision fiable ? Nous voulons identifier ces joueurs, mesurer leur performance et suivre leur valeur.

**3. Des fichiers bruts aux résultats, en six étapes** (0:50 à 1:10)

Nous suivons le trajet de la donnée : les sources, le choix des outils, l’ETL, l’entrepôt, le tableau de bord, puis les résultats.

**4. Six fichiers publics, 2,7 millions de lignes** (1:10 à 1:55)

La source est un jeu de données public issu de Transfermarkt, publié sur Kaggle. Il contient six fichiers CSV. Le plus gros, celui des apparitions, compte 1,9 million de lignes : une ligne par joueur et par match. Les données s’arrêtent en juillet 2026 : ce n’est pas un suivi en direct.

**5. Benchmark : KNIME et Power BI retenus** (1:55 à 2:50)

Nous avons comparé deux outils ETL et deux outils de BI. Pour l’ETL, nous avons retenu KNIME : il est gratuit, ses workflows se lisent facilement et les rejets restent visibles. Pour l’analyse, Power BI gère bien un modèle à plusieurs faits. Cette comparaison est qualitative. Pentaho n’a pas été exécuté, donc nous ne parlons pas de vitesse.

**6. Une chaîne, trois outils, trois rôles** (2:50 à 3:30)

KNIME nettoie et prépare. SQL Server attribue les clés et garantit l’intégrité. Power BI calcule et présente. Python nous a servi au profilage et aux contrôles, et GitHub au travail en équipe.

**7. Sept workflows, du CSV à SQL Server** (3:30 à 4:15)

Le premier workflow lit les fichiers. Le deuxième contrôle la qualité : c’est le plus long, environ cinq minutes. Les trois suivants construisent les tables, le sixième vérifie, et le septième charge SQL Server. Nous l’avons relancé trois fois : aucune ligne en double.

**8. Transformation : de la ligne brute à l’analyse** (4:15 à 5:20)

Prenons une vraie ligne : Achraf Hakimi, le 25 octobre 2025. Au départ, ce ne sont que des codes. La date est convertie et contrôlée. Le code du joueur mène à son profil, donc à son lien avec le Maroc. Le code du club mène au Paris Saint-Germain, en France. Nous appliquons ce traitement à 1,9 million d’apparitions. À la fin, 22 263 concernent nos joueurs en Europe.

**9. Moins de 1 % de rejets, tous expliqués** (5:20 à 6:00)

Sur 2,7 millions de lignes, 26 103 sont rejetées. Leur match, leur club, leur joueur ou leur compétition n’existe pas dans la source. Nous les conservons avec leur motif. Une valeur manquante reste vide : elle ne devient jamais zéro.

**10. Deux faits partagent les dimensions** (6:00 à 6:45)

Jouer un match et recevoir une estimation sont deux événements différents. Une seule table répéterait la valeur à chaque match. Nous avons donc deux tables de faits, qui partagent le joueur et la date. C’est un schéma en constellation.

**11. Un entrepôt vérifié de bout en bout** (6:45 à 7:20)

46 tests contrôlent les volumes, les clés, les totaux et les règles métier. Tous réussissent. La base existante a été migrée après sauvegarde, sans perdre une ligne.

**12. Quinze KPI, une règle : une valeur par joueur** (7:20 à 8:00)

Dix indicateurs portent sur la performance et cinq sur la valeur. Pour la valeur, nous prenons la dernière estimation des douze derniers mois, une seule par joueur. Nous avons comparé Power BI et SQL sur 165 résultats : tous sont identiques.

**13. Quatre pages pour quatre questions** (8:00 à 11:00)

Démonstration en direct : suivre le scénario du script.

**14. Un vivier deux fois plus large, moins de minutes chacun** (11:00 à 11:45)

Passons aux résultats. Le nombre de joueurs actifs passe de 53 à 113. En moyenne, chacun joue moins : 1 165 minutes contre 1 570. Le vivier s’élargit, mais une meilleure couverture récente de la source peut aussi jouer.

**15. Sept joueurs portent un tiers de la valeur** (11:45 à 12:25)

187 joueurs totalisent 918 millions d’euros. Sept d’entre eux en représentent un tiers. La médiane est d’un million : la moyenne seule donnerait une image trompeuse.

**16. Sept jeunes profils à observer** (12:25 à 12:55)

Ces joueurs ont moins de 23 ans, au moins 900 minutes en 2025/26 et une valeur d’au moins 10 millions. C’est une liste d’observation, pas une recommandation de recrutement.

**17. Ce que le projet ne dit pas encore** (12:55 à 13:30)

Le lien avec le Maroc ne prouve pas l’éligibilité FIFA. Les clubs turcs et russes sont comptés en Europe, un choix à confirmer. Pentaho reste à mesurer, et la chaîne à tester sur un deuxième ordinateur.

**18. Des données dispersées à une décision éclairée** (13:30 à 13:50)

Nous livrons une chaîne complète, reproductible et vérifiée. Elle aide à poser de meilleures questions ; la décision reste humaine. Merci. Nous répondons volontiers à vos questions.

## Démonstration (3 min)

Préparer : ouvrir `MTI.pbix`, page Overview, filtres réinitialisés. Dans Power BI Desktop, les boutons demandent `Ctrl` + clic.

| Temps | Action | À dire | Résultat attendu |
|---|---|---|---|
| 0:00 | Montrer les cartes d’Overview | « 278 joueurs sont apparus en club européen. » | 278 ; 22 263 ; 918,4 M€ |
| 0:25 | Cliquer sur la barre Milieu | « Les graphiques se filtrent entre eux. » | 102 joueurs, 900 buts |
| 0:45 | Réinitialiser, puis ouvrir Player Performance | « Le classement par 90 minutes exige 450 minutes de jeu. » | El Kaabi et Igamane, 0,70 |
| 1:15 | Ouvrir Market Intelligence | « Une seule valeur par joueur, jamais la somme de l’historique. » | +20,0 % en 12 mois |
| 1:45 | Clic droit sur Achraf Hakimi, Extraire, Profil du joueur | « On passe du groupe à l’individu. » | 323 apparitions, 80 M€ |
| 2:20 | Ouvrir Player Profile et choisir Abderrazak Hamdallah | « Sans apparition en Europe, un tiret s’affiche, pas un zéro. » | Message et cartes vides |
| 2:45 | Réinitialiser et revenir à Overview | « Chaque chiffre a été comparé à SQL Server. » | Valeurs de départ |

En cas de problème, utiliser les diapositives 19 à 22 ou `bi/screenshots/MTI_rapport.pdf`.

## Chiffres clés

| Sujet | Chiffre |
|---|---|
| Lignes sources | 2 690 619 |
| Rejets | 26 103, soit 0,97 % |
| Population étudiée | 387 joueurs, dont 278 apparus en club européen |
| Faits | 22 263 apparitions, 5 720 estimations |
| Contrôles | 46 sur 46 en SQL, 165 sur 165 pour les KPI |
| Vivier | 53 joueurs actifs en 2012/13, 113 en 2025/26 |
| Valeur au 05/06/2026 | 918,4 M€ pour 187 joueurs ; médiane 1 M€ |

## Questions possibles du jury

**Pourquoi une constellation et pas une étoile ?**
Les deux événements n’ont pas le même grain. Une seule table de faits répéterait la valeur à chaque match et fausserait les totaux.

**Pourquoi une clé composite dans les faits ?**
Elle exprime le grain et bloque les doublons. L’identifiant `appearance_id` reste unique en complément. Limite : un joueur ne peut pas avoir deux matchs le même jour, avec le même club et dans la même compétition. Ce cas n’existe pas dans les données.

**Pourquoi SQL Server attribue-t-il les clés, et non KNIME ?**
Un compteur KNIME changerait à chaque exécution. Les clés de SQL Server restent stables entre deux chargements.

**Comment évitez-vous les doublons au rechargement ?**
Les procédures comparent les clés métier, modifient l’existant et n’ajoutent que les nouveautés. Trois chargements successifs ont ajouté zéro ligne.

**Que se passe-t-il si un chargement échoue ?**
La transaction de l’étape est annulée et l’erreur est inscrite dans `stg.journal_chargement`. Après correction, on relance le workflow.

**Pourquoi ne pas additionner les valeurs marchandes ?**
Une nouvelle estimation remplace la précédente. Les additionner compterait plusieurs fois le même joueur.

**Pourquoi une fenêtre de 12 mois ?**
Elle écarte les estimations périmées, par exemple celles de joueurs retraités. Elle exclut 170 joueurs sur 357. C’est une convention documentée, que l’on peut changer.

**Pourquoi le filtre Saison n’agit-il pas sur la valeur ?**
Une estimation a une date, mais pas de saison ni de club dans notre modèle. La page l’indique à l’utilisateur.

**Ces 387 joueurs sont-ils tous sélectionnables ?**
Non. Le statut repose sur la citoyenneté ou la naissance déclarées. Il ne prouve pas l’éligibilité FIFA.

**Pourquoi 387 joueurs mais 278 joueurs actifs ?**
109 joueurs n’ont pas d’apparition retenue dans un club européen. Ils peuvent toutefois avoir des estimations de valeur.

**La Turquie est-elle en Europe ?**
Ses clubs jouent sous la confédération européenne, d’où notre choix. Une règle géographique stricte, qui exclut aussi la Russie, laisserait 19 796 apparitions au lieu de 22 263.

**KNIME est-il plus rapide que Pentaho ?**
Nous ne le savons pas. Pentaho n’a pas été exécuté. Le choix repose sur d’autres critères.

**Comment savez-vous que Power BI affiche les bons chiffres ?**
Un script interroge le modèle Power BI et SQL Server sur onze cas et quinze KPI. Les 165 résultats concordent.

**Quelle suite donneriez-vous au projet ?**
Une source maintenue, des chargements incrémentaux et des données défensives pour mieux juger les défenseurs et les gardiens.
