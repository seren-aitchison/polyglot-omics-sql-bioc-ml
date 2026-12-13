test_that("Bioconductor stage ran and the summary matches scored samples", {
  s <- read_result("polyglot_omics_summary.csv")
  sc <- read_result("polyglot_omics_scored.csv")
  expect_true(isTRUE(s$bioconductor_se_used))
  expect_true(file.exists(file.path(results_dir, "polyglot_omics_se.rds")))
  expect_equal(nrow(sc), s$n_samples)
  expect_equal(mean(sc$loo_correct), s$loo_accuracy, tolerance = 1e-3)
})

test_that("the task is learnable but not trivially separable", {
  n <- read_result("polyglot_omics_permutation_null.csv")
  expect_gt(n$observed_loo_accuracy, n$null_mean_accuracy)
  expect_lt(n$permutation_p_value, 0.05)
  # Regression test: the earlier toy data was perfectly separable (accuracy 1.0).
  expect_lt(n$observed_loo_accuracy, 0.95)
})

test_that("SQL join yields unique, complete samples", {
  j <- read_result("sql_joined_omics.csv")
  expect_equal(anyDuplicated(j$sample_id), 0L)
  expect_false(anyNA(j))
})
