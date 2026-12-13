suppressPackageStartupMessages(library(ggplot2))

df <- utils::read.csv("results/sql_joined_omics.csv", stringsAsFactors = FALSE)
has_se <- requireNamespace("SummarizedExperiment", quietly = TRUE)

df$composite_biomarker <- round(0.5 * df$expr_score_1 - 0.25 * df$expr_score_2 + 0.45 * df$prot_score_1, 4)
df$is_responder <- as.integer(df$cohort_arm == "Responder")

if (has_se) {
  assay_m <- t(as.matrix(df[, c("expr_score_1", "expr_score_2", "prot_score_1")]))
  colnames(assay_m) <- df$sample_id
  se_obj <- SummarizedExperiment::SummarizedExperiment(
    assays = list(features = assay_m),
    colData = S4Vectors::DataFrame(sample_id = df$sample_id, cohort_arm = df$cohort_arm)
  )
  saveRDS(se_obj, "results/polyglot_omics_se.rds")
}

# Leave-one-out out-of-fold threshold prediction at 0.5
loo_preds <- vapply(seq_len(nrow(df)), function(i) {
  tr <- df[-i, , drop = FALSE]
  te <- df[i, , drop = FALSE]
  fit <- stats::glm(is_responder ~ expr_score_1 + prot_score_1, data = tr, family = stats::binomial())
  as.numeric(stats::predict(fit, newdata = te, type = "response"))
}, numeric(1))

df$loo_pred_prob <- round(loo_preds, 4)
df$loo_correct <- as.integer((df$loo_pred_prob >= 0.5) == df$is_responder)

utils::write.csv(df, "results/polyglot_omics_scored.csv", row.names = FALSE)

summary_df <- data.frame(
  n_samples = nrow(df),
  bioconductor_se_used = has_se,
  loo_accuracy = round(mean(df$loo_correct), 4),
  stringsAsFactors = FALSE
)
utils::write.csv(summary_df, "results/polyglot_omics_summary.csv", row.names = FALSE)

p <- ggplot(df, aes(x = reorder(sample_id, loo_pred_prob), y = loo_pred_prob, color = cohort_arm)) +
  geom_point(size = 2.5) +
  geom_hline(yintercept = 0.5, linetype = "dashed", color = "grey50") +
  labs(
    title = "Polyglot SQL -> Bioconductor/R LOO Biomarker Predictions",
    x = "Samples (ordered by predicted probability)",
    y = "LOO Predicted Responder Probability",
    color = "Cohort Arm"
  ) +
  theme_minimal(base_size = 11) +
  theme(axis.text.x = element_blank(), axis.ticks.x = element_blank())

ggsave("results/polyglot_omics_loo_plot.png", plot = p, width = 8.0, height = 4.6, dpi = 300)
