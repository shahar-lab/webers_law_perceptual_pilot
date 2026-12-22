# reads: artifacts/04_level_draws.rds
# writes: output/05_posterior_h1.pdf, output/05_posterior_h1.png

#### PLOT POSTERIORS: LEVEL MEANS ON TWO SCALES ####

level_draws <- readRDS(file.path(artifacts_dir, "04_level_draws.rds"))

# Panel B converts each draw to a probability with plogis(), so its median and HDI are on
# the probability scale. It is P(norm-adherent choice) for a participant at the group
# mean, not the average of participants' probabilities.
prob_draws <- level_draws |>
  mutate(level_mean = plogis(level_mean))

# Level means are not effects, so no zero line and no pd.
plot_levels <- function(draws, x_label, label_format, right_pad, clamp = c(-Inf, Inf)) {
  stats <- draws |>
    group_by(valence_level) |>
    summarise(med = median(level_mean)) |>
    mutate(label = sprintf(label_format, valence_level, med))

  r   <- range(draws$level_mean)
  lim <- c(max(clamp[1], r[1] - 0.20 * diff(r)), min(clamp[2], r[2] + right_pad * diff(r)))

  ggplot(draws, aes(x = level_mean, y = 0, fill = valence_level, colour = valence_level)) +
    stat_slab(alpha = 0.50) +
    stat_pointinterval(point_interval = "median_hdi", .width = hdi_width, point_size = 2) +
    geom_text(data = stats, aes(x = lim[1], y = Inf, label = label, colour = valence_level),
              hjust = 0, vjust = seq(1.4, by = 1.3, length.out = nrow(stats)),
              size = 3, show.legend = FALSE) +
    scale_fill_manual(values = level_pal, guide = guide_legend(override.aes = list(alpha = 0.7))) +
    scale_colour_manual(values = level_pal, guide = "none") +
    posterior_theme +
    labs(x = x_label, fill = "Valence level") +
    coord_cartesian(xlim = lim, ylim = c(0, 1.3), clip = "off")
}

panel_a <- plot_levels(level_draws,
                       x_label      = paste0("Valence-level mean (", scale_label, ")"),
                       label_format = "%s: [median = %.2f]",
                       right_pad    = 0.20)

panel_b <- plot_levels(prob_draws,
                       x_label      = "Valence-level mean (probability of a norm-adherent choice)",
                       label_format = "%s: [median = %.2f]",
                       right_pad    = 0.05,
                       clamp        = c(0, 1)) +
  scale_x_continuous(labels = scales::label_number(accuracy = 0.01))

p_final <- (panel_a / panel_b) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

plot_name <- "05_posterior_h1"
ggsave(file.path(output_dir, paste0(plot_name, ".pdf")), plot = p_final, width = 10, height = 8, bg = "white")
ggsave(file.path(output_dir, paste0(plot_name, ".png")), plot = p_final, width = 10, height = 8, dpi = 300, bg = "white")
