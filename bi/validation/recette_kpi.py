"""Recette KPI : compare les 15 mesures DAX du rapport ouvert dans Power BI Desktop aux valeurs SQL.

Prérequis : MTI.pbip ouvert et actualisé, base DW_MoroccanTalent accessible, sqlcmd dans le PATH.
Usage     : python bi/validation/recette_kpi.py
Sortie    : bi/validation/recette_kpi.csv et bi/validation/Recette_KPI.md
"""
import csv, datetime, os, subprocess, tempfile
from concurrent.futures import ThreadPoolExecutor

ICI = os.path.dirname(os.path.abspath(__file__))
SQL = open(os.path.join(ICI, "../../sql/reporting/10_Business_KPI_Queries.sql"), encoding="utf-8-sig").read()
KPI = ["Joueurs actifs", "Apparitions", "Minutes jouées", "Minutes par apparition", "Buts", "Passes décisives",
       "Cartons jaunes", "Cartons rouges", "Buts par 90 min", "Passes décisives par 90 min", "Dernière valeur marchande",
       "Valeur marchande moyenne", "Valeur marchande maximale", "Valeur marchande totale à date", "Évolution sur 12 mois"]
# nom du cas -> filtres (joueur, saison, poste source, début, fin)
CAS = [
    ("Sans filtre", {}),
    ("Hakim Ziyech (performance et valeurs)", {"joueur": "Hakim Ziyech"}),
    ("Achraf Hakimi (performance et valeurs)", {"joueur": "Achraf Hakimi"}),
    ("Joueur avec performance seule", {"joueur": "@perf"}),
    ("Joueur avec valorisations seules", {"joueur": "@val"}),
    ("Joueur sans aucun fait", {"joueur": "@rien"}),
    ("Adil Hermach (poste manquant)", {"joueur": "Adil Hermach"}),
    ("Saison 2022/23", {"saison": 2022}),
    ("Poste : attaquants", {"poste": "Attack"}),
    ("Période 01/07/2020 - 30/06/2022", {"debut": "2020-07-01", "fin": "2022-06-30"}),
    ("Milieux, saison 2025/26", {"poste": "Midfield", "saison": 2025}),
]

def sql(texte):
    with tempfile.NamedTemporaryFile("w", suffix=".sql", delete=False, encoding="utf-8-sig") as f:
        f.write(texte)
    r = subprocess.run(["sqlcmd", "-S", "localhost", "-E", "-C", "-b", "-f", "65001", "-I", "-W", "-s", "|", "-d", "DW_MoroccanTalent", "-i", f.name], capture_output=True)
    os.unlink(f.name)
    if r.returncode:
        raise SystemExit(r.stdout.decode("utf-8", "replace"))
    return [l.split("|") for l in r.stdout.decode("utf-8", "replace").splitlines() if "|" in l]

def exemples():
    q = """SET NOCOUNT ON; SELECT 'x|' + k + '|' + nom FROM (
 SELECT CASE WHEN p.n > 0 THEN 'perf' WHEN v.n > 0 THEN 'val' ELSE 'rien' END k, j.nom,
        ROW_NUMBER() OVER (PARTITION BY CASE WHEN p.n > 0 THEN 1 WHEN v.n > 0 THEN 2 ELSE 3 END ORDER BY ISNULL(p.n, 0) DESC, ISNULL(v.n, 0) DESC, j.nom) r
 FROM dbo.dim_joueur j
 LEFT JOIN (SELECT joueur_sk, COUNT(*) n FROM dbo.fact_performance GROUP BY joueur_sk) p ON p.joueur_sk = j.joueur_sk
 LEFT JOIN (SELECT joueur_sk, COUNT(*) n FROM dbo.fact_valorisation GROUP BY joueur_sk) v ON v.joueur_sk = j.joueur_sk
 WHERE j.statut_reperage NOT LIKE N'Non%' AND (p.n IS NULL OR v.n IS NULL)) t WHERE r = 1;"""
    return {l[1]: l[2] for l in sql(q) if l[0] == "x"}

def val_sql(f):
    noms = {"joueur": "@joueur=N'%s'", "saison": "@saison=%s", "poste": "@poste=N'%s'", "debut": "@debut='%s'", "fin": "@fin='%s'"}
    p = "SELECT " + ",".join(noms[k] % str(v).replace("'", "''") for k, v in f.items()) + ";" if f else ""
    return [None if l[2] == "NULL" else float(l[2]) for l in sql(SQL.replace("--PARAMETRES--", p)) if l[0].isdigit()]

