"""Offline quality reference. No database writes; raw CSVs are read-only.

Expected columns below are contracts, never claims about an unavailable snapshot.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import re
from pathlib import Path
from datetime import datetime, timezone

import pandas as pd

ROOT = Path(__file__).resolve().parents[2]
KEYS = {
    "players": ["player_id"], "clubs": ["club_id"],
    "competitions": ["competition_id"], "games": ["game_id"],
    "appearances": ["appearance_id"], "player_valuations": ["player_id", "date"],
}
REQUIRED = {
    "players": ["player_id", "name", "country_of_citizenship", "country_of_birth"],
    "clubs": ["club_id", "name", "domestic_competition_id"],
    "competitions": ["competition_id", "name", "country_name"],
    "games": ["game_id", "date", "season", "competition_id", "home_club_id", "away_club_id"],
    "appearances": ["appearance_id", "player_id", "game_id", "player_club_id", "date", "competition_id", "minutes_played", "goals", "assists", "yellow_cards", "red_cards"],
    "player_valuations": ["player_id", "date", "market_value_in_eur"],
}
RELATIONS = [
    ("appearances", "player_id", "players", "player_id"),
    ("appearances", "game_id", "games", "game_id"),
    ("appearances", "player_club_id", "clubs", "club_id"),
    ("appearances", "competition_id", "competitions", "competition_id"),
    ("players", "current_club_id", "clubs", "club_id"),
    ("clubs", "domestic_competition_id", "competitions", "competition_id"),
    ("games", "competition_id", "competitions", "competition_id"),
    ("games", "home_club_id", "clubs", "club_id"),
    ("games", "away_club_id", "clubs", "club_id"),
    ("player_valuations", "player_id", "players", "player_id"),
    ("player_valuations", "player_club_id", "clubs", "club_id"),
]
NUMERIC = {"minutes_played", "goals", "assists", "yellow_cards", "red_cards", "market_value_in_eur", "highest_market_value_in_eur", "height_in_cm", "home_club_goals", "away_club_goals", "attendance", "season"}
INTEGER = NUMERIC - {"market_value_in_eur", "highest_market_value_in_eur"}
# Geographic project scope, not UEFA membership. Border cases need an explicit decision.
EUROPE = set("albania|andorra|austria|belarus|belgium|bosnia-herzegovina|bosnia and herzegovina|bulgaria|croatia|czech republic|czechia|denmark|england|estonia|faroe islands|finland|france|germany|gibraltar|greece|hungary|iceland|ireland|italy|kosovo|latvia|liechtenstein|lithuania|luxembourg|malta|moldova|monaco|montenegro|netherlands|north macedonia|northern ireland|norway|poland|portugal|romania|san marino|scotland|serbia|slovakia|slovenia|spain|sweden|switzerland|ukraine|united kingdom|wales".split("|"))
REVIEW_COUNTRIES = {"russia", "turkey", "türkiye", "kazakhstan", "georgia", "armenia", "azerbaijan", "cyprus"}


def sha256(path):
    h = hashlib.sha256()
    with Path(path).open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()


def morocco(value):
    if pd.isna(value):
        return False
    return any(x.strip().casefold() in {"morocco", "maroc", "mar", "ma"}
               for x in re.split(r"[,;/|]", str(value)))


def europe(value):
    if pd.isna(value) or not str(value).strip():
        return "UNKNOWN"
    value = str(value).strip().casefold()
    return "EUROPE" if value in EUROPE else "REVIEW" if value in REVIEW_COUNTRIES else "OUTSIDE_OR_UNMAPPED"


def normalize(frame):
    result = frame.copy()
    for col in result:
        s = result[col].astype("string").str.strip().replace("", pd.NA)
        if col.endswith("_id") and "competition" not in col and col != "appearance_id":
            # Never cast through float: large identifiers must remain exact.
            s = s.str.replace(r"^([0-9]+)\.0+$", r"\1", regex=True)
            s = s.str.replace(r"^0+(?=\d)", "", regex=True)
        if col == "date" or col.endswith("_date") or col == "date_of_birth":
            s = pd.to_datetime(s, format="ISO8601", errors="coerce").dt.normalize()
        elif col in NUMERIC:
            s = pd.to_numeric(s, errors="coerce")
        result[col] = s
    return result


def safe_join(left, right, left_on, right_on, **kwargs):
    """A null or ambiguous parent key must never fan out a join."""
    if right[right_on].isna().any() or right[right_on].duplicated().any():
        raise ValueError(f"Ambiguous parent key: {right_on}")
    return left.merge(right, left_on=left_on, right_on=right_on, validate="many_to_one", **kwargs)


def analyze(raw_dir):
    raw_dir = Path(raw_dir)
    tables, clean, checks, inventory, columns, rejects, metrics = {}, {}, [], [], [], {}, []

    def check(table, rule, count=None, status=None):
        checks.append({"table": table, "rule": rule, "affected_rows": count,
                       "status": status or ("FAIL" if count else "PASS")})

    for name, key in KEYS.items():
        path = raw_dir / f"{name}.csv"
        if not path.is_file():
            inventory.append({"table": name, "path": str(path), "status": "MISSING"})
            check(name, "file_available", status="NOT_RUN")
            continue
        try:
            original = pd.read_csv(path, dtype="string", keep_default_na=False, na_values=[""])
        except (pd.errors.ParserError, pd.errors.EmptyDataError, UnicodeError) as exc:
            inventory.append({"table": name, "path": str(path), "status": "READ_ERROR", "error": str(exc)})
            check(name, "read_csv", status="FAIL")
            continue
        inventory.append({"table": name, "path": str(path), "status": "AVAILABLE", "rows": len(original), "columns": len(original.columns), "sha256": sha256(path)})
        frame = normalize(original)
        tables[name] = frame
        reasons = pd.Series("", index=frame.index, dtype="string")

        def reject(mask, reason):
            nonlocal reasons
            reasons.loc[mask.fillna(False)] += reason + ";"

        missing_cols = sorted(set(REQUIRED[name]) - set(frame.columns))
        check(name, "required_columns:" + ",".join(missing_cols), len(missing_cols))
        if missing_cols:
            reject(pd.Series(True, index=frame.index), "SCHEMA_MISSING")
        exact = original.duplicated(keep="first")
        check(name, "exact_duplicate_excess", int(exact.sum()))
        reject(exact, "EXACT_DUPLICATE")
        normalized_dup = frame.duplicated(keep="first")
        check(name, "normalized_duplicate_excess", int(normalized_dup.sum()))
        reject(normalized_dup, "NORMALIZED_DUPLICATE")
        for business_key in [key] + ([["player_id", "game_id"]] if name == "appearances" else []):
            if not set(business_key).issubset(frame):
                check(name, "key:" + ",".join(business_key), status="NOT_RUN")
                continue
            null = frame[business_key].isna().any(axis=1)
            # Conflicting payloads: reject ALL candidates, never arbitrary first/last.
            distinct = frame.drop_duplicates()
            conflict_keys = distinct.loc[distinct.duplicated(business_key, keep=False), business_key].drop_duplicates()
            conflict = pd.MultiIndex.from_frame(frame[business_key]).isin(pd.MultiIndex.from_frame(conflict_keys))
            check(name, "null_key:" + ",".join(business_key), int(null.sum()))
            check(name, "duplicate_key_rows:" + ",".join(business_key), int(frame.duplicated(business_key, keep=False).sum()))
            check(name, "conflicting_key_rows:" + ",".join(business_key), int(conflict.sum()))
            reject(null, "NULL_KEY")
            reject(pd.Series(conflict, index=frame.index), "KEY_CONFLICT")
        for col in frame:
            s, raw = frame[col], original[col].str.strip().replace("", pd.NA)
            columns.append({"table": name, "column": col, "read_type": "string", "normalized_type": str(s.dtype), "missing": int(raw.isna().sum()), "missing_pct": float(raw.isna().mean() * 100) if len(raw) else None})
            invalid = raw.notna() & s.isna()
            if col in NUMERIC:
                invalid |= s.notna() & ((s < 0) | s.isin([float("inf"), float("-inf")]))
                if col in INTEGER:
                    invalid |= s.notna() & (s % 1 != 0)
                if col == "season":
                    invalid |= s.notna() & ~s.between(1800, 2200)
                if name in {"appearances", "player_valuations"}:
                    invalid |= s.isna()
            if col.endswith("_id") and "competition" not in col and col != "appearance_id":
                invalid |= s.notna() & ~s.astype("string").str.fullmatch(r"[1-9]\d*", na=False)
            if col in NUMERIC or pd.api.types.is_datetime64_any_dtype(s) or col.endswith("_id"):
                check(name, "invalid:" + col, int(invalid.sum()))
                reject(invalid, "INVALID_" + col)
            if pd.api.types.is_datetime64_any_dtype(s):
                metrics.append({"table": name, "metric": col + "_min", "value": str(s.min())})
                metrics.append({"table": name, "metric": col + "_max", "value": str(s.max())})
        for col in REQUIRED[name]:
            if col in frame and (col.endswith("_id") or col in {"date", "season"}):
                reject(frame[col].isna(), "MISSING_" + col)
        rejects[name] = original.loc[reasons.ne("")].assign(source_row=lambda x: x.index + 2, rejection_reason=reasons[reasons.ne("")])
        clean[name] = frame.loc[reasons.eq("")].copy()

    # Audit relationships on all normalized data, including unresolved parents.
    for child, fk, parent, pk in RELATIONS:
        rule = f"fk:{child}.{fk}->{parent}.{pk}"
        if child not in tables or parent not in tables or fk not in tables[child] or pk not in tables[parent]:
            check(child, rule, status="NOT_RUN")
            continue
        values = tables[child][fk]
        check(child, rule, int((values.notna() & ~values.isin(tables[parent][pk].dropna())).sum()))

    def quarantine(name, mask, reason):
        frame = clean[name]
        mask = mask.fillna(False)
        rejected = frame.loc[mask].assign(source_row=lambda x: x.index + 2, rejection_reason=reason)
        if not rejected.empty:
            rejects[name] = rejected.reset_index(drop=True) if rejects[name].empty else pd.concat([rejects[name].astype("object"), rejected.astype("object")], ignore_index=True)
        clean[name] = frame.loc[~mask].copy()

    # Dependency order: competition -> club -> games -> appearances / valuations.
    # Current club and opponent club absence are audit issues, not reasons to lose history.
    blocking = [r for r in RELATIONS if r[0] != "players" and not (r[0] == "games" and r[1] in {"home_club_id", "away_club_id"}) and not (r[0] == "player_valuations" and r[1] == "player_club_id")]
    priority = {"clubs": 0, "games": 1, "appearances": 2, "player_valuations": 3}
    for child, fk, parent, pk in sorted(blocking, key=lambda r: priority[r[0]]):
        if child not in clean or fk not in clean[child]:
            continue
        if parent not in clean or pk not in clean[parent]:
            quarantine(child, pd.Series(True, index=clean[child].index), "PARENT_UNAVAILABLE:" + parent)
        else:
            quarantine(child, ~clean[child][fk].isin(clean[parent][pk]), "UNRESOLVED_FK:" + fk)

    if all(t in clean for t in ["appearances", "games"]) and set(REQUIRED["games"]).issubset(clean["games"]) and set(REQUIRED["appearances"]).issubset(clean["appearances"]):
        a = clean["appearances"]
        joined = safe_join(a.reset_index(names="source_index"), clean["games"][REQUIRED["games"]], "game_id", "game_id", how="left", suffixes=("", "_game"))
        mismatch = joined["date"].ne(joined["date_game"]) | joined["competition_id"].ne(joined["competition_id_game"]) | ~(joined["player_club_id"].eq(joined["home_club_id"]) | joined["player_club_id"].eq(joined["away_club_id"]))
        check("appearances", "game_date_competition_historical_club_consistency", int(mismatch.sum()))
        bad = joined.loc[mismatch, "source_index"]
        quarantine("appearances", pd.Series(a.index.isin(bad), index=a.index), "GAME_INCONSISTENCY")
    else:
        check("appearances", "game_date_competition_historical_club_consistency", status="NOT_RUN")

    if "players" in clean:
        p = clean["players"]
        p["morocco_citizenship"] = p.get("country_of_citizenship", pd.Series(index=p.index, dtype="string")).map(morocco).astype(bool)
        p["morocco_birth"] = p.get("country_of_birth", pd.Series(index=p.index, dtype="string")).map(morocco).astype(bool)
        p["morocco_link"] = p["morocco_citizenship"] | p["morocco_birth"]
        metrics.append({"table": "players", "metric": "morocco_link_clean", "value": int(p["morocco_link"].sum())})
    if "competitions" in clean and "country_name" in clean["competitions"]:
        clean["competitions"]["europe_scope"] = clean["competitions"]["country_name"].map(europe)
    if "player_valuations" in clean and "market_value_in_eur" in clean["player_valuations"]:
        for stat, value in clean["player_valuations"]["market_value_in_eur"].describe().items():
            metrics.append({"table": "player_valuations", "metric": stat, "value": value})
    for name in clean:
        check(name, "row_reconciliation", len(tables[name]) - len(clean[name]) - len(rejects[name]))
        metrics.extend([{"table": name, "metric": "accepted", "value": len(clean[name])}, {"table": name, "metric": "rejected", "value": len(rejects[name])}])
    return {"inventory": pd.DataFrame(inventory), "columns": pd.DataFrame(columns), "checks": pd.DataFrame(checks), "metrics": pd.DataFrame(metrics), "clean": clean, "rejects": rejects}


def reference_tables(clean):
    """Business-key reference tables. Never fabricate SQL surrogate keys or DDL."""
    out = {}
    for src, target in [("players", "DimJoueur"), ("clubs", "DimClub"), ("competitions", "DimCompetition")]:
        if src in clean:
            out[target] = clean[src].copy()
    dates = [d["date"].dropna() for n, d in clean.items() if n in {"games", "player_valuations"} and "date" in d]
    if dates and not pd.concat(dates).empty:
        all_dates = pd.concat(dates)
        calendar = pd.Series(pd.date_range(all_dates.min(), all_dates.max()), name="date")
        out["DimDate"] = pd.DataFrame({"date": calendar, "date_key_reference": calendar.dt.strftime("%Y%m%d"), "year": calendar.dt.year, "month": calendar.dt.month, "day": calendar.dt.day})
    if "games" in clean and "season" in clean["games"]:
        out["DimSaison"] = clean["games"][["season"]].dropna().drop_duplicates().sort_values("season")
    if all(n in clean for n in ["appearances", "games", "players", "clubs", "competitions"]) and all(set(REQUIRED[n]).issubset(clean[n]) for n in ["appearances", "games", "players", "clubs", "competitions"]):
        perf = safe_join(clean["appearances"], clean["games"][["game_id", "season"]], "game_id", "game_id", how="left")
        perf = safe_join(perf, clean["players"][["player_id", "morocco_link"]], "player_id", "player_id", how="left")
        clubs = safe_join(clean["clubs"][["club_id", "domestic_competition_id"]], clean["competitions"][["competition_id", "europe_scope"]], "domestic_competition_id", "competition_id", how="left")
        perf = safe_join(perf, clubs[["club_id", "europe_scope"]], "player_club_id", "club_id", how="left")
        out["FactPerformance_all_valid"] = perf
        out["FactPerformance"] = perf.loc[perf["morocco_link"].eq(True) & perf["europe_scope"].eq("EUROPE")].copy()
    if "player_valuations" in clean and "players" in clean and "player_id" in clean["players"] and {"player_id", "date", "market_value_in_eur"}.issubset(clean["player_valuations"]):
        vals = safe_join(clean["player_valuations"][["player_id", "date", "market_value_in_eur"]], clean["players"][["player_id", "morocco_link"]], "player_id", "player_id", how="left")
        # Valuation scope: Moroccan-linked cohort, all dates; no guessed historical club.
        out["FactValorisation"] = vals.loc[vals["morocco_link"].eq(True), ["player_id", "date", "market_value_in_eur"]]
    return out


def write_excel(path, sheets):
    path.parent.mkdir(parents=True, exist_ok=True)
    with pd.ExcelWriter(path, engine="openpyxl") as writer:
        for name, frame in sheets.items():
            frame.to_excel(writer, sheet_name=name[:31], index=False)
            ws = writer.sheets[name[:31]]
            ws.freeze_panes = "A2"
            ws.auto_filter.ref = ws.dimensions
            for row in ws:
                for cell in row:
                    if isinstance(cell.value, str):
                        cell.data_type = "s"  # Treat source text as text, never Excel formulas.
            for col in ws.columns:
                ws.column_dimensions[col[0].column_letter].width = min(70, max(16, max(len(str(c.value or "")) for c in col[:100]) + 2))


def run(raw_dir=None, root=ROOT):
    root = Path(root)
    raw = Path(raw_dir or os.environ.get("MTI_RAW_DIR", root / "data/raw"))
    result = analyze(raw)
    output = root / "data/processed/member3"
    output.mkdir(parents=True, exist_ok=True)
    refs = reference_tables(result["clean"])
    manifest = {"run_utc": datetime.now(timezone.utc).isoformat(), "raw_dir": str(raw.resolve()), "sql_status": "NOT_VALIDATED_NO_DDL_MAPPING", "reference_outputs": []}
    for group in ["clean", "rejects"]:
        for name, frame in result[group].items():
            frame.to_csv(output / f"{group}_{name}.csv", index=False, date_format="%Y-%m-%d")
    for name, frame in refs.items():
        filename = f"reference_{name}.csv"
        frame.to_csv(output / filename, index=False, date_format="%Y-%m-%d")
        manifest["reference_outputs"].append(filename)
    (output / "manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    report = root / "docs/reports/data_quality_report.xlsx"
    sheets = {k: result[k] for k in ["inventory", "columns", "checks", "metrics"]}
    sheets["execution"] = pd.DataFrame([{"run_utc": manifest["run_utc"], "raw_dir": manifest["raw_dir"], "status": "COMPLETE" if result["inventory"]["status"].eq("AVAILABLE").all() else "PARTIAL_OR_NO_DATA", "sql_validated": False}])
    write_excel(report, sheets)
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    counts = result["checks"].dropna(subset=["affected_rows"]).copy()
    counts["affected_rows"] = pd.to_numeric(counts["affected_rows"])
    fig, ax = plt.subplots(figsize=(12, 6))
    counts = counts[counts["affected_rows"] > 0].nlargest(15, "affected_rows")
    if counts.empty:
        ax.text(.5, .5, "Aucune mesure d'anomalie positive disponible.\nConsulter inventory et les statuts NOT_RUN.", ha="center", va="center")
        ax.set_axis_off()
    else:
        ax.barh(counts["table"] + ":" + counts["rule"], counts["affected_rows"])
        ax.set_xlabel("Lignes affectées (contrôles non additifs)")
    fig.tight_layout()
    fig.savefig(root / "docs/reports/data_quality_anomalies.png", dpi=140)
    plt.close(fig)
    return result


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--raw-dir", type=Path)
    args = parser.parse_args()
    result = run(args.raw_dir)
    print(result["inventory"].to_string(index=False))
    print(result["checks"].to_string(index=False))
