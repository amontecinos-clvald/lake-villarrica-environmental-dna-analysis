# Integrated figures from the synthetic demonstration workflow.
run_visualization <- function() {
  out <- 'outputs/10_visualization'
  dir.create(out, recursive=TRUE, showWarnings=FALSE)
  dir.create('docs/assets', recursive=TRUE, showWarnings=FALSE)
  panels <- list(
    figure_1_exploratory = c('02_eda/edna_by_site.png','03_multivariate/pca_biplot.png','02_eda/sampling_heatmap.png'),
    figure_2_modeling = c('05_selection/delta_aicc.png','06_diagnostics/observed_vs_fitted.png','08_predictions/environmental_effects.png'),
    figure_3_spatiotemporal = c('09_spatiotemporal/temporal_edna.png','09_spatiotemporal/synthetic_spatial_edna.png','07_detection/detection_by_site.png'))
  # PNG is a dependency of common R graphics packages; declare it explicitly.
  if (!requireNamespace('png', quietly=TRUE)) stop('Install the png package first.')
  for (nm in names(panels)) {
    paths <- file.path('outputs', panels[[nm]])
    stopifnot(all(file.exists(paths)))
    imgs <- lapply(paths, png::readPNG)
    draw <- function() {
      grid::grid.newpage()
      grid::pushViewport(grid::viewport(layout=grid::grid.layout(2, 2, heights=grid::unit(c(1,1),'null'))))
      for (i in seq_along(imgs)) {
        r <- if(i==3) 2 else 1
        cl <- if(i==3) 1:2 else i
        grid::pushViewport(grid::viewport(layout.pos.row=r,layout.pos.col=cl))
        grid::grid.raster(imgs[[i]], width=grid::unit(0.94,'snpc'), height=grid::unit(0.94*nrow(imgs[[i]])/ncol(imgs[[i]]),'snpc'), interpolate=TRUE)
        grid::grid.text(LETTERS[i], x=0.02,y=0.97,just=c('left','top'),gp=grid::gpar(fontface='bold',fontsize=15))
        grid::popViewport()
      }
      grid::popViewport()
    }
    p <- file.path(out,paste0(nm,'.png'))
    grDevices::png(p,width=3600,height=2800,res=300,bg='white'); draw(); grDevices::dev.off()
    grDevices::pdf(file.path(out,paste0(nm,'.pdf')),width=12,height=9.33); draw(); grDevices::dev.off()
    file.copy(p,file.path('docs/assets',basename(p)),overwrite=TRUE)
  }
  cat('Scientific visualization completed: 3 integrated figures (PNG and PDF).\n')
  invisible(panels)
}
