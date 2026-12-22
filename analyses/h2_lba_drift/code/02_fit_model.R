# reads: artifacts/01_df.rds
# writes: artifacts/02_emc_fit.RData (EMC2 autosave), artifacts/02_fit_done.rds (marker)

#### FIT THE LBA ####

fit_file <- file.path(artifacts_dir, "02_emc_fit.RData")
done_file <- file.path(artifacts_dir, "02_fit_done.rds")

if (file.exists(done_file)) {
  message("Finished fit found; not refitted. Delete artifacts/02_fit_done.rds to extend it.")
} else {
  df <- readRDS(file.path(artifacts_dir, "01_df.rds"))

  # A fresh fit starts from make_emc(); an interrupted one resumes from its autosave.
  emc <- if (file.exists(fit_file)) fit_file else {
    design_fit <- design_fitted(nlevels(df$subjects))
    make_emc(df, design_fit, type = "blocked", par_groups = par_groups_fitted(design_fit),
             prior_list = prior_fitted(design_fit), n_chains = n_chains, compress = FALSE)
  }

  start_time <- Sys.time()
  emc <- fit(emc, fileName = fit_file, cores_for_chains = n_chains, verbose = TRUE,
             stop_criteria = stop_criteria, max_tries = max_tries, step_size = step_size)
  minutes <- as.numeric(difftime(Sys.time(), start_time, units = "mins"))

  # Convergence against the sample-stage criteria; an unconverged fit is kept and flagged.
  rule     <- stop_criteria$sample
  rhat_max <- max(sapply(rule$selection, function(s) max(as.numeric(unlist(
    gd_summary(emc, selection = s, stat = "max", stat_only = TRUE))), na.rm = TRUE)))
  ess_min  <- min(sapply(rule$selection, function(s) min(as.numeric(unlist(
    ess_summary(emc, selection = s, stat = "min", stat_only = TRUE))), na.rm = TRUE)))

  fit_done <- list(minutes = minutes, rhat_max = rhat_max, ess_min = ess_min,
                   converged = rhat_max < rule$max_gd && ess_min > rule$min_es)
  saveRDS(fit_done, done_file)
  message(sprintf("Fit: %.0f min, max R-hat %.3f, min ESS %.0f", minutes, rhat_max, ess_min))
}
