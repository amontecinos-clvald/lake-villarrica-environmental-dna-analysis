# Gamma GLMs for the synthetic freshwater monitoring demonstration.
run_statistical_models <- function(input = 'data/synthetic/synthetic_processed.rds', out = 'outputs/04_models') {
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  d <- readRDS(input)
  forms <- list(M0_null = DNA_ngul ~ 1,
    M1_spatiotemporal = DNA_ngul ~ Dia_num + Sitio,
    M2_physicochemical = DNA_ngul ~ Dia_num + Sitio + Temp_agua + pH + O2_mgL,
    M3_nutrient = DNA_ngul ~ Dia_num + Sitio + Temp_agua + pH + O2_mgL + NH4_mgL + Ntotal_mgL + Ptotal_mgL,
    M4_interaction = DNA_ngul ~ Week + Sitio * (Temp_agua + Ptotal_mgL) + NH4_mgL + Ntotal_mgL)
  vars <- unique(unlist(lapply(forms, all.vars)))
  d <- droplevels(d[complete.cases(d[, vars]), , drop = FALSE])
  stopifnot(nrow(d) > 0, all(is.finite(d$DNA_ngul)), all(d$DNA_ngul > 0))
  models <- lapply(forms, function(f) glm(f, data = d, family = Gamma(link = 'log'), na.action = na.fail, control = glm.control(maxit = 100)))
  info <- do.call(rbind, lapply(names(models), function(n) {
    m <- models[[n]]
    data.frame(model = n, formula = paste(deparse(formula(m)), collapse = ' '), n = nobs(m), rank = m$rank, residual_df = df.residual(m), converged = m$converged, full_rank = m$rank == length(coef(m)), AIC = AIC(m), deviance = deviance(m), dispersion = summary(m)$dispersion)
  }))
  coefficients <- do.call(rbind, lapply(names(models), function(n) {
    z <- broom::tidy(models[[n]])
    z$model <- n
    z$mean_ratio <- exp(z$estimate)
    z
  }))
  saveRDS(models, file.path(out, 'gamma_models.rds'))
  write.csv(info, file.path(out, 'model_summary.csv'), row.names = FALSE)
  write.csv(coefficients, file.path(out, 'model_coefficients.csv'), row.names = FALSE)
  writeLines(unlist(lapply(names(models), function(n) c(n, capture.output(summary(models[[n]])), ''))), file.path(out, 'model_details.txt'))
  print(info[, c('model','n','residual_df','converged','full_rank','AIC')], row.names = FALSE)
  if (any(!info$converged | !info$full_rank | !is.finite(info$AIC))) warning('At least one candidate requires review before model selection.')
  cat('Statistical modeling completed:', length(models), 'candidate Gamma GLMs.\n')
  invisible(models)
}
