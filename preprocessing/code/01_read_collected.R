# reads: data/collected · writes: artifacts/collected.rds/.csv, artifacts/demographics_collected.rds

#### READ COLLECTED SESSION FILES ####

# One Pavlovia CSV per participant; read every CSV present rather than a hardcoded list,
# so the pipeline scales as more participants arrive.
session_files <- list.files(collected_dir, pattern = "^webers_law_emotions_.*\\.csv$",
                            full.names = TRUE)

collected <- session_files |>
  map(\(f) read_csv(f, col_types = cols(.default = "c")) |> mutate(source_file = basename(f))) |>
  list_rbind() |>
  rename(prolific_id = prolific_pid)

# Values that only look like data become proper NA before any coercion.
# jsPsych writes "null" for an empty response or RT.
collected <- collected |>
  mutate(across(everything(), \(x) na_if(na_if(na_if(x, "NA"), ""), "null")))

# Attention-event audit rows (window blur, tab hidden, fullscreen exit) are logged in
# some files only; give every file the column so the trial filters below always work.
if (!"event_type" %in% names(collected)) collected$event_type <- NA_character_

#### READ COLLECTED DEMOGRAPHICS (Prolific export) ####

demographics_files <- list.files(collected_dir, pattern = "^prolific_demographic_export.*\\.csv$",
                                 full.names = TRUE)

demographics_collected <- demographics_files |>
  map(read_csv, col_types = cols(.default = "c")) |>
  list_rbind()

cat("Collected:", length(session_files), "session files,", nrow(collected), "rows,",
    n_distinct(collected$prolific_id), "participants;",
    nrow(demographics_collected), "Prolific demographics rows\n")

saveRDS(collected, file.path(artifacts_dir, "collected.rds"))
saveRDS(demographics_collected, file.path(artifacts_dir, "demographics_collected.rds"))
write_csv(collected, file.path(artifacts_dir, "collected.csv"), na = "")
