# Lake Villarrica: reproducible synthetic-data workflow.
# Run from the repository root.
modules <- c(
  '01_data_preprocessing/build_synthetic_data.R',
  '02_exploratory_analysis/run_eda.R',
  '03_multivariate_analysis/run_multivariate.R',
  '04_statistical_modeling/run_statistical_models.R',
  '05_model_selection/run_model_selection.R',
  '06_model_diagnostics/run_model_diagnostics.R',
  '07_molecular_detection/run_molecular_detection.R',
  '08_model_predictions/run_model_predictions.R',
  '09_spatiotemporal_analysis/run_spatiotemporal.R',
  '10_visualization/run_visualization.R'
)
missing <- modules[!file.exists(modules)]
if (length(missing)) stop('Missing scripts: ', paste(missing, collapse=', '))
start <- Sys.time()
for (i in seq_along(modules)) {
  message(sprintf('\n[%02d/10] %s', i, modules[i]))
  env <- new.env(parent=globalenv())
  sys.source(modules[i], envir=env)
  fn <- tools::file_path_sans_ext(basename(modules[i]))
  get(fn, envir=env, inherits=FALSE)()
}
dir.create('outputs', showWarnings=FALSE)
writeLines(capture.output(sessionInfo()), 'outputs/sessionInfo.txt')
message(sprintf('PIPELINE COMPLETED: 10 modules executed in %.1f seconds.', as.numeric(difftime(Sys.time(), start, units='secs'))))