def requete_dax(f):
    t = ['dim_joueur[Périmètre] = "Population étudiée"']
    if "joueur" in f: t.append('dim_joueur[Joueur] = "%s"' % f["joueur"])
    if "saison" in f: t.append("dim_saison[saison_annee] = %s" % f["saison"])
    if "poste" in f: t.append('dim_joueur[poste_source] = "%s"' % f["poste"])
    if "debut" in f: t.append("dim_date[Date] >= DATE(%s,%s,%s) && dim_date[Date] <= DATE(%s,%s,%s)" % (*map(int, f["debut"].split("-")), *map(int, f["fin"].split("-"))))
    return "EVALUATE CALCULATETABLE(ROW(" + ",".join('"%d",[%s]' % (i, k) for i, k in enumerate(KPI, 1)) + ")," + ",".join(t) + ")"

def main():
    ex = exemples()
    cas = [(n + (" : " + ex[f["joueur"][1:]] if str(f.get("joueur", "")).startswith("@") else ""),
            {**f, "joueur": ex[f["joueur"][1:]]} if str(f.get("joueur", "")).startswith("@") else f) for n, f in CAS]
    with ThreadPoolExecutor(4) as x:
        S = list(x.map(lambda c: val_sql(c[1]), cas))
    with tempfile.NamedTemporaryFile("w", suffix=".dax", delete=False, encoding="utf-8") as f:
        f.write("\n----\n".join(requete_dax(c[1]) for c in cas))
    r = subprocess.run(["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", os.path.join(ICI, "dax_query.ps1"), "-F", f.name], capture_output=True)
    os.unlink(f.name)
    D = [[None if v == "" else float(v) for v in l.split("|")] for l in r.stdout.decode("utf-8", "replace").splitlines() if l.count("|") == 14 and "[" not in l]
    if len(D) != len(cas):
        raise SystemExit("Réponse DAX incomplète :\n" + r.stdout.decode("utf-8", "replace") + r.stderr.decode("utf-8", "replace"))
    L = []
    for (n, _), s, d in zip(cas, S, D):
        for k, a, b in zip(KPI, s, d):
            ok = a is None and b is None or a is not None and b is not None and abs(a - b) <= 1e-9 * max(1, abs(a))
            # SQL COUNT rend 0 là où DAX rend une cellule vide : même information, signalée
            vide = b is None and a == 0
            L.append([n, k, a, b, "" if a is None or b is None else b - a, "PASS" if ok or vide else "FAIL", "0 en SQL, vide en DAX" if vide else ""])
    with open(os.path.join(ICI, "recette_kpi.csv"), "w", encoding="utf-8-sig", newline="") as f:
        csv.writer(f, delimiter=";").writerows([["Cas", "KPI", "SQL Server", "Power BI", "Écart", "Statut", "Commentaire"]] + L)
    F = lambda v: "vide" if v is None else v if isinstance(v, str) else f"{v:,.4f}".rstrip("0").rstrip(".").replace(",", " ").replace(".", ",") or "0"
    nb = sum(l[5] == "PASS" for l in L)
    with open(os.path.join(ICI, "Recette_KPI.md"), "w", encoding="utf-8", newline="\n") as f:
        f.write(f"# Recette des KPI : SQL Server et Power BI\n\nExécutée le {datetime.date.today():%d/%m/%Y} par [`recette_kpi.py`](recette_kpi.py). Les valeurs Power BI viennent du modèle ouvert dans Power BI Desktop, interrogé en DAX ; les valeurs SQL viennent de [`10_Business_KPI_Queries.sql`](../../sql/reporting/10_Business_KPI_Queries.sql).\n\n**{nb} comparaisons réussies sur {len(L)}** : {len(cas)} cas, 15 KPI. Tolérance relative : 1e-9.\n\n« Vide » signifie valeur absente. Quand aucune ligne n'existe, SQL compte 0 et Power BI affiche une cellule vide : la recette l'accepte et le signale.\n")
        for n, _ in cas:
            f.write(f"\n## {n}\n\n| KPI | SQL Server | Power BI | Écart | Statut |\n|---|---:|---:|---:|---|\n")
            for l in L:
                if l[0] == n: f.write(f"| {l[1]} | {F(l[2])} | {F(l[3])} | {F(l[4]) if l[4] != '' else '–'} | {l[5]}{' (' + l[6] + ')' if l[6] else ''} |\n")
    print(f"{nb} PASS / {len(L)}")
    for l in L:
        if l[5] == "FAIL": print(l)

if __name__ == "__main__":
    main()
