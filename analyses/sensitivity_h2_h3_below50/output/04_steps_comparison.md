# Sensitivity: drift (H2) and sv (H3) steps with and without the low-adherence images

full = all images (analyses/h2_lba_drift/); sensitivity = images with observed adherence < 0.5 removed. Group-level means; steps = stronger - weaker; 90% HDI; pd = probability of direction.

**H2 (v):** met if every step's HDI lower bound > 0.1 (ROPE [-0.1, 0.1]). **H3 (sv, natural scale):** met if every step's HDI lower bound > 0.

## Verdicts

|hypothesis |parameter |fit         | steps_met|all_met |
|:----------|:---------|:-----------|---------:|:-------|
|H2 (drift) |v         |full        |         3|FALSE   |
|H2 (drift) |v         |sensitivity |         3|FALSE   |
|H3 (sv)    |sv        |full        |         1|FALSE   |
|H3 (sv)    |sv        |sensitivity |         1|FALSE   |

## Steps

|parameter |step  |fit         | median| hdi_lower| hdi_upper|     pd|criterion_met |
|:---------|:-----|:-----------|------:|---------:|---------:|------:|:-------------|
|v         |7 - 6 |full        |  0.140|     0.050|     0.231|  99.35|FALSE         |
|v         |7 - 6 |sensitivity |  0.079|    -0.004|     0.166|  93.73|FALSE         |
|v         |8 - 7 |full        |  0.281|     0.177|     0.385| 100.00|TRUE          |
|v         |8 - 7 |sensitivity |  0.266|     0.177|     0.366| 100.00|TRUE          |
|v         |3 - 4 |full        |  0.243|     0.139|     0.347| 100.00|TRUE          |
|v         |3 - 4 |sensitivity |  0.209|     0.111|     0.312|  99.95|TRUE          |
|v         |2 - 3 |full        |  0.450|     0.340|     0.564| 100.00|TRUE          |
|v         |2 - 3 |sensitivity |  0.413|     0.305|     0.515| 100.00|TRUE          |
|sv        |7 - 6 |full        | -0.008|    -0.085|     0.070|  56.58|FALSE         |
|sv        |7 - 6 |sensitivity |  0.003|    -0.070|     0.076|  52.78|FALSE         |
|sv        |8 - 7 |full        |  0.042|    -0.045|     0.120|  79.62|FALSE         |
|sv        |8 - 7 |sensitivity |  0.036|    -0.040|     0.114|  78.32|FALSE         |
|sv        |3 - 4 |full        | -0.016|    -0.102|     0.075|  61.25|FALSE         |
|sv        |3 - 4 |sensitivity | -0.004|    -0.094|     0.078|  53.20|FALSE         |
|sv        |2 - 3 |full        |  0.124|     0.028|     0.214|  98.57|TRUE          |
|sv        |2 - 3 |sensitivity |  0.122|     0.030|     0.211|  98.95|TRUE          |
