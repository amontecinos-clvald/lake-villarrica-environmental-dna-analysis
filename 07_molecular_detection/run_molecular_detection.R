# Synthetic molecular detection analysis; PCR detection is not occupancy.
run_molecular_detection <- function(input='data/synthetic/synthetic_processed.rds', out='outputs/07_detection') {
  dir.create(out, recursive=TRUE, showWarnings=FALSE)
  d <- readRDS(input)
  targets <- c('Bact16S','Dolicho_PCR','Microcystis_PCR')
  models <- setNames(vector('list',length(targets)),targets)
  coefs <- summaries <- frequencies <- predictions <- list()
  for (v in targets) {
    d[[v]] <- factor(as.character(d[[v]]),levels=c('0','1'))
    stopifnot(!anyNA(d[[v]]), length(unique(d[[v]]))==2)
    f <- reformulate(c('Temp_agua','Ntotal_mgL','Ptotal_mgL'),response=v)
    m <- glm(f,data=d,family=binomial())
    models[[v]] <- m
    s <- coef(summary(m)); b <- s[,1]; se <- s[,2]
    coefs[[v]] <- data.frame(target=v,term=rownames(s),estimate=b,SE=se,odds_ratio=exp(b),lower=exp(b-1.96*se),upper=exp(b+1.96*se),p_value=s[,4],row.names=NULL)
    summaries[[v]] <- data.frame(target=v,n=nobs(m),detected=sum(d[[v]]=='1'),AIC=AIC(m),converged=m$converged,full_rank=m$rank==length(coef(m)),boundary=m$boundary,extreme_fitted=any(fitted(m)<1e-6 | fitted(m)>1-1e-6))
    frequencies[[v]] <- do.call(rbind,lapply(split(d[[v]],d$Sitio),function(x) data.frame(n=length(x),detected=sum(x=='1'),frequency=mean(x=='1'))))
    frequencies[[v]]$site <- rownames(frequencies[[v]]); frequencies[[v]]$target <- v
    p <- predict(m,type='link',se.fit=TRUE)
    predictions[[v]] <- data.frame(target=v,sample=d$Id_sample,site=d$Sitio,probability=plogis(p$fit),lower=plogis(p$fit-1.96*p$se.fit),upper=plogis(p$fit+1.96*p$se.fit))
  }
  pairs <- combn(targets,2,simplify=FALSE)
  fisher <- do.call(rbind,lapply(pairs,function(p) {
    t <- table(d[[p[1]]],d[[p[2]]]); z <- fisher.test(t)
    data.frame(target1=p[1],target2=p[2],odds_ratio=unname(z$estimate),p_value=z$p.value)
  }))
  fisher$p_BH <- p.adjust(fisher$p_value,method='BH')
  freq <- do.call(rbind,frequencies); summ <- do.call(rbind,summaries)
  write <- function(x,n) write.csv(x,file.path(out,n),row.names=FALSE)
  write(summ,'detection_model_summary.csv'); write(do.call(rbind,coefs),'detection_coefficients.csv'); write(freq,'detection_by_site.csv'); write(do.call(rbind,predictions),'detection_predictions.csv'); write(fisher,'fisher_cooccurrence.csv')
  saveRDS(models,file.path(out,'binomial_models.rds'))
  p <- ggplot2::ggplot(freq,ggplot2::aes(x=site,y=frequency,fill=target))+ggplot2::geom_col(position='dodge')+ggplot2::labs(x='Synthetic site',y='Observed PCR detection frequency',fill='Marker')+ggplot2::theme_bw()
  ggplot2::ggsave(file.path(out,'detection_by_site.png'),p,width=8,height=5,dpi=300)
  print(summ,row.names=FALSE); print(fisher,row.names=FALSE)
  cat('Molecular detection completed. Wald intervals and Fisher tests are exploratory; repeated sampling and separation require further assessment.\n')
  invisible(models)
}
