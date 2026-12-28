# Lake Villarrica | Environmental DNA and Environmental Data Science

A reproducible R workflow inspired by freshwater environmental DNA monitoring in Lake Villarrica, Chile. The public-facing demonstration uses independently generated synthetic data, not original research observations.

## Overview

The workflow integrates environmental monitoring, exploratory statistics, multivariate analysis, generalized linear models, molecular detection and spatiotemporal visualization. The demonstration contains 45 observations, 25 variables, five synthetic sites and seven sampling weeks.

## Workflow

| Module | Methods |
|---|---|
| 01 | Synthetic data generation and preprocessing |
| 02 | Descriptive statistics and Spearman correlations |
| 03 | PCA of six environmental predictors and heatmaps |
| 04 | Gamma GLMs with log link for positive DNA concentrations |
| 05 | Candidate model comparison using AICc |
| 06 | DHARMa residual diagnostics, collinearity and influence |
| 07 | Binomial GLMs and Fisher exact tests for molecular detection |
| 08 | Estimated marginal means, contrasts and conditional predictions |
| 09 | Temporal summaries and synthetic spatial visualization |
| 10 | Integrated scientific figures in PNG and PDF |

## Example outputs

### Exploratory and multivariate analysis
![Exploratory analysis](docs/assets/figure_1_exploratory.png)

### Statistical modeling
![Statistical modeling](docs/assets/figure_2_modeling.png)

### Spatiotemporal analysis
![Spatiotemporal analysis](docs/assets/figure_3_spatiotemporal.png)

## Reproduce the workflow

From the repository root, using R 4.5.1 and the recorded package environment:

```r
renv::restore()
```

```sh
Rscript run_pipeline.R
```

On Linux or another Bash-compatible environment:

```sh
bash scripts/run_pipeline.sh
```

The workflow generates synthetic inputs and writes results to `outputs/`. See [variable dictionary](docs/data_dictionary.md). Package versions are recorded in `renv.lock`.

## Demonstration results and limitations

All ten modules executed successfully in approximately 20 seconds on the development machine. All five Gamma models and three binomial models converged with full-rank designs. The nutrient model was preferred by AICc among the specified candidates. In-sample RMSE and MAE were approximately 0.459 and 0.378, respectively; these are not external predictive validation metrics.

These results describe simulated observations only. Total extracted DNA concentration is not a taxon-specific abundance measure, and PCR detection is not proof of ecological presence or absence. Repeated sampling, filter effects, detection uncertainty and potential dependence require explicit consideration in empirical applications. Model selection and convergence do not establish ecological validity. An auxiliary diagnostic fitting warning was observed during development. Synthetic spatial coordinates do not represent actual sampling locations. Integrated PDF figures contain raster graphics.

## Technical skills

R, tidyverse, ggplot2, PCA, GLMs, AICc, DHARMa, emmeans, sf, plotly, reproducible workflows, Git and Bash.

## Author

Alejandro Montecinos — PhD in Ecology and Evolution.
