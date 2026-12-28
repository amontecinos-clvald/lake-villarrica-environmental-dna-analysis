# Candidate Gamma GLM comparison for synthetic environmental data.
run_model_selection <- function(input = 'outputs/04_models/gamma_models.rds', out = 'outputs/05_selection') {
  models <- readRDS(input)
  stopifnot(is.list(models), length(models) > 0, all(vapply(models, inherits, logical(1), 'glm')))
  frames <- lapply(models, model.frame)
  stopifnot(all(vapply(frames, function(x) identical(rownames(x), rownames(frames[[1]])) && identical(model.response(x), model.response(frames[[1]])), logical(1))))
  tab <- do.call(rbind, lapply(seq_along(models), function(i) {
    m <- models[[i]]; ll <- logLik(m); k <- attr(ll, 'df'); n <- nobs(m)
    valid <- isTRUE(m$converged) && m$rank == length(coef(m)) && is.finite(AIC(m)) && n > k + 1
    data.frame(model = names(models)[i], n = n, K = k, AIC = AIC(m), AICc = if(valid) AIC(m) + 2*k*(k+1)/(n-k-1) else Inf, eligible = valid)
  }))
  stopifnot(any(tab$eligible))
  tab <- tab[order(tab$AICc), ]; tab$delta_AICc <- tab$AICc - min(tab$AICc)
  w <- exp(-tab$delta_AICc/2); tab$Akaike_weight <- w/sum(w)
  dir.create(out, recursive=TRUE, showWarnings=FALSE)
  write.csv(tab, file.path(out,'model_selection.csv'), row.names=FALSE)
  saveRDS(models[[tab$model[1]]], file.path(out,'selected_model.rds'))
  writeLines(c(paste('Selected by AICc:',tab$model[1]), 'Selection is conditional on the candidate set and likelihood assumptions.', 'Synthetic data only; diagnostic assessment remains necessary.'), file.path(out,'selection_summary.txt'))
  p <- ggplot2::ggplot(tab[tab$eligible,], ggplot2::aes(x=reorder(model,-delta_AICc), y=delta_AICc)) + ggplot2::geom_col(fill='#447799') + ggplot2::coord_flip() + ggplot2::labs(x=NULL,y='Delta AICc',title='Candidate Gamma GLMs',subtitle='Synthetic data; smaller is better') + ggplot2::theme_minimal(base_size=12)
  ggplot2::ggsave(file.path(out,'delta_aicc.png'),p,width=8,height=4,dpi=300)
  print(tab,row.names=FALSE); cat('Model selection completed:',tab$model[1],'\n')
  invisible(tab)
}
