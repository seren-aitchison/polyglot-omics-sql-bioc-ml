SELECT
  m.sample_id,
  m.cohort_arm,
  r.expr_score_1,
  r.expr_score_2,
  p.prot_score_1
FROM sample_meta m
INNER JOIN rna_panel r ON m.sample_id = r.sample_id
INNER JOIN prot_panel p ON m.sample_id = p.sample_id
ORDER BY m.sample_id;
