"""Synthetic fixtures only: never used as real-data report statistics."""
import sys
import tempfile
import unittest
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "etl/knime"))
from member3_quality import analyze, morocco, normalize, reference_tables, safe_join, sha256, write_excel, run


def fixtures():
    return {
        "players": pd.DataFrame([dict(player_id="1", name="A", country_of_citizenship="France; Morocco", country_of_birth="France"), dict(player_id="2", name="B", country_of_citizenship="Comoros", country_of_birth="Comoros")]),
        "competitions": pd.DataFrame([dict(competition_id="FR1", name="Ligue", country_name="France")]),
        "clubs": pd.DataFrame([dict(club_id="10", name="Historical", domestic_competition_id="FR1"), dict(club_id="20", name="Opponent", domestic_competition_id="FR1")]),
        "games": pd.DataFrame([dict(game_id="100", date="2020-02-28", season="2019", competition_id="FR1", home_club_id="10", away_club_id="20")]),
        "appearances": pd.DataFrame([dict(appearance_id="100_1", player_id="1", game_id="100", player_club_id="10", date="2020-02-28", competition_id="FR1", minutes_played="90", goals="1", assists="0", yellow_cards="0", red_cards="0")]),
        "player_valuations": pd.DataFrame([dict(player_id="1", date="2020-03-01", market_value_in_eur="1000")]),
    }


class QualityTests(unittest.TestCase):
    def evaluate(self, data):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            for name, frame in data.items():
                frame.to_csv(root / f"{name}.csv", index=False)
            before = {p.name: sha256(p) for p in root.glob("*.csv")}
            result = analyze(root)
            self.assertEqual(before, {p.name: sha256(p) for p in root.glob("*.csv")})
            return result

    def test_valid_history_scope_calendar_and_replay(self):
        result = self.evaluate(fixtures())
        refs = reference_tables(result["clean"])
        self.assertEqual(len(refs["FactPerformance"]), 1)
        self.assertEqual(refs["FactPerformance"].iloc[0]["player_club_id"], "10")
        self.assertEqual(len(refs["DimDate"]), 3)  # leap day included
        self.assertEqual(list(refs["FactValorisation"]), ["player_id", "date", "market_value_in_eur"])
        again = reference_tables(self.evaluate(fixtures())["clean"])
        for name in refs:
            pd.testing.assert_frame_equal(refs[name], again[name])

    def test_missing_sources_are_not_passes(self):
        result = self.evaluate({})
        self.assertEqual(result["inventory"]["status"].tolist(), ["MISSING"] * 6)
        self.assertTrue(result["checks"]["status"].eq("NOT_RUN").all())

    def test_missing_sources_end_to_end_report(self):
        from openpyxl import load_workbook
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            run(root / "absent", root)
            report = load_workbook(root / "docs/reports/data_quality_report.xlsx")
            self.assertEqual(report["inventory"].max_row, 7)
            self.assertTrue((root / "docs/reports/data_quality_anomalies.png").is_file())

    def test_partial_schema_and_missing_parent_fail_closed(self):
        data = fixtures()
        data["players"] = data["players"].drop(columns="player_id")
        result = self.evaluate(data)
        reference_tables(result["clean"])
        self.assertEqual(len(result["clean"]["appearances"]), 0)
        data = fixtures()
        del data["competitions"]
        result = self.evaluate(data)
        self.assertEqual(len(result["clean"]["appearances"]), 0)

    def test_exact_duplicate_retains_one_conflict_retains_none(self):
        data = fixtures()
        data["player_valuations"] = pd.concat([data["player_valuations"]] * 2, ignore_index=True)
        result = self.evaluate(data)
        self.assertEqual(len(result["clean"]["player_valuations"]), 1)
        data["player_valuations"].loc[1, "market_value_in_eur"] = "2000"
        result = self.evaluate(data)
        self.assertEqual(len(result["clean"]["player_valuations"]), 0)
        self.assertEqual(len(result["rejects"]["player_valuations"]), 2)

    def test_business_key_conflicts_and_orphans(self):
        data = fixtures()
        copy = data["appearances"].copy()
        copy["appearance_id"] = "other"
        data["appearances"] = pd.concat([data["appearances"], copy], ignore_index=True)
        self.assertEqual(len(self.evaluate(data)["clean"]["appearances"]), 0)
        data = fixtures()
        data["appearances"]["player_id"] = "999"
        self.assertEqual(len(self.evaluate(data)["clean"]["appearances"]), 0)

    def test_inconsistent_game(self):
        for col, value in [("date", "2020-02-27"), ("player_club_id", "30")]:
            data = fixtures()
            data["appearances"][col] = value
            self.assertEqual(len(self.evaluate(data)["clean"]["appearances"]), 0)

    def test_invalid_numeric_date_and_schema(self):
        for col, value in [("market_value_in_eur", "-1"), ("market_value_in_eur", "inf"), ("market_value_in_eur", "oops"), ("date", "2020-02-30")]:
            data = fixtures()
            data["player_valuations"][col] = value
            self.assertEqual(len(self.evaluate(data)["clean"]["player_valuations"]), 0)
        data = fixtures()
        data["appearances"] = data["appearances"].drop(columns="goals")
        self.assertEqual(len(self.evaluate(data)["clean"]["appearances"]), 0)

    def test_country_tokens_identifiers_and_join_guard(self):
        self.assertFalse(morocco("Comoros"))
        self.assertTrue(morocco("France / Maroc"))
        normalized = normalize(pd.DataFrame({"player_id": ["0001.0", "9007199254740993"], "competition_id": ["FR1", "GB1"]}))
        self.assertEqual(normalized["player_id"].tolist(), ["1", "9007199254740993"])
        with self.assertRaises(ValueError):
            safe_join(pd.DataFrame({"id": [1]}), pd.DataFrame({"id": [1, 1]}), "id", "id")

    def test_excel_text_is_not_formula(self):
        from openpyxl import load_workbook
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / "test.xlsx"
            write_excel(path, {"test": pd.DataFrame({"text": ["=1+1"]})})
            self.assertEqual(load_workbook(path)["test"]["A2"].data_type, "s")


if __name__ == "__main__":
    unittest.main()
