"""Generate the notebook and an explicitly provisional mapping workbook."""
from pathlib import Path
import argparse
import json
import os

import nbformat
import pandas as pd
from member3_quality import ROOT, REQUIRED, KEYS, RELATIONS, write_excel


def mapping(root=ROOT, raw_dir=None):
    root = Path(root)
    raw = Path(raw_dir or os.environ.get("MTI_RAW_DIR", root / "data/raw"))
    observed = []
    for table in REQUIRED:
        file = raw / f"{table}.csv"
        if file.exists():
            for col in pd.read_csv(file, nrows=0).columns:
                observed.append({"source_table": table, "source_column": col, "source_type": "CSV text; profile normalized type in quality report"})
    ddl = [{"file": str(p.relative_to(root)), "bytes": p.stat().st_size} for p in (root / "sql").rglob("*.sql")]
    fields = ["source_table", "source_column", "target_table", "target_column", "source_type", "target_sql_type", "pk_fk", "transformation", "business_rule", "missing_handling", "error_handling", "validation_status"]
    targets = {
        "DimJoueur": ("players", "player_id,name,country_of_citizenship,country_of_birth", "one player; surrogate key from SQL; Morocco flag is scouting only"),
        "DimClub": ("clubs", "club_id,name,domestic_competition_id", "one club; Europe via domestic competition country"),
        "DimCompetition": ("competitions", "competition_id,name,country_name", "one competition; country scope is explicit"),
        "DimDate": ("games + player_valuations", "date", "one calendar day; continuous min/max range"),
        "DimSaison": ("games", "season", "one source season; do not infer July boundaries"),
        "FactPerformance": ("appearances + games", "player_id,game_id,player_club_id,competition_id,date,season,minutes_played,goals,assists,yellow_cards,red_cards", "one player/game; five dimension FKs; historical club from appearances"),
        "FactValorisation": ("player_valuations", "player_id,date,market_value_in_eur", "one player/date; only DimJoueur and DimDate FKs"),
    }
    proposal = []
    for target, (source, cols, rule) in targets.items():
        for col in cols.split(","):
            proposal.append({"source_contract_not_observed": source, "source_column_proposed": col, "logical_target": target, "physical_target_column": "UNAVAILABLE_DDL_REQUIRED", "rule": rule, "status": "PROPOSAL_NOT_VALIDATED"})
    status = pd.DataFrame([{"item": "CSV columns observed", "value": len(observed)}, {"item": "SQL files available", "value": len(ddl)}, {"item": "mapping status", "value": "BLOCKED: physical target columns, types, constraints require member 1 DDL; no invented attributes"}])
    relation = pd.DataFrame(RELATIONS, columns=["source_table", "source_fk", "parent_table", "parent_pk"])
    relation["status"] = "EXPECTED_CONTRACT_VERIFY_AGAINST_CSV"
    write_excel(root / "docs/data_dictionary/data_mapping.xlsx", {"status": status, "validated_mapping": pd.DataFrame(columns=fields), "source_columns_observed": pd.DataFrame(observed, columns=["source_table", "source_column", "source_type"]), "logical_proposal": pd.DataFrame(proposal), "expected_relationships": relation, "SQL_inventory": pd.DataFrame(ddl, columns=["file", "bytes"]), "expected_grains": pd.DataFrame([{"table": t, "business_key": ",".join(k), "status": "TO_VERIFY"} for t, k in KEYS.items()])})


def notebook(root=ROOT):
    root = Path(root)
    n = nbformat.v4.new_notebook()
    n.metadata.kernelspec = {"display_name": "Python 3", "language": "python", "name": "python3"}
    md = nbformat.v4.new_markdown_cell
    code = nbformat.v4.new_code_cell
    n.cells = [
        md("# Qualité des données — contribution membre 3\n\nSources originales en lecture seule. Les absences produisent `NOT_RUN`, jamais des zéros supposés. Les résultats du notebook 01 ne sont pas assimilés aux mesures de cette exécution.\n\nDéfinir `MTI_RAW_DIR` avant le lancement pour utiliser un dossier externe. Le chargement complet exige une mémoire adaptée aux CSV."),
        code("from pathlib import Path\nimport sys, os\nROOT = next(p for p in [Path.cwd(), *Path.cwd().parents] if (p / 'etl/knime/member3_quality.py').exists())\nsys.path.insert(0, str(ROOT / 'etl/knime'))\nfrom member3_quality import run\nRAW = Path(os.environ.get('MTI_RAW_DIR', ROOT / 'data/raw'))\nresult = run(RAW, ROOT)\ndisplay(result['inventory'])"),
        md("## Colonnes réelles, types et valeurs manquantes\nLa lecture préserve les identifiants sous forme de chaînes. Les types normalisés sont inférés par les règles explicites du moteur."),
        code("display(result['columns'])"),
        md("## Doublons, clés, dates, numériques et relations\nLes conflits de clé sont tous mis en quarantaine. Les jointures utilisent une cardinalité plusieurs-vers-un vérifiée. Le club au match provient de `appearances.player_club_id`. Les valeurs absentes ne deviennent pas automatiquement zéro."),
        code("display(result['checks'])"),
        md("## Maroc, Europe, temporalité et valorisations\nLien au Maroc par jetons exacts de citoyenneté ou pays de naissance. Aucune conclusion sur l'éligibilité officielle. L'Europe repose sur le championnat du club historique; les cas transcontinentaux restent à examiner. Les valorisations des profils liés au Maroc sont conservées à toutes dates sans leur attribuer un club supposé."),
        code("display(result['metrics'])\nfor table in ('players', 'competitions'):\n    if table in result['clean']:\n        display(result['clean'][table].head(10))"),
        md("## Visualisation et export\nLes contrôles se recouvrent : ne pas additionner leurs volumes. Les rejets détaillés et références par clé métier sont dans `data/processed/member3/`; leur manifeste distingue les sorties de cette exécution. Le mapping physique SQL reste bloqué en l'absence de DDL."),
        code("from IPython.display import Image, display\ndisplay(Image(filename=str(ROOT / 'docs/reports/data_quality_anomalies.png')))\nprint(ROOT / 'docs/reports/data_quality_report.xlsx')\nassert (ROOT / 'docs/reports/data_quality_report.xlsx').exists()"),
    ]
    nbformat.write(n, root / "notebooks/02_data_quality.ipynb")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--raw-dir", type=Path)
    p.add_argument("--notebook", action="store_true", help="Regenerate unexecuted notebook; overwrites its outputs")
    args = p.parse_args()
    mapping(raw_dir=args.raw_dir)
    if args.notebook:
        notebook()
