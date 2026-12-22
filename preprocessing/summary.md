# Preprocessing Summary: Weber's law – emotional pictures, perceptual pilot

**Date created:** 2026-12-22

## 1. Data sources

- **Collected data:** `data/collected/` — 50 Pavlovia session CSVs (`webers_law_emotions_<id>_SESSION_<date>.csv`, one per participant, condition `perception`) and the Prolific demographics export (`prolific_demographic_export_*.csv`).
- **Raw data produced:** `data/raw/task.csv` (one row per main-task choice trial), `practice.csv` (one row per practice trial), `open_text.csv` (task explanation and experience feedback, one row per participant), `session.csv` (one row per participant), `demographics.csv` (one row per non-returned Prolific submission).
- **Processed data produced:** the same five tables in `data/processed/`. `task.csv` holds the surviving trials; the other tables hold the surviving participants.

## 2. Pipeline

- **Collected to raw:**
  - Read and bind every session CSV. jsPsych's `"null"`, `""` and `"NA"` become `NA`. Prolific's `CONSENT_REVOKED`, `DATA_EXPIRED` and `N/A` become `NA`.
  - Attention-event audit rows (window blur, tab hidden, fullscreen exit) are not trials and are dropped from the tidy tables. They are counted in the collected report.
  - The task table keeps the choice screen of each of the 138 trials (5 blocks: 28, 28, 28, 27, 27). Fixation and "too slow" screens are dropped.
  - `choice` is `left`/`right`, or `NA` when there was no response (jsPsych `none`). `time_elapsed` is re-zeroed per participant to the end of trial 1 and stored as `hms`.
  - Raw demographics drop returned submissions (consent revoked) and keep everyone else. `has_session_data` marks the submissions that have a session file.
  - Each raw table writes a data-validation HTML.
- **Raw to processed:**
  - Exclusions run one criterion per script, and `exclusion.md` lists each step with how many started, were excluded and remain.
  - No calculated columns are added. Processed `task.csv` drops `time_elapsed`, which stays in raw.

## 3. Exclusions and cutoffs

All cutoffs are set once in `main.R`.

1. **Participant, window exits** (`window_exit_max = 3`): exclude participants who left the window more than 3 times during the main task. There is no time-away criterion. One exit is one run of consecutive `left` rows. Every participant with at least one exit is listed in `10_window_exits.md`. Setting `apply_window_exclusion = FALSE` reports the exits without excluding anyone.
2. **Participant, missed trials** (`max_missed_pct = 20`): exclude participants with no response on more than 20% of the 138 choice trials (that is, 28 or more missed).
3. **Trial, RT** (`rt_min_ms = 150`): drop trials with no response, and trials with RT under 150 ms. No upper RT bound; trials time out at 10 s.

## 4. Reports

- `output/reports-collected/` — `02_summary-collected-data.html`:
  - rows and participants;
  - per participant: session time, window exits and time away (whole session and main task), attention events, practice, task and missed trials, median RT;
  - Prolific status, and Prolific submissions with no session file.
- `output/reports-raw/` — one `NN_data-validation-<table>-raw.html` per raw table, and `08_examining_task_raw.md`.
- `output/reports-processed/`:
  - `exclusion.md`;
  - `10_window_exits.md`;
  - `14_examining_task_processed.md`;
  - `15_rt_distribution.png`, `15_rt_by_trial.png`;
  - `16_participants_excerpt.md`, `16_data_treatment_excerpt.md`.

## 5. Findings

[Leave empty until the pipeline has been run and its reports inspected.]
