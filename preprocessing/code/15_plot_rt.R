# reads: data/processed/task.csv
# writes: reports-processed/15_rt_distribution.png, reports-processed/15_rt_by_trial.png

#### PLOT RT OF SURVIVING TASK TRIALS ####

# Descriptive only.
task_processed <- read_csv(file.path(processed_dir, "task.csv"), show_col_types = FALSE)

rt_distribution_plot <- ggplot(task_processed, aes(rt)) +
  geom_histogram(binwidth = 200, boundary = 0, fill = "steelblue", color = "white") +
  geom_vline(xintercept = rt_min_ms, linetype = "dashed", color = "grey40") +
  scale_x_continuous(breaks = seq(0, 10000, 1000), labels = label_comma()) +
  labs(x = "RT (ms, 200 ms bins)", y = "Trials",
       caption = paste0("Dashed line = RT cutoff (", rt_min_ms, " ms)")) +
  theme_minimal()

ggsave(file.path(reports_processed_dir, "15_rt_distribution.png"),
       rt_distribution_plot, width = 8, height = 4.5, dpi = 150)

# Every trial is one dot; the line is the median across participants; dashed lines
# mark block boundaries.
rt_median_by_trial <- task_processed |>
  group_by(trial) |>
  summarise(rt = median(rt), .groups = "drop")

block_starts <- task_processed |>
  group_by(block) |>
  summarise(first_trial = min(trial)) |>
  filter(block > 1)

rt_by_trial_plot <- ggplot(task_processed, aes(trial, rt)) +
  geom_point(size = 0.5, alpha = 0.15, color = "steelblue",
             position = position_jitter(width = 0.25, height = 0)) +
  geom_line(data = rt_median_by_trial, linewidth = 0.8, color = "#d95f02") +
  geom_vline(data = block_starts, aes(xintercept = first_trial - 0.5),
             linetype = "dashed", color = "grey50") +
  scale_y_continuous(labels = label_comma()) +
  scale_x_continuous(breaks = seq(0, 140, 20)) +
  labs(x = "Trial", y = "RT (ms)",
       caption = "Each dot = one trial; line = median across participants; dashed = block start") +
  theme_minimal()

ggsave(file.path(reports_processed_dir, "15_rt_by_trial.png"),
       rt_by_trial_plot, width = 8, height = 4.5, dpi = 150)
