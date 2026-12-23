# reads: artifacts/01_emotional_images.rds, artifacts/02_neutral_images.rds
# writes: output/03_image_check.pdf, output/03_image_check.png

#### FIGURE: IMAGES THAT BEHAVE UNLIKE THEIR GROUP ####

emotional_images <- readRDS(file.path(artifacts_dir, "01_emotional_images.rds"))
neutral_images   <- readRDS(file.path(artifacts_dir, "02_neutral_images.rds"))

# Panel A: within each level, images are spread horizontally in order of adherence.
emotional_plot <- emotional_images |>
  group_by(valence_level) |>
  mutate(x = as.numeric(valence_level) + (rank(p, ties.method = "first") - (n() + 1) / 2) * 0.028) |>
  ungroup()

level_lines <- emotional_images |>
  distinct(valence_level, level_p) |>
  mutate(x = as.numeric(valence_level))

panel_a <- ggplot(emotional_plot, aes(x = x, y = p, colour = valence_level)) +
  geom_vline(xintercept = 3.5, colour = "grey70", linewidth = 0.4) +
  geom_hline(yintercept = 0.5, linetype = "dashed", colour = "grey50", linewidth = 0.4) +
  geom_segment(data = level_lines, aes(x = x - 0.38, xend = x + 0.38, y = level_p, yend = level_p),
               colour = "grey20", linewidth = 0.6) +
  geom_linerange(aes(ymin = lower, ymax = upper), linewidth = 0.35, alpha = 0.6) +
  geom_point(aes(shape = flagged), size = 1.6) +
  geom_text_repel(data = filter(emotional_plot, flagged), aes(label = emotional_image),
                  size = 2.3, colour = "grey15", max.overlaps = Inf, min.segment.length = 0,
                  segment.size = 0.25, seed = 1) +
  scale_x_continuous(breaks = seq_along(valence_levels), labels = valence_levels) +
  scale_colour_manual(values = level_pal, guide = "none") +
  scale_shape_manual(values = c(`FALSE` = 16, `TRUE` = 17), labels = c("no", "yes"), name = "Flagged") +
  coord_cartesian(ylim = c(0, 1)) +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        legend.position = "top", legend.justification = "right") +
  labs(x = "Valence level of the emotional image (left of the line: negative; right: positive)",
       y = "P(norm-adherent choice)",
       subtitle = paste0("Each point is one emotional image, with its ", interval_width * 100,
                         "% interval; black line = level mean; dashed line = 0.5 (chosen like a neutral image)"))

# Panel B: neutral images ordered by how much more or less often they are chosen.
neutral_plot <- neutral_images |>
  mutate(x = rank(resid_mean, ties.method = "first"))

panel_b <- ggplot(neutral_plot, aes(x = x, y = resid_mean, colour = category)) +
  geom_hline(yintercept = 0, linetype = "dashed", colour = "grey40") +
  geom_linerange(aes(ymin = lower, ymax = upper), linewidth = 0.35, alpha = 0.6) +
  geom_point(aes(shape = flagged), size = 1.6) +
  # Only the 8 most extreme flagged images per direction are labelled; all are in 02_neutral_images.md.
  geom_text_repel(data = filter(neutral_plot, flagged, x <= 8 | x > n() - 8), aes(label = neutral_image),
                  size = 2.3, colour = "grey15", max.overlaps = Inf, min.segment.length = 0,
                  segment.size = 0.25, seed = 1) +
  scale_colour_manual(values = category_pal, name = "Category") +
  scale_shape_manual(values = c(`FALSE` = 16, `TRUE` = 17), guide = "none") +
  theme_minimal(base_size = 12) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        axis.text.x = element_blank(), legend.position = "top", legend.justification = "right") +
  labs(x = "Neutral images, ordered", y = "P(chosen) - expected at its trials' levels",
       subtitle = "Each point is one neutral image; above 0 = chosen more often than an average neutral image")

p_final <- (panel_a / panel_b) +
  plot_annotation(tag_levels = "A") &
  theme(plot.tag = element_text(face = "bold", size = 14))

ggsave(file.path(output_dir, "03_image_check.pdf"), plot = p_final, width = 12, height = 10, bg = "white")
ggsave(file.path(output_dir, "03_image_check.png"), plot = p_final, width = 12, height = 10, dpi = 300, bg = "white")
