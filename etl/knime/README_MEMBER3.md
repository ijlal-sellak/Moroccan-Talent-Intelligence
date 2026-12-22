# Contribution membre 3 — qualité et architecture ETL

Livraison du 16 décembre 2026 sur `feature/member3-data-quality`. Technologies retenues : CSV Transfermarkt → KNIME → SQL Server → Power BI. Les références Python permettent de tester les transformations avant leur reconstruction KNIME.

**État au 22 décembre 2026 : les six CSV sont disponibles localement, les six workflows KNIME sont construits et exécutés, et leurs contrôles passent.** Résultats, mode d'emploi et écarts avec les règles : [`workflows/README.md`](workflows/README.md). Le DDL SQL n'est pas encore disponible : le mapping physique et le chargement SQL Server restent à faire.

**Livrables Python du 16 décembre, non régénérés depuis :** 10 tests synthétiques réussis, notebook 02 exécuté (5 cellules de code), deux classeurs Excel générés et relus. Ils ont été produits avant l'arrivée des CSV ; leurs mentions MISSING et NOT_RUN décrivent cette date, pas l'état actuel. Le rapport ne reprend pas les statistiques du membre 2 comme des mesures actuelles.

## Organisation et fichiers créés


| Fichier | Rôle |
|---|---|
| `notebooks/02_data_quality.ipynb` | Notebook exécuté, résultats et visualisation |
| `etl/knime/member3_quality.py` | Contrôles, normalisation, rejets et références par clés métier |
| `etl/knime/build_member3_artifacts.py` | Génération du mapping et du notebook initial |
| `etl/knime/verify_member3.py` | Tests, exécution notebook et vérification Excel |
| `etl/knime/requirements-member3.txt` | Dépendances Python |
| `etl/knime/config.example.json` | Contrat de paramètres KNIME/SQL, sans secret ; exemple documentaire, non lu par le moteur Python |
| `etl/knime/README_MEMBER3.md` | Ce guide |
| `etl/knime/workflows/*.knwf` | Les six workflows KNIME, exportés sans données |
| `etl/knime/workflows/README.md` | État, exécution, point à trancher, spécification commune |
| `etl/knime/workflows/01_Extraction/README.md` | Extraction, inventaire et schémas |
| `etl/knime/workflows/02_Data_Quality/README.md` | Qualité et séparation des rejets |
| `etl/knime/workflows/03_Dimensions/README.md` | Cinq dimensions |
| `etl/knime/workflows/04_FactPerformance/README.md` | Fait joueur/match, cinq dimensions |
| `etl/knime/workflows/05_FactValorisation/README.md` | Fait joueur/date, deux dimensions seulement |
| `etl/knime/workflows/06_Validation/README.md` | Réconciliation et comparaison Python/KNIME |
| `docs/data_dictionary/data_mapping.xlsx` | Inventaire observé, propositions logiques et gabarit du mapping physique bloqué |
| `docs/data_dictionary/etl_business_rules.md` | Règles, grains, périmètres et limites |
| `docs/architecture/member3_etl.md` | Diagramme Mermaid avec rejets et validation |
| `docs/reports/data_quality_report.xlsx` | Résultat réel de disponibilité des sources, contrôles NOT_RUN |
| `docs/reports/data_quality_anomalies.png` | Visualisation indiquant l'absence de mesures |
| `docs/reports/member3_tests.txt` | Résultat exact des 10 tests |
| `docs/reports/member3_verification.json` | Versions, exécution notebook et structure des classeurs |
| `docs/reports/member3_repository_audit.md` | Audit du dépôt et problèmes rencontrés |
| `tests/test_member3_quality.py` | Jeux synthétiques isolés, aucun faux CSV de production |

Aucun fichier suivi préexistant n'a été modifié. Le dossier imbriqué `Moroccan-Talent-Intelligence/`, déjà non suivi au départ, est préservé et exclu des commandes d'ajout ci-dessous. Les sorties locales sous `data/processed/member3/` sont ignorées par le `.gitignore` existant. En l'absence de sources, seul leur manifeste est produit ; aucune ligne métier n'est inventée.

## Installation et exécution

Depuis la racine du dépôt, PowerShell, Python 3.11 :

```powershell
python -m venv .venv
.venv/Scripts/python.exe -m pip install -r etl/knime/requirements-member3.txt
```

Si `.venv` existe déjà, réutiliser cet environnement et omettre sa création. Versions effectivement testées : Python 3.11.9, pandas 2.3.3, openpyxl 3.1.5, matplotlib 3.11.2, nbformat 5.11.1, nbclient 0.11.0, ipykernel 7.4.0. `pip check` ne signale aucune dépendance cassée.

Placer les sources dans `data/raw/`, ou utiliser un dossier externe :

```powershell
$env:MTI_RAW_DIR = 'D:\chemin\vers\transfermarkt'
.venv/Scripts/python.exe -X utf8 etl/knime/member3_quality.py
.venv/Scripts/python.exe -X utf8 etl/knime/build_member3_artifacts.py
.venv/Scripts/python.exe -X utf8 etl/knime/verify_member3.py
```

