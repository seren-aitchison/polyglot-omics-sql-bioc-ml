# Polyglot Omics Pipeline: SQL + Bioconductor + R

[![Reproduce pipeline](https://github.com/seren-aitchison/polyglot-omics-sql-bioc-ml/actions/workflows/reproduce.yml/badge.svg)](https://github.com/seren-aitchison/polyglot-omics-sql-bioc-ml/actions/workflows/reproduce.yml)

End-to-end polyglot workflow combining **SQL** cohort/assay joins, **Bioconductor (`SummarizedExperiment`)** biological container checks, and **R** leave-one-out biomarker modeling.

```bash
python3 scripts/run_all.py

```


## Data & caveats

* Simulated paired RNA/protein panel: 120 samples, random responder labels, Gaussian noise (seed 42), with deliberate class overlap so the leave-one-out and permutation-null results are informative.
* `bioconductor_se_used` in `results/polyglot_omics_summary.csv` records whether the `SummarizedExperiment` container was built on the run.
