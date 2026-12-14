# Model versions {#model-versions}

Table \@ref(tab:model-versions-table) lists the major versions of MOSAIC, the most recent first, with the design each one introduced. The release notes of every version of the MOSAIC R package are in its [NEWS](https://github.com/InstituteforDiseaseModeling/MOSAIC-pkg/blob/v2.0.0/NEWS.md).

Table: (\#tab:model-versions-table) Major versions of MOSAIC, most recent first.

| Version | Date | Design |
|:--------------|:-----------------|:------------------------------------------------------------------------|
| 2.0.0 (final) | 13 December 2026 | The model this site describes, tagged [`v2.0.0`](https://github.com/InstituteforDiseaseModeling/MOSAIC-pkg/releases/tag/v2.0.0) in the MOSAIC R package: a stochastic, daily SVEIWRS metapopulation model of 40 countries from 1 January 2018 to 1 July 2027, with human-to-human and environmental transmission, environmental suitability from a deep-learning model of climate, first and second vaccine doses, and an observation process for suspected cases and deaths, calibrated by a coarsened Bayesian posterior and a best-fit ensemble. The model, data and priors of 1.9, with the fixes of a final review. |
| 1.9 | December 2026 | Data refresh with surveillance to November 2026: default configuration v8.0, priors v19.0 and the suitability series psi E. |
| 1.7 | November 2026 | Locations need not be countries, so subnational models can be built and calibrated. |
| 1.3 to 1.5 | October 2026 | Calibration on a coarsened posterior over every draw, with a best-fit ensemble, a convergence status that says when there are enough simulations, and a calibration report. |
| 1.0 | October 2026 | First stable release, after review of 28 national calibrations. |
| 0.67 to 0.103 | September to October 2026 | The transmission engine moved from the Python laser-cholera package into the R package and was extended: a per-capita environmental dose, deaths decided at onset from a time-varying reported case fatality ratio, first and second vaccine doses, reconciled surveillance series, and a model window starting in 2018. |
| 0.1 to 0.66 | May 2025 to September 2026 | The transmission engine runs in the Python laser-cholera package; the R package assembles the data, estimates the priors and calibrates the model. |
| Prototype | 2024 | Initial model in R: the SVEIWRS compartments, human mobility, environmental transmission and the observation process, used to scope the data sources and the priors. |
