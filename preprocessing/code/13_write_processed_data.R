# reads: artifacts/12_after_rt.rds, data/raw/{practice,open_text,session,demographics}.csv
# writes: data/processed/{task,practice,open_text,session,demographics}.csv

#### WRITE PROCESSED DATA ####

step12 <- readRDS(file.path(artifacts_dir, "12_after_rt.rds"))

final_pids <- step12$after_missed_pids

# Task: the trials that survived every exclusion step. time_elapsed stays in raw only.
task_processed <- step12$task_after_rt |>
  select(-time_elapsed)
write_csv(task_processed, file.path(processed_dir, "task.csv"), na = "NA")

# The per-participant tables keep the surviving participants only. They are filters,
# not exclusion criteria: raw keeps everyone.
keep_final_participants <- function(table_name) {
  read_csv(file.path(raw_dir, paste0(table_name, ".csv")), show_col_types = FALSE) |>
    mutate(prolific_id = as.character(prolific_id)) |>
    filter(prolific_id %in% final_pids)
}

practice_processed     <- keep_final_participants("practice")
open_text_processed    <- keep_final_participants("open_text")
session_processed      <- keep_final_participants("session")
demographics_processed <- keep_final_participants("demographics")

write_csv(practice_processed,     file.path(processed_dir, "practice.csv"),     na = "NA")
write_csv(open_text_processed,    file.path(processed_dir, "open_text.csv"),    na = "NA")
write_csv(session_processed,      file.path(processed_dir, "session.csv"),      na = "NA")
write_csv(demographics_processed, file.path(processed_dir, "demographics.csv"), na = "NA")

processed_rows <- tibble(
  table = c("task", "practice", "open_text", "session", "demographics"),
  rows  = c(nrow(task_processed), nrow(practice_processed), nrow(open_text_processed),
            nrow(session_processed), nrow(demographics_processed)),
  participants = c(n_distinct(task_processed$prolific_id),
                   n_distinct(practice_processed$prolific_id),
                   n_distinct(open_text_processed$prolific_id),
                   n_distinct(session_processed$prolific_id),
                   n_distinct(demographics_processed$prolific_id))
)
print(processed_rows)

cat("NA per column in processed task:\n")
print(colSums(is.na(task_processed))[colSums(is.na(task_processed)) > 0])
