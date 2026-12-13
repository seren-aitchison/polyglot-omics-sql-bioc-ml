# Polyglot Omics Pipeline: SQL + Bioconductor + R

[![Reproduce pipeline](https://github.com/seren-aitchison/polyglot-omics-sql-bioc-ml/actions/workflows/reproduce.yml/badge.svg)](https://github.com/seren-aitchison/polyglot-omics-sql-bioc-ml/actions/workflows/reproduce.yml)

End-to-end polyglot workflow combining **SQL** cohort/assay joins, **Bioconductor (`SummarizedExperiment`)** biological container checks, and **R** leave-one-out biomarker modeling.

```bash
python3 scripts/run_all.py

```


## Data & caveats

* Simulated paired RNA/protein panel: 120 samples, random responder labels, Gaussian noise (seed 42), with deliberate class overlap so the leave-one-out and permutation-null results are informative.
* `bioconductor_se_used` in `results/polyglot_omics_summary.csv` records whether the `SummarizedExperiment` container was built on the run.

## Tests

`tests/testthat/` checks the claims in this README against the regenerated `results/`: models beat their baselines, error-rate and uncertainty summaries are valid, and summary tables agree with the detailed tables they come from. CI runs these tests after every full pipeline run.

    Rscript tests/run_tests.R

## Licence

Code is released under the [MIT Licence](LICENSE). To cite this repository, use [`CITATION.cff`](CITATION.cff).

Third-party datasets used or bundled by this project (for example R package datasets such as survival::lung or ISLR2::NCI60) remain under their original licences and are not covered by this licence.
