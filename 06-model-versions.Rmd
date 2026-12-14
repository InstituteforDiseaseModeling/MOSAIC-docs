# Model versions {#model-versions}

This chapter records how MOSAIC reached its final state. The other chapters describe the final model, MOSAIC 2.0.0, as it stands; here we list the model versions, the final state of the code and data, the release history of the MOSAIC R package, the evidence behind the main design choices, and the known limitations of the final model.

Table: (\#tab:model-versions-table) Model versions of MOSAIC.

| Version | Description |
|:---------------------|:-----------------------------------------------------------------------|
| v0.1 (superseded) | Initial beta release in R (2024). Established the SVEIWRS compartmental structure, the mobility and environmental transmission terms, and the observation process, and was used to scope data sources and parameter priors before the LASER port. |
| v1.0 (final) | The model this site describes. The transmission engine was developed in the Python [laser-cholera](https://github.com/InstituteforDiseaseModeling/laser-cholera) metapopulation model and ported to R inside the [MOSAIC R package](https://github.com/InstituteforDiseaseModeling/MOSAIC-pkg), which also handles data assembly, parameter sampling and Bayesian calibration. Package releases 1.0.0 (October 2026) to 2.0.0 (December 2026); 2.0.0 is the final release. |
| District-level model (not built) | Planned as model version 2.0 in earlier editions of this site (unrelated to package release 2.0.0): district-level data and hierarchical likelihoods. It was not built as a separate model version; the final engine accepts subnational locations (see [Location sets](#location-sets)). |
| Agent-based model (not built) | Planned as model version 3.0 in earlier editions of this site: an agent-based component with richer immune dynamics, including biphasic vaccine waning and individual-level exposure history. |

## Final state {#final-state}

Table: (\#tab:final-state-table) Final state of MOSAIC.

| Item | Final state |
|:------------------|:-------------------------------------------------------------------------|
| Package | MOSAIC-pkg 2.0.0, tagged [`v2.0.0`](https://github.com/InstituteforDiseaseModeling/MOSAIC-pkg/releases/tag/v2.0.0) on 13 December 2026 (commit `3dfc1a1`). |
| Engine | R implementation of the laser-cholera 0.16.1 engine with MOSAIC's later changes to the model, such as the per-capita environmental dose and fatal onsets; its replay mode checks it draw for draw against laser-cholera in that engine's forms (see [Engine modes](#engine-modes)). |
| Default configuration | `config_default` v8.0: 40 countries, from 1 January 2018 to 1 July 2027. |
| Priors | `priors_default` v19.0. |
| Environmental suitability | Suitability series psi E (feature set v7.3), fitted to 19 November 2026 and predicted to 1 July 2027. |
| Data | Surveillance to the week ending 22 November 2026; the other sources are dated in the [Data vintage](#data-vintage) table. |
| Repositories | Code: [MOSAIC-pkg](https://github.com/InstituteforDiseaseModeling/MOSAIC-pkg). Processed data: [MOSAIC-data](https://github.com/InstituteforDiseaseModeling/MOSAIC-data). Documentation: [MOSAIC-docs](https://github.com/InstituteforDiseaseModeling/MOSAIC-docs). Calibrations, forecasts and vaccination scenarios made with MOSAIC are kept in private repositories (MOSAIC-results, MOSAIC-OCV, MOSAIC-Mozambique) and are not part of this site. |

## Release history {#release-history}

MOSAIC-pkg moved to the Institute for Disease Modeling's GitHub organisation in September 2024, and its version 0 releases prepared data and priors for the laser-cholera engine. The release notes of every version are in the package's [NEWS](https://github.com/InstituteforDiseaseModeling/MOSAIC-pkg/blob/v2.0.0/NEWS.md); Table \@ref(tab:release-history-table) lists the main steps.

Table: (\#tab:release-history-table) Release history of the MOSAIC R package.

| Release | Date | Changes |
|:-------------|:----------------|:-----------------------------------------------------------------|
| Talk | 14 November 2024 | The MOSAIC framework presented at the American Society of Tropical Medicine and Hygiene annual meeting, in the symposium *Infectious Disease Surveillance and Modeling in LMIC's: From Data Collection to Forecasting* ([slides](presentations/ASTMH_John_Giles_20241113.pdf)). |
| 0.67.0 to 0.70.0 | September 2026 | The transmission engine ported from laser-cholera to R; MOSAIC-pkg stops calling laser-cholera. |
| 0.96.0 to 0.99.x | September 2026 | Deaths are decided at onset from a time-varying reported case fatality ratio $\mu_{jt}$ with a hierarchical prior, which replaces the decomposed mortality hazard. |
| 0.100.0 to 0.100.1 | 30 September 2026 | Production-readiness review of the R engine and the calibration, and the default data objects rebuilt on its estimators. The last edition of this site before the final one described 0.100.1. |
| 0.101.0 to 0.103.0 | 1 to 3 October 2026 | Surveillance reconciliation; case dispersions from observed weeks; an optional weekly cases rule; observation-level predictive intervals; the model window starts on 1 January 2018 (`config_default` v7.0, `priors_default` v18.0); OCV doses split into first and second doses. |
| 1.0.0 | 6 October 2026 | First stable release, after review of the 28 national calibrations of the production suite; code identical to 0.103.0. |
| 1.1.0 | 7 October 2026 | Default data rebuilt on refreshed AI-mined surveillance (`config_default` v7.1, `priors_default` v18.1) and a retrained suitability series (psi D). |
| 1.2.0 to 1.2.1 | 9 to 12 October 2026 | The ensemble subset is optimised by default; rolling cross-validation can skip imputed days. |
| 1.3.0 | 13 October 2026 | The calibration rests on a declared coarsened posterior over every draw. |
| 1.4.0 | 21 October 2026 | A convergence status (green, yellow, red) answers whether there are enough simulations; the default ensemble is the best-fitting draws of the coarsened posterior; adaptive runs stop after two consecutive greens. |
| 1.5.0 to 1.5.1 | 21 to 22 October 2026 | Robust, resumable post-calibration; the calibration report is drawn from two versioned files (`calibration_diagnostics.json` and `metric_glossary.yml`). |
| 1.6.0 to 1.6.5 | November 2026 | Outbreak onset detection, used to anchor vaccination counterfactuals. |
| 1.7.0 | 26 November 2026 | Location names need not be country codes, so subnational models can be calibrated. |
| 1.8.0 | 28 November 2026 | The deterministic expected-value engine mode and the optional `beta_jt_multiplier`. |
| 1.9.0 to 1.9.1 | 3 to 11 December 2026 | The November 2026 data refresh: `config_default` v8.0, `priors_default` v19.0 and psi E, with observations to 30 November 2026; AI-mined series restricted to the 40 MOSAIC countries. |
| 2.0.0 | 13 December 2026 | Final release: fixes from a last review before the package is shelved (applied human transmission rate never below zero in the outputs, optional moment-matched initial conditions, sensitivity analysis on distinct draws, seeded suitability fits, failed-run handling), and 26 unused functions removed. The default configuration, priors and suitability series are those of 1.9.0. |

## Design evidence {#design-evidence}

The main design choices of the final model rest on the evidence below. Most of it was measured on earlier configurations of the model, so each item gives the release or date of the measurement; the package's NEWS holds the full record.

- **One engine, in R, checked against laser-cholera.** Releases 0.67.0 to 0.70.0 ported the transmission engine from laser-cholera to R for its memory use and start-up time, accepting that a simulation took about 1.7 times as long as in the Python engine. Later releases made the engine faster without changing a single draw, and a simulation of the default configuration (40 locations, 3,469 days) takes about one second. The port is checked draw for draw against simulations recorded from laser-cholera (`rng = "replay"`), a mode that keeps laser-cholera's forms where MOSAIC later changed the model (see [Engine modes](#engine-modes)).
- **Reporting thins onsets.** Since laser-cholera 0.14.0 ([issue #67](https://github.com/InstituteforDiseaseModeling/laser-cholera/issues/67)), used by MOSAIC-pkg from 0.41.0, the reporting rate applies to new symptomatic onsets. Applied to the symptomatic stock, as before, it counted each case on every day of illness and inflated reported cases by about the mean symptomatic period $\gamma_1^{-1}$, about ten days.
- **Overland departures.** Releases before 0.93.0 fitted the departure probabilities $\tau_i$ to air passenger volumes with a hierarchical Beta-Binomial model. Air traffic captures only a small part of cross-border movement in the region, and that fit gave departure probabilities about an order of magnitude lower than the overland evidence used since (the default from 0.100.0; see [Human mobility data](#human-mobility-data)).
- **A per-capita environmental dose.** Before 0.89.0 the dose response compared the absolute reservoir $W_{jt}$ with the half-saturation constant $\kappa$. That pinned the response at 1 (0.9994 from a single symptomatic person, and above 0.99 on 95.7% of location-days), so $\kappa$, the shedding rates and the decay parameters were flat directions whose posteriors returned their priors. Release 0.89.0 divided the reservoir by the population and fixed $\kappa$ at $10^6$. The response still saturates over much of the shedding prior (see [Known limitations](#known-limitations)).
- **First and second doses on their own dates.** Up to 0.102.0 (`config_default` v6.2) every OCV dose was a first dose, which counted a two-dose campaign as two rounds of first doses (about twice the distinct people immunised), and every delivery of a request was released from the request's first delivery date, which placed later deliveries (typically second rounds and the later campaigns of preventive programmes) months to years early. Since 0.103.0 the doses are split into first and second doses by campaign round, and each delivery is released on its own date (see [Vaccinations](#vaccinations)).
- **Three suitability series.** Three fits of the suitability model have been shipped: psi C3 (fitted to 17 September 2026; `config_default` v7.0, releases 0.103.0 and 1.0.0), psi D (1.1.0, v7.1) and psi E (1.9.0, v8.0, unchanged in 2.0.0). psi E agrees with psi D at a median per-location correlation of 0.959 from January 2023 to September 2026, and of 0.626 over the forecast months to April 2027. The training panel, ENSO input, scripts and checksums of each fit are kept in MOSAIC-data (`processed/psi_provenance/`). The evidence on the bias correction of the suitability series, measured on the cross-validation windows of psi C3, is given with the model (see [Modeling environmental suitability](#modeling-environmental-suitability)).
- **Calibration.** The evidence for the design of the calibration is given with each method in the [Model calibration](#model-calibration-1) chapter: the weekly cases rule ([Weekly scoring of cases](#weekly-scoring-of-cases)), the coarsened posterior and its $\alpha = 10$ ([The coarsened posterior](#the-coarsened-posterior)), the best-fit ensemble ([The best-fit ensemble](#the-best-fit-ensemble)) and the convergence status with its two-greens stopping rule ([Design evidence for the status](#convergence-evidence)). Most of it was measured on the 28 national calibrations and the national forecast cross-validation of October 2026, before the November 2026 data refresh. The full replay of the convergence status is in the package's convergence specification ([SPEC_CONVERGENCE.md](https://github.com/InstituteforDiseaseModeling/MOSAIC-pkg/blob/v2.0.0/dev/specs/SPEC_CONVERGENCE.md)).

## Known limitations {#known-limitations}

The final model has the following known limitations. Each is described where it arises in the other chapters; most could be removed only by a new release, a rebuild of the default data objects or new data.

### Engine and transmission

- **The mean-field engine mode is biased upward at low counts.** `rng = "expected"` runs the mean-field model, not the mean of stochastic runs. It cannot go extinct, so a location whose infectious count falls to a fraction of a person keeps it and regrows when transmission rises, and a seed that would die out in a stochastic run always grows. On `config_default` v8.0 it gives 143,553 reported cases against a mean of 1,772 over 100 stochastic runs (81 times; 1,768 times in South Sudan), and it exceeds the stochastic mean in every location. It agrees with stochastic runs only where counts stay large (see [Engine modes](#engine-modes)).
- **Environmental transmission saturates over much of the shedding prior.** At the default shedding rate ($\zeta_1 = 3.29 \times 10^8$) the environmental dose response is half-saturated at a symptomatic prevalence of 0.003% to 0.2% across location-days (median 0.05%); at the median of the $\zeta_1$ prior ($1.4 \times 10^{11}$) that prevalence is about 400 times lower, so the response is saturated through most outbreaks. $\kappa$, $\zeta_1$, $\zeta_2$ and the decay parameters are then weakly identified. In the calibrations checked after release 0.89.0 (Mozambique, the Democratic Republic of the Congo and Ethiopia), environmental transmission carried 99.4% to 99.9% of infections.
- **The seasonal term can switch off human transmission.** $1 + f(t)$ falls below zero somewhere in the year in 32% of prior draws averaged over the 40 locations (none in six locations, 72% in Gabon). The engine clamps a negative human force of infection to zero, so such a draw has no human-to-human transmission in part of the low season. The seasonal clock is not reset at each new year, so the envelope runs one day ahead of the calendar from 31 December 2020 and two days ahead from 31 December 2024.
- **A direct simulation of the default configuration uses the uncalibrated suitability.** The suitability calibration $\psi^{\ast}_{jt}$ is applied when parameters are sampled; the engine reads `psi_jt` as given, so `run_simulation(config_default)` uses the uncalibrated series (see [Modeling environmental suitability](#modeling-environmental-suitability)).
- **Reproduction numbers.** The formulas for $R_{0,j}$ and $R_{jt}^{\mathrm{mech}}$ are a reference case with force-of-infection exponents $\alpha_1 = \alpha_2 = 1$, while the default configuration uses $\alpha_1 = 0.27$ and $\alpha_2 = 0.5$; MOSAIC does not compute them. The Cori estimate $R_{jt}^{\mathrm{cori}}$ reads transmission from local incidence, so infections caused by visitors are credited to local infectiousness, and the $\alpha_1$ exponent makes its human-route value depend on prevalence.
- **One proportion symptomatic.** $\sigma$ takes the same value in every location.
- **Subsets keep the departure probabilities of the full set.** The default $\tau_i$ are scaled to each country's share of emigrants living in the other 39 countries and are not rescaled for a subset of locations, so a subset routes that whole share among the locations it includes (see [Location sets](#location-sets)).

### Environmental suitability

- **Suitability is often at its floor.** The shipped series $\psi_{jt}$ sits at the suitability model's floor of 0.01, or in a corrected country at the value its map gives the floor, on 34% of location-days, and it is exactly 0.01 on 23% of them. It is 0.01 on every day in Burkina Faso and Senegal, so environmental transmission there has no timing, and it is at the floor on more than 80% of days in Guinea, Guinea-Bissau, Mauritania, the Gambia and Mali.
- **Suitability is a weak signal out of sample.** On the cross-validation windows of psi C3, a regression of the observed target on the uncorrected network output had a median slope of 0.34 across 26 countries, against 1.15 in sample: out of sample the series swings more than the outbreaks it predicts.
- **The forecast months extrapolate.** The last 32 weeks of the series are driven by NMME forecasts of the ENSO indices and by a climate-model run (MRI-AGCM3-2-S) rather than a weather forecast, and the El Niño of 2026 keeps Niño3.4 above the highest value of the training record for the first six forecast weeks.
- **The suitability fit cannot be reproduced exactly.** Before MOSAIC-pkg 2.0.0 the suitability model's random seeds did not reach Keras, so psi E cannot be refitted bit for bit; a refit with different seeds agrees with it at a median per-country correlation of 0.945 from 2023 to mid-2027, the noise floor of the fit.
- **The published ENSO file differs from the one psi E used.** The weekly ENSO file in MOSAIC-data keeps the Bureau of Meteorology's relative indices for November 2026, which are not on NOAA's scale (Niño4 0.64 rather than 2.19, and Niño3 4.26 rather than 3.62); psi E was fitted on a corrected copy kept with its provenance (`processed/psi_provenance/v1.9.0_E/`). A refit from the published file would bring the artefact back.

### Vaccination

- **Vaccination is all or nothing at delivery.** Vaccine effectiveness is applied when a dose is delivered, so a person in $V_1$ or $V_2$ is fully protected until waning returns them to $S$, and first doses go to every source compartment, the infected included. People whose dose was ineffective stay where they are and can be dosed again, because the model keeps no dose history. Second doses are capped at the $V_1$ stock, which admits 86% to 100% of each country's second doses of 2018--2022.
- **The initial vaccinated compartments are approximate.** Countries without doses before 1 January 2018 keep weakly informative template priors, which place about 8 million people in $V_1$ and $V_2$ for whom the campaign log has no doses (4.1 million in $V_1$ and 4.05 million in $V_2$).
- **The ICG record stops in December 2024.** Shipments approved after the ICG decisions of 16 December 2024 come from the GTFCC log alone.
- **Vaccination coverage figures use 2023 populations.** The coverage proportions shown in the vaccination figures divide cumulative doses by 2023 populations from a demographics file that no package function writes. They do not enter the model, which uses daily dose counts.

### Surveillance data and initial conditions

- **The early years are partly imputed.** Of the 2018--2022 country-weeks with a case count, 30% are imputed (18% inferred zeros and 13% totals spread along a seasonal template), against 17% from 2023; the surveillance deaths of 2018--2022 are 0.74 of WHO's annual totals (Cameroon 0.29, Kenya 0.16, Zimbabwe 0.49), and about three in five of the Johns Hopkins weeks we keep have no death count. The WHO weekly series covers 26 of the 40 countries.
- **The Uganda line list is misdated.** The supplementary line list of the Nakivale outbreak of November 2021 is read with month-first dates, so 12 of its cases fall in April 2020 and 25 in August 2021, and the weeks between the first and last onsets are filled with observed zeros, which displace imputed weeks of the AI pipeline. Uganda's 2020 calibration target holds 442 reported cases, against WHO's annual total of 1,521.
- **Initial infections predate the final estimator.** The shipped priors (`priors_default` v19.0) were built before MOSAIC-pkg 2.0.0 changed the initial-infection estimator to count the onsets that join $I$ on the start date. At the prior centres the final estimator gives an initial $I$ about 1.23 times larger ($E$ is unchanged); the priors were not rebuilt (see [Initial conditions](#initial-conditions)).

### Other inputs

- **Mobility rests on 2017 air traffic and partial overland evidence.** Air traffic is OAG data for 2017 only, and the overland matrix is raked with 2017 populations; the overland departure evidence is a set of floors (recorded crossings only) for 26 of the 40 countries, and the other 14 take their median.
- **The WASH index is dated and its correlation optimistic.** The WASH measures cover 2010--2016, Botswana and Eritrea are imputed, and the weights of the index were chosen to maximise its correlation with incidence in the same countries, so its $r = -0.33$ overstates how well it would predict elsewhere.

### Calibration and forecasting

- **The parameter posterior is its best-fitting part.** Posterior summaries are taken over the best-fit ensemble, about 38% of the coarsened posterior's mass, so their intervals can be narrower than the full posterior's; staged calibration inherits that narrowing and uses the same surveillance twice (see [Staged calibration](#staged-calibration)).
- **$\alpha$ is shared by all locations.** In a calibration of $J$ locations the posterior trusts the likelihood with $\alpha$ effective observations in all, about $\alpha / J$ per location; whether $\alpha$ should scale with $J$ was not settled.
- **The weekly cases rule fits worse.** The weekly scoring of cases is better founded than the daily rule but gave worse fits, for reasons we did not establish (see [Weekly scoring of cases](#weekly-scoring-of-cases)).
- **Forecast intervals are too narrow out of sample.** In the national forecast cross-validation the 95% intervals covered about 85% of the scored days, while in sample the predictive intervals over-cover.
- **The forecast cross-validation is a hindcast of an earlier calibration.** It uses realised covariates, priors built from the whole record (quiet-start seeding included) and revised WHO totals, and the suitability refit at each origin is free of leakage only with `feature_set = "v7.4"`. Its results were obtained in October 2026 with the calibration settings of that time, not with the final defaults (see [Model forecasting](#model-forecasting)).
- **Some calibrations converge slowly.** Pareto $\hat k$ falls slowly for some models: Côte d'Ivoire would need about 800,000 simulations, beyond the 150,000 cap, to bring it below 0.5.

### Data pipeline

- **A data refresh does not rebuild the blended mobility fit.** `update_mosaic_data()` refits only the air-traffic mobility model, while the default configuration uses the blend of the overland and air models, which has to be rebuilt by hand (`est_mobility(od_source = "blend")`).
