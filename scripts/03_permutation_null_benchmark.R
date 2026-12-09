suppressPackageStartupMessages(library(ggplot2))

df <- utils::read.csv("results/sql_joined_omics.csv", stringsAsFactors = FALSE)
y_obs <- as.integer(df$cohort_arm == "Responder")

loo_acc <- function(y_vec) {
  preds <- vapply(seq_len(nrow(df)), function(i) {
    tr_df <- df[-i, , drop = FALSE]
    tr_df$y_tmp <- y_vec[-i]
    te_df <- df[i, , drop = FALSE]
    fit <- stats::glm(y_tmp ~ expr_score_1 + prot_score_1, data = tr_df, family = stats::binomial())
    as.numeric(stats::predict(fit, newdata = te_df, type = "response"))
  }, numeric(1))
  mean((preds >= 0.5) == y_vec)
}

set.seed(42)
obs_acc <- loo_acc(y_obs)
n_perm <- 100L
null_accs <- replicate(n_perm, loo_acc(sample(y_obs)))
emp_p <- (sum(null_accs >= obs_acc) + 1) / (n_perm + 1)

summary_null <- data.frame(
  n_samples = nrow(df),
  observed_loo_accuracy = round(obs_acc, 4),
  null_mean_accuracy = round(mean(null_accs), 4),
  null_sd_accuracy = round(stats::sd(null_accs), 4),
  permutation_p_value = round(emp_p, 4),
  stringsAsFactors = FALSE
)
utils::write.csv(summary_null, "results/polyglot_omics_permutation_null.csv", row.names = FALSE)
print(summary_null, row.names = FALSE)

p_null <- ggplot(data.frame(null_acc = null_accs), aes(x = null_acc)) +
  geom_histogram(bins = 18, fill = "#9ecae1", colour = "#2b5c8f") +
  geom_vline(xintercept = obs_acc, colour = "#d95f02", linetype = "dashed", linewidth = 1.1) +
  labs(
    title = "Polyglot Omics LOO Accuracy vs. Label-Permutation Null",
    subtitle = sprintf("Observed LOO Accuracy: %.3f | Empirical p = %.3f (%d permutations)", obs_acc, emp_p, n_perm),
    x = "Leave-One-Out Accuracy",
    y = "Permutation Count"
  ) +
  theme_minimal(base_size = 11)

ggsave("results/polyglot_omics_permutation_null.png", plot = p_null, width = 7.6, height = 4.6, dpi = 300)