Le moteur accepte aussi `--raw-dir 'D:\chemin\vers\transfermarkt'`. Pour le notebook et sa vérification, utiliser la variable `MTI_RAW_DIR`. Sans configuration, le dossier `data/raw` du projet est utilisé. Pour reconstruire volontairement le notebook initial sans ses résultats : `build_member3_artifacts.py --notebook` ; cette option remplace les sorties enregistrées. L'ouvrir ensuite avec le kernel Python de ce venv ou exécuter `verify_member3.py`.

Tests seuls :

```powershell
.venv/Scripts/python.exe -X utf8 -m unittest discover -s tests -p test_member3_quality.py -v
.venv/Scripts/python.exe -m pip check
```

Les données sont chargées entièrement en mémoire. Sur le snapshot volumineux décrit par le membre 2, vérifier la RAM disponible avant lancement. Les rejets détaillés restent en CSV ; Excel reçoit les agrégats.

## Résultats vérifiés et limites

Les tests couvrent : invariance des fichiers sources, granularités, réexécution déterministe, club historique, jour bissextile, faux positif Comoros, identifiants longs sans perte de précision, doublons exacts et conflits, orphelins, incohérences match/apparition, valeurs invalides, sources/schémas absents, rapport sans CSV et texte Excel traité comme texte.

`member3_tests.txt` : **10 tests, OK**, dernière exécution 2,576 secondes. `member3_verification.json` : **5 cellules de code exécutées**, classeurs relus. Le rapport DQ contient **6 fichiers MISSING et 18 contrôles NOT_RUN**, pas 18 anomalies. `validated_mapping` ne contient que ses 12 en-têtes ; les 26 propositions logiques ne sont pas un mapping SQL validé. Aucun test du notebook 01 n'est possible sur cette branche : le fichier suivi est vide. Sa version sur main a été analysée en lecture seule.

Les avertissements Jupyter concernant la boucle d'événements Windows et le transport TCP du kernel n'ont pas empêché l'exécution locale. Les erreurs de graphique sans données et de booléens sur table vide trouvées pendant la vérification ont été corrigées et couvertes par les tests.

## Actions manuelles restantes, dans l'ordre des dépendances

1. Relancer le moteur Python et le notebook sur les six CSV pour remplacer les rapports du 16 décembre ; inspecter inventaire, hashes, types, clés, dates, rejets et références.
2. Trancher le périmètre Turquie/Russie ([détails](workflows/README.md#point-à-trancher--turquie-et-russie)), puis obtenir le DDL du membre 1 et compléter le mapping physique pour **chaque attribut cible** : noms, types, PK/FK, transformations, règles, NULL, erreurs et validation. Décider les autres pays REVIEW, la politique SCD et l'éventuelle ligne inconnue. Les scripts existants du membre 1 doivent rester la référence.
3. Comparer toutes les clés et mesures KNIME aux références Python. Seuls les volumes et un échantillon de KPI ont été comparés à un recalcul pandas.
4. Configurer le connecteur SQL Server avec variables et identifiants d'exécution. Tester en lecture seule ; examiner les clés techniques et contraintes réelles. Finaliser les recherches des cinq FK Performance et deux FK Valorisation.
5. Après autorisation distincte pour le DW partagé : implémenter le staging et le chargement transactionnel rejouable, dimensions avant faits, puis contrôler deux exécutions identiques. Aucun chargement n'a été réalisé ici.

Captures à réaliser : inventaire/hashes réels et synthèse DQ dans le notebook ; diagramme ETL ; six workflows KNIME avec statuts ; règles/rejets de 02 ; cinq recherches de clés dans 04 ; deux recherches dans 05 ; comparaison et réconciliation de 06 ; schéma SQL réel et résultat de connexion sans afficher d'identifiants. Une capture des rapports du 16 décembre doit indiquer clairement « sources absentes à cette date ».

## Enregistrer la contribution avec Git

La contribution, workflows compris, a été fusionnée dans `main` le 22 décembre 2026 ([pull request 4](https://github.com/ijlal-sellak/Moroccan-Talent-Intelligence/pull/4)). Les commandes ci-dessous sont celles du premier commit, le 16 décembre.

```powershell
git branch --show-current
git status --short
git add -- notebooks/02_data_quality.ipynb etl/knime/README_MEMBER3.md etl/knime/member3_quality.py etl/knime/build_member3_artifacts.py etl/knime/verify_member3.py etl/knime/requirements-member3.txt etl/knime/config.example.json etl/knime/workflows
git add -- docs/data_dictionary/data_mapping.xlsx docs/data_dictionary/etl_business_rules.md docs/architecture/member3_etl.md docs/reports/data_quality_report.xlsx docs/reports/data_quality_anomalies.png docs/reports/member3_tests.txt docs/reports/member3_verification.json docs/reports/member3_repository_audit.md tests/test_member3_quality.py
git diff --cached --stat
git diff --cached --check
git commit -m "feat(member3): add data quality reference and KNIME ETL guides"
```

Ne pas ajouter globalement le dossier imbriqué avec `git add .`.
