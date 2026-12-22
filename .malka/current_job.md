Job Card
JOB
Preprocess the Weber's law perceptual pilot: collected -> raw -> processed, with reports like PHQ9_VS_CBCU/preprocessing
FOLDER
preprocessing/ (new)
ROUTED READS
- 01-preprocessing/references/01_convert-collected-to-raw.md
- 01-preprocessing/references/02_convert-raw-to-processed.md
- 01-preprocessing/references/how-to-examine.md
- 01-preprocessing/references/how-to-summarise-exclusions.md
- 01-preprocessing/references/how-to-summarise-participants.md
- 01-preprocessing/references/how-to-build-data-validation.md
- 01-preprocessing/references/conversion-and-filter-traps.md
- 01-preprocessing/references/handling-leaving-window.md
- 01-preprocessing/assets/example-examining-report.md
- 01-preprocessing/assets/example-data-validation.html
CHECKS
- Do we know what files from collected should be pulled to be converted to raw?
- Do we know class and domain per column?
- Do we know what counts as missing data ?
- Participant-level exclusion criteria and cutoffs
- Trial-level exclusion criteria and cutoffs
- Calculated columns and formulae
- Which demographic variables to report (age, sex, group, …)
- raw, processed, or both
- `window_exit_max` (one exit is one sequence of `left` trials)
SPECIFICATION
- Model the pipeline on PHQ9_VS_CBCU/preprocessing (structure, report style, exclusion.md, excerpts, RT plots).
- Collected: 50 Pavlovia session CSVs (webers_law_emotions_*.csv), moved from data/ into data/collected/. Optional Prolific demographics export also in data/collected/ (step skipped until present).
- Raw tables: task.csv (choice trials), practice.csv, open_text.csv (explanation, experience), session.csv (one row per participant), demographics.csv (when Prolific export exists). Validation HTML per raw table.
- Missing: "null", "", "NA" -> NA.
- Window exits (revised 2026-12-22): exclude participants with more than 3 exits during the task (window_exit_max = 3); no time-away criterion; applied (apply_window_exclusion = TRUE).
- Participant exclusion: > 20% of 138 choice trials missed (no response).
- Trial exclusion: no response, and RT < 150 ms.
- Calculated columns: none beyond existing.
- Demographics: age and sex from the Prolific export, when present.
- Report folders: output/reports-collected, reports-raw, reports-processed.
