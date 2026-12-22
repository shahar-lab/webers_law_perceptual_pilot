# reads: artifacts/demographics_collected.rds, artifacts/collected.rds
# writes: data/raw/demographics.csv, reports-raw/07_data-validation-demographics-raw.html

#### BUILD DEMOGRAPHICS (one row per Prolific submission) ####

demographics_collected <- readRDS(file.path(artifacts_dir, "demographics_collected.rds"))
collected              <- readRDS(file.path(artifacts_dir, "collected.rds"))

# Returned submissions are dropped: their consent was revoked and Prolific blanks their
# data. Prolific's placeholders for a missing value become NA.
prolific_missing <- c("CONSENT_REVOKED", "DATA_EXPIRED", "N/A")

demographics_raw <- demographics_collected |>
  filter(Status != "RETURNED") |>
  mutate(across(everything(), \(x) if_else(x %in% prolific_missing, NA_character_, x))) |>
  transmute(
    prolific_id          = `Participant id`,
    status               = Status,
    time_taken_s         = `Time taken`,
    age                  = Age,
    sex                  = Sex,
    gender               = Gender,
    handedness           = Handedness,
    ethnicity            = `Ethnicity simplified`,
    country_of_birth     = `Country of birth`,
    country_of_residence = `Country of residence`,
    nationality          = Nationality,
    language             = Language,
    student_status       = `Student status`,
    employment_status    = `Employment status`,
    vision               = Vision,
    depression           = Depression,
    authenticity_check   = `Authenticity check: question-QID2`,
    bot_check            = `Authenticity check: Bots`,
    has_session_data     = `Participant id` %in% collected$prolific_id
  )

#### TYPE COERCION ####

# ASSUMED[no level order given]: Prolific's categorical answers keep alphabetical levels;
# sex is Female (reference), Male.
factor_cols <- c("status", "gender", "handedness", "ethnicity", "country_of_birth",
                 "country_of_residence", "nationality", "language", "student_status",
                 "employment_status", "vision", "depression", "authenticity_check", "bot_check")

demographics_raw <- demographics_raw |>
  mutate(
    prolific_id  = factor(prolific_id),
    across(c(time_taken_s, age), as.integer),
    sex          = factor(sex, levels = c("Female", "Male")),
    across(all_of(factor_cols), \(x) factor(x, levels = sort(unique(x))))
  ) |>
  arrange(prolific_id)

cat("demographics raw:", nrow(demographics_raw), "submissions,",
    sum(demographics_raw$has_session_data), "with a session file\n")

write_csv(demographics_raw, file.path(raw_dir, "demographics.csv"), na = "NA")

#### DESCRIBE: DATA DICTIONARY ####

demographics_dictionary <- tribble(
  ~column,                 ~class,    ~meaning,
  "prolific_id",           "factor",  "Prolific participant ID, matches prolific_id in the other raw tables.",
  "status",                "factor",  "Prolific submission status at export time.",
  "time_taken_s",          "integer", "Time on the Prolific study, s.",
  "age",                   "integer", "Age in years (Prolific profile).",
  "sex",                   "factor",  "Sex (Prolific profile). Levels: Female (reference), Male.",
  "gender",                "factor",  "Gender (Prolific profile).",
  "handedness",            "factor",  "Handedness (Prolific profile).",
  "ethnicity",             "factor",  "Simplified ethnicity (Prolific profile).",
  "country_of_birth",      "factor",  "Country of birth.",
  "country_of_residence",  "factor",  "Country of residence.",
  "nationality",           "factor",  "Nationality.",
  "language",              "factor",  "First language.",
  "student_status",        "factor",  "Currently a student (Yes/No).",
  "employment_status",     "factor",  "Employment status.",
  "vision",                "factor",  "Normal or corrected-to-normal vision (prescreener).",
  "depression",            "factor",  "Reported depression (prescreener).",
  "authenticity_check",    "factor",  "Prolific authenticity check result.",
  "bot_check",             "factor",  "Prolific bot-likelihood check.",
  "has_session_data",      "logical", "TRUE when a session file exists in data/collected/."
)

write_data_validation_report(demographics_raw, demographics_dictionary, "demographics", prefix = "07_")
