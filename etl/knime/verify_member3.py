"""Execute the notebook, validate Excel files, and save verification evidence."""
import json
import platform
import subprocess
import sys
from datetime import datetime, timezone
from importlib.metadata import version

import nbformat
from nbclient import NotebookClient
from openpyxl import load_workbook
from member3_quality import ROOT


def main():
    test = subprocess.run([sys.executable, "-X", "utf8", "-m", "unittest", "discover", "-s", "tests", "-p", "test_member3_quality.py", "-v"], cwd=ROOT, capture_output=True, text=True, encoding="utf-8")
    report = ROOT / "docs/reports"
    report.mkdir(parents=True, exist_ok=True)
    (report / "member3_tests.txt").write_text(test.stdout + test.stderr, encoding="utf-8")
    if test.returncode:
        raise RuntimeError("Tests failed; see member3_tests.txt")
    path = ROOT / "notebooks/02_data_quality.ipynb"
    notebook = nbformat.read(path, as_version=4)
    nbformat.validate(notebook)
    client = NotebookClient(notebook, timeout=600, kernel_name="python3", resources={"metadata": {"path": str(ROOT)}})
    client.execute()
    nbformat.validate(notebook)
    nbformat.write(notebook, path)
    books = {}
    for file in [report / "data_quality_report.xlsx", ROOT / "docs/data_dictionary/data_mapping.xlsx"]:
        book = load_workbook(file, read_only=True, data_only=False)
        books[str(file.relative_to(ROOT))] = {sheet.title: {"rows_including_header": sheet.max_row, "columns": sheet.max_column} for sheet in book}
        book.close()
    result = {"utc": datetime.now(timezone.utc).isoformat(), "python": platform.python_version(), "packages": {p: version(p) for p in ["pandas", "openpyxl", "matplotlib", "nbformat", "nbclient", "ipykernel"]}, "tests_exit_code": test.returncode, "notebook_code_cells_executed": sum(c.cell_type == "code" and c.execution_count is not None for c in notebook.cells), "workbooks": books, "real_csv_validation": "UNAVAILABLE_IF_INVENTORY_MISSING", "sql_validation": "NOT_RUN_NO_DDL", "knime_execution": "NOT_RUN_NO_EXECUTABLE"}
    (report / "member3_verification.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
