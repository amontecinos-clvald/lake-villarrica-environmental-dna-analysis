# Environmental multivariate analysis of synthetic freshwater monitoring data.
run_multivariate <- function(input = 'data/synthetic/synthetic_processed.rds',
                             out = 'outputs/03_multivariate') {
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  x <- readRDS(input)
  vars <- c('Temp_agua','pH','O2_mgL','NH4_mgL','Ntotal_mgL','Ptotal_mgL')
  stopifnot(all(c(vars,'Sitio','Id_sample') %in% names(x)))
  keep <- complete.cases(x[, vars])
  d <- x[keep, ]
  mat <- as.matrix(d[, vars])
  stopifnot(nrow(mat) > 3, all(is.finite(mat)), all(apply(mat,2,sd)>0))
  fit <- prcomp(mat, center=TRUE, scale.=TRUE)
  v <- fit$sdev^2/sum(fit$sdev^2)
  variance <- data.frame(PC=seq_along(v), proportion=v, cumulative=cumsum(v))
  scores <- data.frame(Id_sample=d$Id_sample, Sitio=d$Sitio, fit$x)
  loads <- data.frame(variable=rownames(fit$rotation), fit$rotation, row.names=NULL)
  write.csv(variance,file.path(out,'pca_variance.csv'),row.names=FALSE)
  write.csv(scores,file.path(out,'pca_scores.csv'),row.names=FALSE)
  write.csv(loads,file.path(out,'pca_loadings.csv'),row.names=FALSE)
  saveRDS(fit,file.path(out,'pca_model.rds'))
  axis_label <- function(i) sprintf('PC%d (%.1f%%)',i,100*v[i])
  p <- ggplot2::ggplot(variance,ggplot2::aes(PC,100*proportion))+ggplot2::geom_col(fill='#356887')+ggplot2::scale_x_continuous(breaks=variance$PC)+ggplot2::labs(x='Principal component',y='Explained variance (%)',title='Environmental PCA: synthetic data')+ggplot2::theme_bw()
  ggplot2::ggsave(file.path(out,'pca_scree.png'),p,width=7,height=4,dpi=300)
  mult <- 0.8*max(abs(fit$x[,1:3]))/max(abs(fit$rotation[,1:3]))
  arrows <- loads
  arrows[,c('PC1','PC2','PC3')] <- arrows[,c('PC1','PC2','PC3')]*mult
  p <- ggplot2::ggplot(scores,ggplot2::aes(PC1,PC2,color=Sitio))+ggplot2::geom_point(size=2.5)+ggplot2::geom_segment(data=arrows,ggplot2::aes(x=0,y=0,xend=PC1,yend=PC2),inherit.aes=FALSE,arrow=grid::arrow(length=grid::unit(2,'mm')),color='grey25')+ggplot2::geom_text(data=arrows,ggplot2::aes(PC1,PC2,label=variable),inherit.aes=FALSE,vjust=-0.5,size=3)+ggplot2::coord_equal()+ggplot2::labs(x=axis_label(1),y=axis_label(2),title='Environmental PCA: synthetic data',caption='Loading vectors rescaled for display')+ggplot2::theme_bw()
  ggplot2::ggsave(file.path(out,'pca_biplot.png'),p,width=8,height=6,dpi=300)
  fig <- plotly::plot_ly(scores,x=~PC1,y=~PC2,z=~PC3,color=~Sitio,text=~Id_sample,type='scatter3d',mode='markers',marker=list(size=4))
  for(i in seq_len(nrow(arrows))) {
    a <- arrows[i,]
    fig <- plotly::add_trace(fig,x=c(0,a$PC1),y=c(0,a$PC2),z=c(0,a$PC3),type='scatter3d',mode='lines+text',text=c('',a$variable),textposition='top center',line=list(color='#444444',width=4),inherit=FALSE,showlegend=FALSE)
  }
  fig <- plotly::layout(fig,title='Environmental PCA: synthetic data',scene=list(xaxis=list(title=axis_label(1)),yaxis=list(title=axis_label(2)),zaxis=list(title=axis_label(3))))
  htmlwidgets::saveWidget(fig,file.path(out,'pca_interactive.html'),selfcontained=FALSE)
  scaled <- scale(mat)
  rownames(scaled) <- make.unique(as.character(d$Id_sample))
  pheatmap::pheatmap(scaled,clustering_distance_rows='euclidean',clustering_distance_cols='euclidean',clustering_method='complete',main='Environmental predictors (z-scores; synthetic)',filename=file.path(out,'environmental_heatmap.png'),width=8,height=10)
  cat('Multivariate analysis completed:',nrow(d),'observations;',length(vars),'predictors.\n')
  invisible(fit)
}
