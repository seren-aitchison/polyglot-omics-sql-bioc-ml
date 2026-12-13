import csv
import random
import sqlite3
from pathlib import Path

# Simulated paired RNA/protein panel with realistic class overlap.
# Fixed seed for reproducibility; labels are random, not tied to sample index.
SEED = 42
N_SAMPLES = 120
rng = random.Random(SEED)

sql_q = Path("sql/01_select_complete_samples.sql").read_text(encoding="utf-8")
conn = sqlite3.connect(":memory:")
cur = conn.cursor()
cur.execute("CREATE TABLE sample_meta (sample_id TEXT, cohort_arm TEXT)")
cur.execute("CREATE TABLE rna_panel (sample_id TEXT, expr_score_1 REAL, expr_score_2 REAL)")
cur.execute("CREATE TABLE prot_panel (sample_id TEXT, prot_score_1 REAL)")

meta_rows, rna_rows, prot_rows = [], [], []
for i in range(1, N_SAMPLES + 1):
    sid = f"S{i:03d}"
    is_resp = rng.random() < 0.5
    arm = "Responder" if is_resp else "NonResponder"
    shift = 0.5 if is_resp else -0.5
    meta_rows.append((sid, arm))
    rna_rows.append((sid, round(shift + rng.gauss(0, 1.0), 3), round(-0.3 * shift + rng.gauss(0, 1.0), 3)))
    prot_rows.append((sid, round(0.8 * shift + rng.gauss(0, 1.0), 3)))

cur.executemany("INSERT INTO sample_meta VALUES (?, ?)", meta_rows)
cur.executemany("INSERT INTO rna_panel VALUES (?, ?, ?)", rna_rows)
cur.executemany("INSERT INTO prot_panel VALUES (?, ?)", prot_rows)

res = cur.execute(sql_q)
cols = [d[0] for d in res.description]
rows = res.fetchall()

out_csv = Path("results/sql_joined_omics.csv")
out_csv.parent.mkdir(exist_ok=True)
with out_csv.open("w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(cols)
    w.writerows(rows)
print(f"SQL stage wrote {len(rows)} rows to {out_csv}")
