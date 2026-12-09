import csv
import sqlite3
from pathlib import Path

sql_q = Path("sql/01_select_complete_samples.sql").read_text(encoding="utf-8")
conn = sqlite3.connect(":memory:")
cur = conn.cursor()
cur.execute("CREATE TABLE sample_meta (sample_id TEXT, cohort_arm TEXT)")
cur.execute("CREATE TABLE rna_panel (sample_id TEXT, expr_score_1 REAL, expr_score_2 REAL)")
cur.execute("CREATE TABLE prot_panel (sample_id TEXT, prot_score_1 REAL)")

meta_rows, rna_rows, prot_rows = [], [], []
for i in range(1, 31):
    is_resp = (i % 2 == 0)
    arm = "Responder" if is_resp else "NonResponder"
    shift = 1.4 if is_resp else -1.1
    meta_rows.append((f"S{i:02d}", arm))
    rna_rows.append((f"S{i:02d}", round(shift + 0.25 * ((i % 5) - 2), 3), round(-0.3 * shift + 0.15 * ((i % 4) - 1.5), 3)))
    prot_rows.append((f"S{i:02d}", round(0.85 * shift + 0.2 * ((i % 3) - 1), 3)))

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
