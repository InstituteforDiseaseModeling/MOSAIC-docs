# Code {#code}

The MOSAIC framework is implemented in an R package that handles data assembly, parameter sampling, simulation, and Bayesian calibration. The transmission engine is written in R; Python is used only by the environmental-suitability model (Keras/TensorFlow, called through `reticulate`). The repositories below are public, but the code is not released under an open-source license: its license reads "Copyright 2024 Bill & Melinda Gates Foundation. All rights reserved."

## Source repositories

- **[MOSAIC-pkg](https://github.com/InstituteforDiseaseModeling/MOSAIC-pkg)** --- the R package that prepares the data, samples from the priors, runs the metapopulation transmission engine (`run_simulation()`), calibrates it (`run_MOSAIC()`) and provides the plotting functions behind most of the figures on this site. The final release is tagged [`v2.0.0`](https://github.com/InstituteforDiseaseModeling/MOSAIC-pkg/releases/tag/v2.0.0). Its function reference, vignettes and release notes are published at [institutefordiseasemodeling.github.io/MOSAIC-pkg](https://institutefordiseasemodeling.github.io/MOSAIC-pkg/).
- **[MOSAIC-data](https://github.com/InstituteforDiseaseModeling/MOSAIC-data)** --- the processed inputs used by MOSAIC-pkg. Raw inputs are kept locally and are not published.
- **[MOSAIC-docs](https://github.com/InstituteforDiseaseModeling/MOSAIC-docs)** --- the source of this site. `scripts/make_figures.R` in this repository rebuilds the site's figures from the inputs shipped with MOSAIC-pkg 2.0.0, using the package's plotting functions where they exist.
- **[laser-cholera](https://github.com/InstituteforDiseaseModeling/laser-cholera)** --- the Python metapopulation engine, built on the [LASER](https://github.com/InstituteforDiseaseModeling/laser) platform, from which the R engine was ported (laser-cholera 0.16.1). MOSAIC-pkg does not call it. The port was validated with the engine's `rng = "replay"` mode, which replays the random draws recorded from a laser-cholera run and checks that the R engine requests exactly the same draws.
- **[ai-cholera-data-mining](https://github.com/InstituteforDiseaseModeling/ai-cholera-data-mining)** --- the pipeline that extracts weekly case and death counts from situation reports and other documents (see [Surveillance reconciliation](#surveillance-reconciliation)).

The climate and ENSO inputs are assembled by two internal pipelines (`open-meteo-pipeline` and `enso-data`), and the WHO weekly surveillance series and the GTFCC vaccination log are retrieved by an internal scraper (`ees-cholera-mapping`); their outputs are part of MOSAIC-data. The Johns Hopkins surveillance series is read from its public archive on OSF (see [Data vintage](#data-vintage)). These internal repositories, and those that hold MOSAIC applications such as vaccination scenarios and country analyses, are private.

## Installation

A complete walk-through (R, Python, JAGS, geospatial dependencies) lives in the package's own [Installation vignette](https://institutefordiseasemodeling.github.io/MOSAIC-pkg/articles/Installation.html). To install the final release:

```r
# Install MOSAIC-pkg 2.0.0 from GitHub
remotes::install_github("InstituteforDiseaseModeling/MOSAIC-pkg@v2.0.0")

# Optional: the Python (Keras/TensorFlow) environment used only by the
# environmental-suitability model. Simulation and calibration do not need it.
MOSAIC::install_dependencies()

# Verify
MOSAIC::check_dependencies()
```

## Running the model

The default configuration (`MOSAIC::config_default`) and priors (`MOSAIC::priors_default`) ship with the package and are the ones this site describes. The main entry points are:

- `run_simulation()` --- one simulation of the transmission engine for a configuration. Its `rng` argument selects the engine mode: `"rng"`, the stochastic model of the [Model description](#model-description) and the mode of every calibration; `"expected"`, a deterministic mean-field run in which every random transition takes its mean, which has no extinction and so runs above the mean of stochastic runs wherever counts become small; and `"replay"`, the validation mode described above.
- `sample_parameters()` --- a configuration with parameters drawn from the priors.
- `run_MOSAIC()` --- a calibration: prior sampling, parallel simulation, the coarsened posterior and best-fit ensemble, predictions and the calibration report (see [Model calibration](#model-calibration-1)).
- `run_rolling_cv()` and `evaluate_rolling_cv()` --- rolling-origin cross-validation of the forecasts (see [Model forecasting](#model-forecasting)).
- `update_mosaic_data()` --- the data refresh that rebuilds the processed inputs (see [Data](#data)).
- `est_suitability()` --- the environmental-suitability model (see [Modeling environmental suitability](#modeling-environmental-suitability)).

The driver vignettes cover the typical workflows end to end:

- **[Running simulations](https://institutefordiseasemodeling.github.io/MOSAIC-pkg/articles/Running-simulations.html)** --- a single stochastic simulation of the metapopulation engine for a chosen configuration.
- **[Running MOSAIC](https://institutefordiseasemodeling.github.io/MOSAIC-pkg/articles/Running-MOSAIC.html)** --- the calibration pipeline, from prior sampling to the ensemble predictions and the calibration report.

A minimal simulation call from R looks like this:

```r
library(MOSAIC)
model <- run_simulation(config = MOSAIC::config_default, seed = 123)
reported_cases <- model$results$reported_cases   # locations x days
```

## Deployment at scale

Calibration runs are parallelised across the cores of one machine with a local PSOCK cluster of R worker processes; the BLAS and OpenMP thread-count environment variables are pinned to 1 in each worker so that the workers do not oversubscribe the cores. The [Deployment vignette](https://institutefordiseasemodeling.github.io/MOSAIC-pkg/articles/Deployment.html) covers setting up a large virtual machine for production runs.
