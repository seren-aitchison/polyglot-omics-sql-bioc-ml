import csv
import sqlite3
from pathlib import Path

sql_q = Path("sql/01_select_complete_samples.sql").read_text(encoding="utf-8")
conn = sqlite3.connect(":memory:")
cur = conn.cursor()
cur.execute("CREATE TABLE sample_meta (sample_id TEXT, cohort_arm TEXT)")
cur.execute("CREATE TABLE rna_panel (sample_id TEXT, expr_score_1 REAL, expr_score_2 REAL)")
cur.execute("CREATE TABLE prot_panel (sample_id TEXT, prot_score_1 REAL)")

meta_rows = [(f"S{i:02d}", "Responder" if i % 2 == 0 else "NonResponder") for i in range(1, 25)]
rna_rows = [(f"S{i:02d}", 1.4 + 0.3 * (i % 5), -0.6 + 0.2 * (i % 4)) for i in range(1, 25)]
prot_rows = [(f"S{i:02d}", 0.9 + 0.25 * (i % 5)) for i in range(1, 25)]

cur.executemany("INSERT INTO sample_meta VALUES (?, ?)", meta_rows)
cur.executemany("INSERT INTO rna_panel VALUES (?, ?, ?)", rna_rows)
cur.executemany("INSERT INTO prot_panel VALUES (?, ?)", prot_rows)

res = cur.execute(sql_q)
cols = [d[0] for d in res.description]
rows = res.fetchall()

out_csv = Path("results/sql_joined_omics.csv")
with out_csv.open("w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(cols)
    w.writerows(rows)
print(f"SQL stage wrote {len(rows)} rows to {out_csv}")
