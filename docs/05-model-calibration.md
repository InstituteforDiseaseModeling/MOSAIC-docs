# Model calibration {#model-calibration-1}

## Bayesian Likelihood Approach {#bayesian-likelihood-approach}

The MOSAIC framework employs Bayesian inference to calibrate its spatial transmission model. As in many other algorithms that use Bayesian inference, the model systematically estimates parameters based on their ability to recreate the observed data, which is measured through a *likelihood function*. One major assumption of the Bayesian method is that all model parameters---and most importantly, the link between model and data---have a known probability distribution (e.g. Normal, Poisson, Uniform). Therefore, all parameters in the MOSAIC framework have a prior distribution (before model calibration) that is highly informed by other data sources and meta-analyses (see the [Model Description](#model-description) page).

To calibrate the MOSAIC model to observed cholera surveillance data, the algorithm updates prior beliefs about the model parameters through the likelihood function $\mathcal{L}(\boldsymbol{\Theta}) = P(\text{data}\mid\boldsymbol{\Theta})$, the probability of the observed data under the model with parameter vector $\boldsymbol{\Theta}$. This parameter vector includes all quantities required for a single iteration of the model, which includes transmission rates, mobility parameters, and seasonal forcing coefficients for example (see the [Table of Model Parameters](#table-of-model-parameters)).
\begin{equation}
\boldsymbol{\Theta} = \{\, \beta,\, \gamma,\, \omega,\, a_1,\, a_2,\, b_1,\, b_2,\, \dots \, \}
(\#eq:theta)
\end{equation}
During model calibration, we sample the large parameter space of $\boldsymbol{\Theta}$ with a brute‑force random sampling algorithm (more details below) and score every draw by its log-likelihood; the highest-scoring draw is
\begin{equation}
\hat{\boldsymbol{\Theta}} = \underset{\boldsymbol{\Theta}}{\arg\max}\big[\log \mathcal{L}(\boldsymbol{\Theta})\big].
(\#eq:general-likelihood)
\end{equation}

[Bayes' theorem](https://en.wikipedia.org/wiki/Bayes%27_theorem) links the likelihood to the posterior distribution of $\boldsymbol{\Theta}$:
\begin{equation}
P(\boldsymbol{\Theta}\mid\text{data})
=
\frac{P(\text{data}\mid\boldsymbol{\Theta})\,P(\boldsymbol{\Theta})}{P(\text{data})}.
(\#eq:bayes-1)
\end{equation}
The evidence $P(\text{data})$ does not depend on the model parameters, so it is a constant. The prior $P(\boldsymbol{\Theta})$ is informative, not constant, but every draw is sampled from it, so it enters through the sampling rather than through the weights: for a draw $\boldsymbol{\Theta}^{(i)}$ taken from the prior, the importance weight that turns the set of draws into a sample from the posterior is proportional to its likelihood,
\begin{equation}
w_i \;\propto\; \frac{P(\boldsymbol{\Theta}^{(i)}\mid\text{data})}{P(\boldsymbol{\Theta}^{(i)})} \;\propto\; P(\text{data}\mid\boldsymbol{\Theta}^{(i)}).
(\#eq:bayes-2)
\end{equation}
Ranking draws from the prior by their likelihood therefore ranks them by posterior support. How the weights are actually assigned, and how far they depart from these exact importance weights, is described in [Estimating the Posterior Distribution of Model Parameters](#estimating-the-posterior-distribution-of-model-parameters). The likelihood itself is built from the probability density functions $f(y\mid\hat{y})$ as described below.




## Total Log-likelihood for Cases and Deaths {#total-log-likelihood-for-cases-and-deaths}

Because every draw is weighted by $P(\text{data}\mid\boldsymbol{\Theta})$, we constructed the likelihood function with
the appropriate distribution for each of the observed data types using common notation for a probability density function $f(y\mid\hat{y})$. The MOSAIC framework is a spatial model, so we also included the $J$ spatial locations and $T$ time points in the full
likelihood, which gives the product over both indices:

\begin{equation}
P\left(\text{data}\mid\boldsymbol{\Theta}\right)
\;=\;
\prod_{j=1}^{J}
\;\prod_{t=1}^{T}
f\!\left(
y_{jt}\;
\bigl|\;
\hat{y}_{jt}\!\left(\boldsymbol{\Theta}\right)
\right),
(\#eq:total-log-likelihood-1)
\end{equation}

where $y_{jt}$ is the observed count (cases, deaths, etc.) for location $j$ at
time $t$, and $\hat{y}_{jt}(\boldsymbol{\Theta})$ is the corresponding model-generated
mean (written $C_{j,t}^{\text{est}}$ for cases below).  Substituting $f(\cdot)$ with the appropriate probability distribution
(Poisson, Negative Binomial, etc.) yields the explicit likelihood function used in
calibration. The model runs on a daily time step, and the surveillance it is fitted to is weekly: each reported weekly total is spread over the seven days of its reporting week (see [Surveillance reconciliation](#surveillance-reconciliation) on the Data page). By default the cases are scored one day at a time, at a dispersion estimated from weekly totals, and the deaths on reporting-week totals; an alternative rule scores the cases on reporting-week totals as well (see [Weekly scoring of cases](#weekly-scoring-of-cases) below).

The total log-likelihood combines contributions from observed cases and deaths across locations and time points. This combined likelihood function quantifies the probability of the observed epidemiological data given the model parameters $\boldsymbol{\Theta}$.
\begin{equation}
\log \mathcal{L}(\boldsymbol{\Theta}) =
\sum_{j=1}^{J} w_{j} \left[
w_{\text{cases}} \sum_{t=1}^{T} w_{t}\,\log P\left(C_{j,t}^{\text{obs}} \mid C_{j,t}^{\text{est}}(\boldsymbol{\Theta}), k_{\text{cases},j}\right)
+ w_{\text{deaths}}\,\log \mathcal{L}^{\text{deaths}}_{j}(\boldsymbol{\Theta})
\right]
(\#eq:total-log-likelihood-2)
\end{equation}

Where, $C_{j,t}^{\text{obs}}$ is the number of cases observed at location $j$ on day $t$, $C_{j,t}^{\text{est}}(\boldsymbol{\Theta})$ is the simulated number of reported cases on that day, and $\log \mathcal{L}^{\text{deaths}}_{j}$ is the log-likelihood of the deaths observed at location $j$. The cases sum runs over the days of the scored window that carry an observation. The scored window begins after a burn-in of 30 days, which keeps the transient of the initial conditions out of the score, and either outcome can be scored from a later date where its early surveillance is unreliable. Each term is weighted three times, by a location weight $w_j$, a time weight $w_t$ and an outcome weight $w_{\text{cases}}$ or $w_{\text{deaths}}$, so that the contributions reflect the reliability of the data across space, time and outcome. Where the surveillance carries confidence weights for individual observations, they multiply $w_t$ in the cases term and are rescaled so that they redistribute, but do not change, the total weight of the location.

The deaths term is not a sum of independent weekly densities. It is the marginal likelihood of the weekly observed deaths with the reported case fatality ratio integrated out for each simulated path, as defined in the [Case fatality rate](#case-fatality-rate) section of the model description: a weekly quasi-Poisson score with a dispersion for each location, and a Laplace approximation over a location offset and one deviation per calendar year. Deaths are scored on these weekly totals whichever rule scores the cases.

| Parameter                                   | Description                                                          |
| ------------------------------------------- | -------------------------------------------------------------------- |
| $J$                                         | Number of locations                                                  |
| $T$                                         | Number of time points (days)                                         |
| $C_{j,t}^{\text{obs}}$                      | Observed cases at location $j$ on day $t$                            |
| $C_{j,t}^{\text{est}}(\boldsymbol{\Theta})$ | Model-estimated mean cases at location $j$ on day $t$                |
| $\log \mathcal{L}^{\text{deaths}}_{j}(\boldsymbol{\Theta})$ | Integrated deaths log-likelihood at location $j$ (reported CFR integrated out; see the model description) |
| $w_j$                                       | Location weight, derived by default from the amount of surveillance at location $j$ (between 0.05 and 1) |
| $w_t$                                       | Time-specific weights (typically uniform, $w_t=1$)                   |
| $w_{\text{cases}}$                          | Relative weight for cases                                            |
| $w_{\text{deaths}}$                         | Relative weight for deaths                                           |
| $k_{\text{cases}, j}$                       | Negative Binomial dispersion of weekly cases at location $j$, applied to each daily cell by default |

Optional terms for the shape of the epidemic curve (the timing and magnitude of its peaks, its cumulative progression and the weighted interval score) can be added inside the bracket of Equation \@ref(eq:total-log-likelihood-2), each split between cases and deaths by the outcome weights. They are off by default.

### Weekly scoring of cases {#weekly-scoring-of-cases}

Under the alternative weekly rule the cases are scored on reporting-week totals instead of daily cells, and the cases sum of Equation \@ref(eq:total-log-likelihood-2) becomes
\begin{equation}
w_{\text{cases}} \sum_{w} \bar{w}_{jw}\,\log P\left(C_{jw}^{\text{obs}} \mid C_{jw}^{\text{est}}(\boldsymbol{\Theta}), k_{\text{cases},j}\right).
(\#eq:weekly-cases)
\end{equation}
Where, $C_{jw}^{\text{obs}} = \sum_{t \in w} C_{j,t}^{\text{obs}}$ is the number of cases observed at location $j$ in reporting week $w$ (a Monday-to-Sunday block, so that the daily cases of each complete week sum to the reported weekly total), $C_{jw}^{\text{est}}(\boldsymbol{\Theta})$ is the same sum of the simulated daily reported cases, and $\bar{w}_{jw}$ is the mean over the week's days of the time weight multiplied by the confidence weight, rescaled so that the confidence weights do not change the total weight of the location. A week is scored only when all seven of its days lie inside the scored window and carry an observation, and the cases term of a location counts only when it has at least three scored weeks. These are also the weeks on which $k_{\text{cases},j}$ is estimated and the posterior predictive intervals are drawn, whichever rule scores the cases.

The weekly rule removes an over-count in the daily cells. A weekly total spread over seven days carries no information within the week, yet the daily rule scores each of its days as a separate Negative Binomial cell at the weekly dispersion $k_{\text{cases},j}$. For a week with predicted total $\hat{y}_{jw}$, this counts the week's information about the epidemic level $7(k_{\text{cases},j} + \hat{y}_{jw})/(7k_{\text{cases},j} + \hat{y}_{jw})$ times: once in the Poisson limit, but a median of 5.4 times across the national calibrations on which we measured it. Removing the over-count does not, however, improve the fit to the cases. In a pre-registered comparison we calibrated Kenya, Zambia, Cameroon and Ghana under both rules (30,000 simulations per country and rule, with the same data, dispersions and seeds), and weekly scoring did worse on both measures of the cases fit, each pooled over the four countries: the geometric mean ratio of the weighted interval score under weekly to daily scoring was 1.068, and the median absolute log bias ratio was 0.254 under weekly against 0.187 under daily scoring. We therefore keep daily cells as the default and offer the weekly rule as an option; why the better-founded rule fits worse is not resolved. Note that because the weekly cases term does not over-count, it varies several times less across draws (a median of 4.8 times on the same calibrations), so under the weekly rule the deaths term, which is weekly under either rule, weighs correspondingly more in ranking the draws.




## Distributional Assumptions for Likelihood Components {#distributional-assumptions-for-likelihood-components}

For each location $j$ and scored cell (a day, or a reporting week under the weekly rule) the cases density $f\!\left(y_{jt}\mid\hat{y}_{jt}\left(\boldsymbol{\Theta}\right)\right)$ in Equation
\@ref(eq:total-log-likelihood-1) is a *Negative Binomial* with a location-specific dispersion parameter $k_j$ (the $k_{\text{cases},j}$ of Equation \@ref(eq:total-log-likelihood-2)), which reduces to the *Poisson* density when $k_j = \infty$. In the cases term, $y_{jt}$ and $\hat{y}_{jt}$ below stand for a day's observed and predicted cases, $C_{j,t}^{\text{obs}}$ and $C_{j,t}^{\text{est}}$, or, under the weekly rule of Equation \@ref(eq:weekly-cases), for a week's totals $C_{jw}^{\text{obs}}$ and $C_{jw}^{\text{est}}$.

### Negative Binomial density {#negative-binomial-density}
\begin{equation}
\log P_{\text{NB}}\!\left(y_{jt}\mid\hat{y}_{jt},k_j\right)
\,=\,
\log\Gamma(y_{jt}+k_j)-\log\Gamma(k_j)-\log\Gamma(y_{jt}+1)
+k_j\log\!\left[\tfrac{k_j}{k_j+\hat{y}_{jt}}\right]
+y_{jt}\log\!\left[\tfrac{\hat{y}_{jt}}{k_j+\hat{y}_{jt}}\right]
(\#eq:negbin)
\end{equation}
so that $\mathrm{Var}(y_{jt})=\hat{y}_{jt}+\hat{y}_{jt}^2/k_j$. Every cell is scored with the predicted mean floored at $\max\!\left(10^{-4},\ 0.02\,\bar{y}_{j}\right)$, where $\bar{y}_{j}$ is the mean observed count of location $j$ over its scored cells, so a cell with observed cases and a zero prediction costs a bounded amount scaled to the data.

The dispersion $k_j$ is a property of the observation process, so we estimate it once per calibration from the observed cases alone, not from the mismatch between model and observations, on the complete reporting weeks of the scored window. For each location we model the weekly totals with a spline trend plus seasonal harmonics, following the Farrington and Noufaily convention of the R package [*surveillance*](https://cran.r-project.org/package=surveillance), and estimate $k_j$ by conditional maximum likelihood, honouring the confidence weights of the observations. The estimate is therefore a dispersion of weekly totals, which the default daily rule applies unchanged to every daily cell. Seven independent daily cells at $k_j$ imply, for a week with predicted total $\hat{y}_{jw}$, a weekly variance of about $\hat{y}_{jw}+\hat{y}_{jw}^2/(7k_j)$, smaller than the $\hat{y}_{jw}+\hat{y}_{jw}^2/k_j$ that the estimate describes: this is the over-count described under [Weekly scoring of cases](#weekly-scoring-of-cases).

Only observed weeks enter the fit. A reconstructed week (part of a multi-week report spread over the weeks it covers) or an imputed one (an annual or other multi-week total spread over weeks by a seasonal template) has a synthetic shape that reads as low noise and would inflate $k_j$ (see the trust tiers of [Surveillance reconciliation](#surveillance-reconciliation)). Such weeks are left out of the fit of $k_j$ but are still scored by the likelihood, at their confidence weights. A location whose scored weeks number fewer than 20, hold fewer than 15 cases or include fewer than 5 non-zero weeks takes the Poisson limit.

A location can still lack a usable estimate of its own: when the fit fails, when it has enough weeks but too few observed ones, or when the fit collapses to the lower bound $k = 0.1$. A fit collapses when a bursty series or a reporting dump defeats the smooth mean, so that the count after a run of zero weeks is explained by unbounded overdispersion rather than by the reporting process; at the bound the estimate is censored rather than measured. Such a location takes a cross-country *panel trend*: a regression of $\log k$ on the logarithm of the mean weekly cases across the locations of the default configuration whose own estimates are clear of the lower bound, evaluated at the location's mean weekly count. In the national calibrations of November 2026, eight of the 28 countries took the panel trend, seven because their own fits collapsed and South Africa because it has too few observed weeks. The locations with usable estimates of their own are then shrunk toward the run's own cross-location mean-dispersion trend in the style of [Love, Huber & Anders 2014](https://doi.org/10.1186/s13059-014-0550-8), each weighted by its precision. All-zero and otherwise uninformative series, and dispersion estimates that run to the Poisson boundary, resolve to $k_j = \infty$, i.e. the Poisson density
\begin{equation}
\log P_{\text{Pois}}\!\left(y_{jt}\mid\hat{y}_{jt}\right)
\,=\;
y_{jt}\log\hat{y}_{jt}-\hat{y}_{jt}-\log(y_{jt}!).
(\#eq:poisson)
\end{equation}

The weighting scheme
$w_j,\,w_t,\,w_{\text{cases}},\,w_{\text{deaths}}$ (introduced in
Equation \@ref(eq:total-log-likelihood-2)) controls the relative influence
of each location, time step, and outcome on the overall fit. By default the outcome weights are 1, the time weights are uniform, and the location weights are derived from the data. The signal of a location is its confidence-weighted count of positive observations of cases and deaths, and its weight rises linearly in $\log(1 + \text{signal})$ from 0.05, for a location without a single positive observation, to 1 for a location whose signal reaches the median signal of the locations that have any. A location with little surveillance therefore counts less in a multi-location likelihood, while every location at or above the median counts fully. The location weights are uniform in a single-location calibration.




## Algorithm for Parameter Estimation {#algorithm-for-parameter-estimation}

The MOSAIC calibration relies on a *brute-force random sampling* (BFRS) workflow with importance-sampling for estimating posterior parameter distributions. The BFRS approach is deliberately simple, fully parallelisable, and maps directly onto the informative priors which have been painstakingly estimated a priori (see the [Model Description](#model-description) page).

Unlike [Markov-Chain Monte Carlo](https://en.wikipedia.org/wiki/Markov_chain_Monte_Carlo) (MCMC) sampling methods, the BFRS workflow generates independent parameter draws, so there is no need for chain-based convergence diagnostics, burn-in, or autocorrelation checks, and simulations can be distributed across hundreds of CPUs. The trade-off is efficiency: for a fixed computational budget MCMC can concentrate samples in the highest-posterior region, whereas BFRS spends many draws in moderately likely parts of the space. Although this wastes some compute, the penalty is acceptable because the model simulates each parameter draw $\boldsymbol{\Theta}^{(i)}$ in roughly a second for the full 40-location configuration, and the draws are embarrassingly parallel.

Relative to [Latin-hypercube](https://en.wikipedia.org/wiki/Latin_hypercube_sampling#:~:text=Thus%2C%20orthogonal%20sampling%20ensures%20that,of%20random%20numbers%20without%20any) or [Sobol sequence](https://en.wikipedia.org/wiki/Sobol_sequence) sampling designs, which are also intended to do broad surveys of the parameter space, BFRS keeps the exact prior shape, can be extended at any time by simply adding more draws, and feeds directly into likelihood weighting without extra transformations. In combination with the speed of the simulation, these features make Bayesian calibration in MOSAIC both fast and easily reproducible.

Every draw comes from the prior $P(\boldsymbol{\Theta})$, so the only open question during a calibration is how many draws to run. By default the draws are run in batches. After each batch we weight every draw so far by [the coarsened posterior](#the-coarsened-posterior), select [the best-fit ensemble](#the-best-fit-ensemble) and assess the convergence status described under [Model convergence](#model-convergence). The run stops when the sampling checks of that status are green at two consecutive checks, after at least 5,000 valid draws, or when a budget of 150,000 simulations is spent; after the first few batches, the size of each batch is projected from the number of draws needed (see [Adaptive and fixed-budget runs](#adaptive-and-fixed-budget-runs)). A fixed number of draws can be run instead, in which case the same status is assessed once, at the end. The settings of both modes are documented with [`run_MOSAIC()`](https://docs.idmod.org/MOSAIC-pkg/reference/run_MOSAIC.html) in the package reference.

A calibration proceeds in four steps, from prior draws, through model simulation and likelihood evaluation, to the posterior and its predictive representations:

1. *Sampling.* We draw independent parameter vectors $\boldsymbol{\Theta}^{(i)} \sim P(\boldsymbol{\Theta})$ with predetermined random seeds (draw $i$ is sampled with seed $i$), so that the calibration can be rerun and audited exactly.
2. *Simulation.* The transitions between most model compartments are stochastic, so each draw $\boldsymbol{\Theta}^{(i)}$ is simulated $n_{\text{iter}}$ times (3 by default), each iteration with its own seed derived from $i$.
3. *Scoring.* Each simulation is scored by the total log-likelihood of Equation \@ref(eq:total-log-likelihood-2), and the $n_{\text{iter}}$ values of a draw are combined into $\log\mathcal{L}(\boldsymbol{\Theta}^{(i)})$ by their log-mean-exp, the log of the likelihood averaged over the stochastic iterations. A simulation that fails is left out of the average, while one with zero likelihood stays in it, so that failing is never rewarded. A draw with a finite log-likelihood is a *valid draw*; a draw none of whose simulations succeeds takes no weight.
4. *Summaries.* From the scored draws we compute the posterior distribution of each parameter (see [Posterior summaries](#posterior-summaries)) and two predictive representations of the model, the ensemble and the medoid.

The *ensemble* is the default representation for probabilistic forecasts. Each of its members, the best-fitting draws defined under [The best-fit ensemble](#the-best-fit-ensemble), is simulated $n_{\text{iter}}^{\text{ens}}$ times (10 by default), and the trajectories are combined by the members' weights into a posterior predictive ensemble. Its central line is the weighted median for cases and the weighted mean for deaths: the median is the typical trajectory and is robust to a few explosive members, while the mean is the expected count, which, unlike the median, does not collapse to zero on most days of a sparse deaths series. Each member's deaths are redrawn from the posterior of the reported case fatality ratio given that member's simulated path (see the [Case fatality rate](#case-fatality-rate) section), and the intervals of the ensemble include observation noise (see [Posterior predictive intervals](#posterior-predictive-intervals) below). No further calibration simulations are run for this step.

The *medoid* is a single parameter vector for scenario analysis: the ensemble member whose median cases trajectory is closest, in mean absolute error of $\log(1 + \text{cases})$, to the ensemble's central cases trajectory, so that the representative tracks the reported curve. The distance is pooled over every location and every day from the start of the scored window to the end of the simulation. The forecast days after the last observation are included on purpose: the distance compares two model trajectories rather than a model with data, and the medoid has to stand for the ensemble over the whole horizon on which it is used, including scenario projections beyond the data. The medoid is simulated $n_{\text{iter}}^{\text{best}}$ times (100 by default), so its intervals are directly comparable with those of the ensemble. Both representations report $R^2$ and the bias ratio of their central line against the observations of the scored window. An optional subset optimisation, off by default, replaces the members by the subset of the top-ranked members whose ensemble best fits the data; it is off by default because it re-selects the members on the data used for calibration.

### Posterior predictive intervals {#posterior-predictive-intervals}

The member trajectories of the ensemble are draws of the transmission model: they carry its process noise, including the binomial stages of the reporting process, but not the observation noise that the likelihood assumes when it scores those trajectories against surveillance. Intervals built from them alone are therefore too narrow for the observed counts. For every member trajectory we therefore draw an observation from a weekly observation model at the dispersions the likelihood scored with, so that the intervals of the ensemble and of the medoid are posterior predictive intervals for the *observed* counts. For cases, each reporting-week total is drawn from a Negative Binomial around the member's weekly total with dispersion $k_{\text{cases},j}$ (a Poisson when $k_{\text{cases},j} = \infty$), and the drawn total is apportioned to the days of the week in proportion to the member's daily cases, keeping the weekly total exactly. Under the default daily rule these intervals are wider than the likelihood implies, because the draw keeps the variance $\hat{y}_{jw}+\hat{y}_{jw}^2/k_{\text{cases},j}$ of the weekly totals on which the dispersion is estimated rather than the smaller weekly variance of seven independent daily cells. For deaths, each reporting-week total is drawn with mean equal to the member's expected reported deaths and variance $\varphi_j$ times that mean, the quasi-Poisson dispersion of the integrated deaths likelihood (see the [Case fatality rate](#case-fatality-rate) section).

The central lines stay at the level of the transmission model, computed from the member trajectories before observation noise. The observation noise preserves the mean of each member, so the weighted mean of the member trajectories is already the exact predictive mean, whereas a weighted median of the observation-level draws would collapse toward zero wherever $k_{\text{cases},j}$ is small. The median of the observation-level draws is reported alongside, for interval scores such as the weighted interval score that pair a median with the intervals. Where the reporting dispersion is small ($k_{\text{cases},j}$ well below 1), the predictive distribution of the observations is strongly skewed toward zero, and the central line can lie above the 50% interval on many days. On the national calibrations on which we tested them, the observation-level intervals raised the median weekly coverage of the observed cases from 0.865 to 0.992 for the 95% interval and from 0.365 to 0.698 for the 50% interval, both above their nominal levels.




## Estimating the Posterior Distribution of Model Parameters {#estimating-the-posterior-distribution-of-model-parameters}

To transform the BFRS ensemble of samples from the parameter space and corresponding likelihood values
$\bigl\{\boldsymbol{\Theta}^{(i)},\,\log\mathcal{L}(\boldsymbol{\Theta}^{(i)})\bigr\}_{i=1}^{n_{\text{sim}}}$ into a posterior, we use Importance Sampling (IS), a well-known technique originally described by [Kahn & Marshall 1953](https://pubsonline.informs.org/doi/10.1287/opre.1.5.263) and reviewed in a more modern context by [Tokdar & Kass 2010](https://doi.org/10.1002/wics.56). Because the draws come from the prior, the importance weight of a draw is its (tempered) likelihood. The calibration does three things with the scored draws. First, it weights every valid draw by the *coarsened posterior*, whose learning rate is declared in advance. Second, it selects the *best-fit ensemble*: the best-fitting draws, taken until they hold a stated share of that posterior's effective sample size. Third, it computes the parameter posterior from those same members, so the parameter posterior and the predictions always rest on the same draws. That parameter posterior can in turn seed the priors of a further calibration ([Staged calibration](#staged-calibration)). Three earlier weighting schemes remain available as options and are described at the end of this section.

### The coarsened posterior {#the-coarsened-posterior}

Every draw with a finite log-likelihood is weighted by
\begin{equation}
\tilde w_i \;=\;
\frac{\exp\!\big\{\eta\,[\log\mathcal{L}(\boldsymbol{\Theta}^{(i)}) - \log\mathcal{L}_{\max}]\big\}}
     {\sum_{j}\exp\!\big\{\eta\,[\log\mathcal{L}(\boldsymbol{\Theta}^{(j)}) - \log\mathcal{L}_{\max}]\big\}},
\qquad
\eta \;=\; \frac{\alpha}{n_{\text{obs}}}.
(\#eq:coarsened-weights)
\end{equation}
Where, $\log\mathcal{L}_{\max}$ is the largest log-likelihood among the draws, $n_{\text{obs}}$ is the number of scored observation cells (the location-days with an observed count of cases or deaths inside the scored window of that outcome) and $\alpha$ is the coarsening strength (10 by default). Because the draws come from the prior, these weights are self-normalised importance weights for
$$
\pi_\eta(\boldsymbol{\Theta}) \;\propto\; P(\boldsymbol{\Theta})\,\mathcal{L}(\boldsymbol{\Theta})^{\eta},
$$
which is the generalised-Bayes (Gibbs) posterior of [Bissiri, Holmes & Walker 2016](https://doi.org/10.1111/rssb.12158) with the negative log-likelihood as loss and learning rate $\eta$, and the coarsened posterior of [Miller & Dunson 2019](https://doi.org/10.1080/01621459.2018.1469995) with $\alpha$ effective independent observations. $\eta$ is fixed before the weights are seen, so the posterior is declared, not tuned to the draws, and it is sample-coherent: the weight ratio of two draws, $e^{\eta(\log\mathcal{L}_i - \log\mathcal{L}_k)}$, does not depend on the other draws. A draw $1/\eta$ log-likelihood units below the best draw receives $1/e$ of its weight (Figure \@ref(fig:calibration-likelihood)).

The untempered posterior, $\eta = 1$, is not a usable target at MOSAIC's scale of data, whatever the fit. The log-likelihood of a draw is itself a Monte Carlo estimate, the daily cases cells count each weekly report several times, and the residuals stay correlated across weeks, so the effective number of independent observations is far smaller than the number of scored cells. On the 28 national calibrations of October 2026, the seed-to-seed standard deviation of a draw's log-likelihood at fixed parameters was 12--36 log units after averaging over five stochastic iterations, enough at $\eta = 1$ to collapse 50,000 draws of one identical parameter set onto a single draw. The integrated autocorrelation times of the residuals were 12--93 days, so the effective number of independent observations was tens to a few hundred rather than the $\sim$3,000 scored cells, and concentrating the weights harder made the in-sample predictions worse.

$\alpha$ is a modelling choice: the number of independent observations the likelihood is trusted with. With $\alpha = 10$ the 28 national calibrations (50,000 draws each) had a coarsened-posterior Kish ESS of 110--4,200 (7,400 for Burkina Faso, whose likelihood is nearly flat). Sharpening $\alpha$ buys no out-of-sample skill. We rebuilt the ensembles of the national forecast cross-validation (52 forecasts, each of one country from one origin; see [Model forecasting](#model-forecasting)) from their stored draws at larger $\alpha$. At $\alpha$ = 20 and 30 the median change in skill per forecast was at most 0.004 in either direction, below what 52 forecasts can resolve; at $\alpha = 50$ the skill fell in 32 of the 52; and at no $\alpha$ did the 95% forecast intervals, which covered 85--87% of the scored days, come closer to their nominal level. The draws needed for a given effective sample size meanwhile grow about 4.4-fold at $\alpha = 20$ and 63-fold at $\alpha = 50$. We therefore use $\alpha = 10$. Note that $n_{\text{obs}}$ is pooled over locations, so in a calibration of $J$ locations $\eta = \alpha / n_{\text{obs}}$ trusts the data of all locations together with $\alpha$ effective observations, about $\alpha / J$ per location; whether $\alpha$ should scale with $J$ is not settled.

### The best-fit ensemble {#the-best-fit-ensemble}

The predictions, the medoid and the parameter posterior are built from a modest set of *ensemble members*, the best-fitting draws of the coarsened posterior. We order the valid draws from best to worst, $\log\mathcal{L}_{(1)} \ge \log\mathcal{L}_{(2)} \ge \dots$, breaking ties by the lower simulation number, and take the smallest number of them, $q$, whose weights reach a stated share of the posterior ESS:
\begin{equation}
q \;=\; \min\left\{ n \,:\, \frac{\big(\sum_{k=1}^{n} \tilde w_{(k)}\big)^2}{\sum_{k=1}^{n} \tilde w_{(k)}^{2}} \;\ge\; r\,\text{ESS}_{\text{all}} \right\},
\qquad
\text{ESS}_{\text{all}} \;=\; \frac{1}{\sum_{i} \tilde w_{i}^{2}}.
(\#eq:bestfit-selection)
\end{equation}
Where, $\tilde w_{(k)}$ is the coarsened weight (Equation \@ref(eq:coarsened-weights)) of the $k$-th best draw, $\text{ESS}_{\text{all}}$ is the Kish ESS of the coarsened weights over every valid draw (Equation \@ref(eq:ess)), and $r$ is the required ratio of the two (0.2 by default). Because the draws are added in decreasing order of weight, adding a draw never lowers the ESS of the subset, so the first crossing is well defined and the full set of draws always reaches it. $q$ is then bounded to between 30 and 1,000 members. The members, $\mathcal{B} = \{(1), \dots, (q)\}$, carry their coarsened weights renormalised within the ensemble, $\tilde w_i / \sum_{k \in \mathcal{B}} \tilde w_k$, and their Kish ESS is the *ensemble ESS*, $\text{ESS}_{\text{best}}$, which equals $r\,\text{ESS}_{\text{all}}$ (up to the last draw added) unless a bound binds. The ensemble ESS target of 200 therefore corresponds to a posterior ESS target $\text{ESS}_{\text{all}}^{\text{target}}$ of $200/0.2 = 1{,}000$. The calibration report writes the members, their number and their ESS as $E$, $|E|$ and $\text{ESS}_E$; we write $\mathcal{B}$, $q$ and $\text{ESS}_{\text{best}}$ because $E$ is the Exposed compartment of the model.

The share of posterior weight held by the members states exactly how far the ensemble departs from the posterior. Writing $\pi_{\mathcal{B}}$ for the renormalised member weights,
\begin{equation}
p_{\mathcal{B}} \;=\; \sum_{i \in \mathcal{B}} \tilde w_i,
\qquad
D_{\text{KL}}\big(\pi_{\mathcal{B}} \,\|\, \pi_\eta\big) \;=\; \sum_{i \in \mathcal{B}} \frac{\tilde w_i}{p_{\mathcal{B}}} \log\frac{\tilde w_i / p_{\mathcal{B}}}{\tilde w_i} \;=\; -\log p_{\mathcal{B}} .
(\#eq:bestfit-mass)
\end{equation}
The ensemble is the coarsened posterior conditioned on the event that a draw is among the best $q$, an event of posterior probability $p_{\mathcal{B}}$, and its Kullback--Leibler divergence from the posterior is $-\log p_{\mathcal{B}}$. On the 27 fitted national calibrations of October 2026 $p_{\mathcal{B}}$ ranged from 0.36 to 0.44 with a median of about 0.38, so the ensemble keeps about the best-fitting 38% of the posterior mass, $-\log 0.38 \approx 0.97$ nats from the whole posterior. As draws accumulate both sides of the selection rule grow in proportion (see [Effective sample size](#effective-sample-size-ess)), so the log-likelihood cut $\log\mathcal{L}_{(q)}$ settles: the ensemble estimates a fixed target, the coarsened posterior restricted to log-likelihoods above that cut, rather than a set that shrinks as the run grows. Figure \@ref(fig:calibration-likelihood) shows the weights and the cut for the national calibration of Mozambique.

(ref:calibration-likelihood-cap) Log-likelihood of the 29,190 valid draws of a national calibration of Mozambique, ranked from best to worst. (A) All draws: about 38% of them, at the right, fit the data far worse than the rest. (B) The best 1,500 draws, relative to the best one. The dashed line lies $1/\eta$ below the best draw, where the coarsened weight of Equation \@ref(eq:coarsened-weights) falls to $1/e$ of the best draw's, and the 326 draws left of the dotted line (blue) are the best-fit ensemble of Equation \@ref(eq:bestfit-selection), which holds 38% of the posterior weight.

\begin{figure}

{\centering \includegraphics[width=0.9\linewidth]{figures/calibration_likelihood_MOZ} 

}

\caption{(ref:calibration-likelihood-cap)}(\#fig:calibration-likelihood)
\end{figure}

We use the best-fitting part of the posterior rather than a resample of the whole of it because the purpose of the ensemble is to represent the simulations that best reproduce the surveillance data, and because the evidence favours it in sample at no measurable cost out of sample. Rebuilt from the stored draws of the 27 fitted national calibrations, best-fit ensembles matched the in-sample fit of the ensembles those calibrations had used (median cases $R^2$ 0.658 against 0.659, with a bias ratio of 1.02 for both and a weighted interval score within 1%), whereas a resample of the whole coarsened posterior had an 11% worse in-sample weighted interval score and a larger bias. Out of sample, on the 52 forecasts of the national forecast cross-validation, best-fit ensembles rebuilt in the same way could not be told apart from the original ensembles: their median skill against climatology was 0.344 against 0.346, and their 95% and 50% intervals covered 85.6% and 50.0% of the scored days, against 85.3% and 48.8%.

### Posterior summaries {#posterior-summaries}

We summarise each fitted parameter as a weighted empirical statistic over the ensemble members, at their renormalised coarsened weights. These are self-normalised importance-sampling estimates of the coarsened posterior restricted to its best-fitting region, with Monte Carlo error governed by $\text{ESS}_{\text{best}}$ (see [Model convergence](#model-convergence)). Take for example the scalar $\sigma$, which gives the proportion of infections that are symptomatic. It is an element of each $\boldsymbol{\Theta}^{(i)}$ sample of the parameter space, so $\bigl\{\sigma^{(i)}\bigr\}_{i \in \mathcal{B}}$ gives the $\sigma$ values of the members. Therefore, we derive the posterior mean and 95% credible intervals for $\sigma$ as:
\begin{equation}
\mathbb{E}[\sigma] \;=\; \sum_{i\in\mathcal{B}} \tilde{w}_i\,\sigma^{(i)}
\qquad \text{and} \qquad
95\% \, \text{CI} \;=\; \left[\,Q^{(\tilde{w})}_{0.025},\; Q^{(\tilde{w})}_{0.975}\right].
(\#eq:weighted-posterior)
\end{equation}
Where, $\tilde w_i$ here denotes the member weights renormalised to sum to one over $\mathcal{B}$, and $Q^{(\tilde{w})}_{p}$ denotes the weighted $p$-th quantile over the members.

*Note that the parameter posterior is therefore the posterior over the best-fit ensemble, not the full coarsened posterior.* Keeping the parameter posterior on the same draws as the predictions is deliberate, but it has a cost that should be read into every posterior summary: the members hold only the best-fitting part of the posterior (about 38% of its weight), so their intervals can be narrower than those of the full posterior and their means shifted toward the best fits. Comparing the two on 8 of the national calibrations (312 parameters), the median ratio of the 95% interval widths (members over full posterior) was 0.99, but 9% of the parameters lost more than 20% of their width, and the posterior mean shifted by a median of 0.04 posterior standard deviations (90th percentile 0.15, maximum 0.40); at the upper end these shifts exceed the Monte Carlo error that a green convergence status certifies.

### Staged calibration {#staged-calibration}

The parameter posterior of one calibration can serve as the prior of the next: national calibrations can warm-start a multi-country model, for example, or a calibration on one data window can seed a calibration on a later one. For each sampled parameter, a distribution of the parameter's prior family is fitted to the members' weighted 2.5%, 50% and 97.5% posterior quantiles and replaces its prior; a parameter that does not vary among the members becomes a constant, and one whose fit fails keeps its prior ([`update_priors_from_posteriors()`](https://docs.idmod.org/MOSAIC-pkg/reference/update_priors_from_posteriors.html)). The updated priors can then be widened by a variance factor, keeping their means, before the next stage ([`inflate_priors()`](https://docs.idmod.org/MOSAIC-pkg/reference/inflate_priors.html)). This is the kernel-smoothing or variance-inflation step of sequential Monte Carlo ([Liu & West 2001](https://doi.org/10.1007/978-1-4757-3437-9_10); [Del Moral, Doucet & Jasra 2006](https://doi.org/10.1111/j.1467-9868.2006.00553.x)), which keeps the weights of the next stage from collapsing onto a few draws when its likelihood is not centred where the likelihood of the previous stage was. The continental calibration of November 2026 was warm-started in this way from the national calibrations of 17 of its 40 countries, with a variance factor of 2.

Two cautions carry into every staged calibration. The updated priors are fitted to the best-fit members, so they inherit the narrowing described under [Posterior summaries](#posterior-summaries), not the spread of the full coarsened posterior. And when two stages are fitted to the same surveillance, the data enter twice, once through the updated priors and once through the likelihood, so the posterior of the second stage is narrower than the data alone would justify; inflating the updated priors widens them before the second stage but does not remove the double use.

### Legacy weighting schemes {#legacy-best-subset-weights}

<div id="assign-best-subset-weights"></div>
<div id="compute-delta-textaic-for-every-draw"></div>
<div id="agreement-index-a"></div>
<div id="coefficient-of-variation-of-weights"></div>

Three earlier weighting schemes remain available as options so that older calibrations can be reproduced; none is used by default. The first takes as members a systematic sampling-importance-resample of the whole coarsened posterior ([Kitagawa 1996](https://doi.org/10.1080/10618600.1996.10474692)), so that they represent the whole posterior rather than its best-fitting part. The other two take a best subset $\mathcal{B}$ of the top draws by log-likelihood, its size chosen by a tiered search on its effective sample size, its agreement index $A$ (the entropy of the weights divided by $\log|\mathcal{B}|$) and the coefficient of variation of its weights. Within $\mathcal{B}$ the saturated weights are
\begin{equation}
w_i^{\text{raw}} \;=\; \exp\!\left[-\tfrac12 \min(\Delta_i,\, \Delta^{\ast})\right],
\qquad \Delta^{\ast} = 4,
\qquad \text{and then normalise:} \qquad
\tilde{w}_i \;=\;
\dfrac{w_i^{\text{raw}}}{\displaystyle\sum_{j\in\mathcal{B}} w_j^{\text{raw}}},
(\#eq:aic-weights)
\end{equation}
Where, $\Delta_i = -2\,[\log\mathcal{L}(\boldsymbol{\Theta}^{(i)}) - \log\mathcal{L}_{\max}]$ is the $\Delta$AIC of draw $i$ relative to the best draw (every draw has the same parameters, so $\Delta\text{AIC} = -2\,\Delta\log\mathcal{L}$); the tempered variant replaces the saturation by an inverse temperature set from the range of $\Delta_i$ inside $\mathcal{B}$. These weights are a regularisation rather than importance weights. Every raw weight lies in $[e^{-2}, 1]$ whatever the likelihood ratio between the draws, so the weights are not proportional to any posterior density, and the saturation is not sample-coherent (the relative weight of two draws depends on which other draws are in the sample), so it lacks the coherence from which [Bissiri *et al.* 2016](https://doi.org/10.1111/rssb.12158) derive Gibbs posteriors. For the same reason the effective sample size, agreement index and coefficient of variation of these weights are inflated by construction (for weights bounded in $[e^{-2},1]$ the Kish ESS is at least about $0.42\,|\mathcal{B}|$ however poorly the draws fit), so they are not convergence diagnostics.




## Model convergence {#model-convergence}

Because the MOSAIC framework uses independent draws from the prior, chain-based diagnostics such as $\hat R$ do not apply, and there is no burn-in or autocorrelation to assess. The question convergence answers is narrower: *are there enough simulations to represent the model's best-fitting ensemble reliably?* We answer it with a single traffic-light status, the worst of four checks on the coarsened weights and the best-fit ensemble: the ensemble ESS, the Monte Carlo error of the ensemble's posterior means, a validity guard on the tail of the weights, and the informativeness of the data. Whether the model *fits* the data ($R^2$, bias, interval coverage) is reported separately and never enters the status: a run can have enough simulations to represent a poor fit reliably, and a good-looking fit from too few simulations would not survive a rerun with new seeds.

### Effective sample size (ESS) {#effective-sample-size-ess}

We use the effective sample size of [Kish 1965](https://www.wiley.com/en-us/Survey+Sampling-p-9780471109495), as specified for importance sampling by [Elvira *et al.* 2022](https://onlinelibrary.wiley.com/doi/10.1111/insr.12500). For a set of weights normalised to sum to one,
\begin{equation}
\widehat{\text{ESS}} =
\left[
\sum_{i} \tilde{w}_i^{\,2}
\right]^{-1}.
(\#eq:ess)
\end{equation}
Applied to the coarsened weights over every valid draw it gives the posterior ESS, $\text{ESS}_{\text{all}}$; applied to the members' renormalised weights it gives the ensemble ESS, $\text{ESS}_{\text{best}}$. It is the number of independent posterior draws the weighted draws are worth for estimating a mean: for a parameter $\theta$ with posterior standard deviation $s_\theta$, the Monte Carlo standard error of its weighted mean is approximately $s_\theta/\sqrt{\widehat{\text{ESS}}}$, about 7% of $s_\theta$ at an ESS of 200 and 10% at 100.

The ESS grows in proportion to the draws. The learning rate $\eta$ is fixed before the weights are seen, and the shift by $\log\mathcal{L}_{\max}$ cancels in the normalisation, so the unnormalised weight $u_i = \mathcal{L}(\boldsymbol{\Theta}^{(i)})^{\eta}$ of a draw depends on that draw alone. For $n_{\text{sim}}$ independent prior draws the law of large numbers then gives
\begin{equation}
\frac{\text{ESS}_{\text{all}}}{n_{\text{sim}}}
\;=\;
\frac{\big(n_{\text{sim}}^{-1}\sum_i u_i\big)^2}{n_{\text{sim}}^{-1}\sum_i u_i^{2}}
\;\longrightarrow\;
\frac{\big(\mathbb{E}[u]\big)^2}{\mathbb{E}[u^2]},
(\#eq:ess-growth)
\end{equation}
where the expectations are over the prior. The limit exists for every model: the likelihood is a product of probability masses, so $\log\mathcal{L} \le 0$, $0 < u \le 1$ and $\mathbb{E}[u^2]$ is finite. The posterior ESS is therefore a fixed fraction of the draws, the ensemble ESS, $r\,\text{ESS}_{\text{all}}$, is too, and the draws needed for a target follow by proportion (Equation \@ref(eq:projection)). On the 28 national calibrations of October 2026 the log--log slope of $\text{ESS}_{\text{all}}$ against $n_{\text{sim}}$ had a median of 1.01. What can be slow is the approach to the limit. When the best fits occupy a tiny part of the prior, the first draws that reach them carry much of the weight, and the ESS can fall suddenly when a much better draw arrives; the ESS still grows in proportion to the draws while this lasts.

To see whether the posterior of an *individual* parameter is well supported we also compute a per-parameter ESS: the ratio of the posterior variance to the delta-method variance of the self-normalised mean ([Owen 2013](https://artowen.su.domains/mc/), eq. 9.9). For parameter $\theta$ with posterior mean $\tilde\mu = \sum_i \tilde w_i \theta_i$,
\begin{equation}
\text{ESS}_\theta \;=\; \min\!\left\{ \frac{\sum_i \tilde w_i (\theta_i - \tilde\mu)^2}{\sum_i \tilde w_i^{2} (\theta_i - \tilde\mu)^2},\; \widehat{\text{ESS}}_{\text{Kish}} \right\},
(\#eq:ess-param)
\end{equation}
the number of independent posterior draws that would estimate $\tilde\mu$ as precisely as the weighted draws do. The bound by the Kish ESS of the same weights is needed because both variances are estimated from those weights: when one weight dominates, the unbounded ratio degenerates upward. It is computed on the members' weights and is a diagnostic only; it does not enter the convergence status.


### Seed-batch Monte Carlo error {#seed-batch-stability}

Draw $i$ is sampled with seed $i$, so the draws split into $B = 10$ seed batches by $(i - 1) \bmod B$, each an independent run of a tenth of the size. For each parameter $\theta$ we compute the weighted posterior mean of the ensemble members within each batch, $\tilde\mu_{\theta,b}$, at the members' renormalised weights, and
\begin{equation}
\mathrm{MCE}_\theta \;=\; \frac{\mathrm{SD}_b\big(\tilde\mu_{\theta,b}\big)}{s_\theta\,\sqrt{B'}} .
(\#eq:member-mce)
\end{equation}
Where, $\mathrm{SD}_b$ is the sample standard deviation over the $B'$ batches that hold at least 1% of the members' weight (a batch holding a negligible share has a mean that is pure noise) and $s_\theta$ is the members' weighted posterior standard deviation of $\theta$. This is the batch-means estimate of the Monte Carlo standard error of the ensemble's posterior mean ([Flegal & Jones 2010](https://doi.org/10.1214/09-AOS735)), in units of the posterior standard deviation: an $\mathrm{MCE}_\theta$ of 3% means that two independent reruns with new seeds would differ by about $\sqrt 2 \times 3\% \approx 4\%$ of the posterior spread. Each batch holds about $\text{ESS}_{\text{best}}/B$ effective members, so for a parameter whose weight is spread like the ensemble's, $\mathrm{MCE}_\theta \approx 1/\sqrt{\text{ESS}_{\text{best}}}$: 7.1% at an ensemble ESS of 200 and 10% at 100. The batches share the ensemble's log-likelihood cut, which is chosen on all draws, so the estimate is approximate, but it is calibrated: against disjoint halves of the draws of the national calibrations its claimed and true errors agreed within 3--10%. Each $\mathrm{MCE}_\theta$ is estimated from only ten batch means, so its spread over parameters is mostly estimation noise; the status therefore reads the 90th percentile over parameters, about $\sqrt{\chi^2_{0.9,9}/9} \approx 1.28$ times the typical value, as a conservative summary of their common standard error.


### Validity guard: Pareto $\hat k$ {#validity-guard}

The ESS and the Monte Carlo error are only as trustworthy as the second moment of the weights. We check it with the Pareto $\hat k$ of [Vehtari *et al.* 2024](https://jmlr.org/papers/v25/19-556.html): a generalised Pareto distribution is fitted to the largest $\lceil 3\sqrt{n_{\text{sim}}}\,\rceil$ tempered importance ratios $\exp\{\eta(\log\mathcal{L}_i - \log\mathcal{L}_{\max})\}$, the weights of Equation \@ref(eq:coarsened-weights) before normalisation, and $\hat k$ is the estimate of its shape. Following Vehtari *et al.*, plain (unsmoothed) importance sampling needs $\hat k < 0.5$ for the weights to have a light enough tail. Their reading of 0.5--0.7 as usable applies to Pareto-smoothed estimates, which MOSAIC does not compute, so for our raw weights that band is a caution: the largest weights form a heavy tail at the current number of draws, and the ESS and Monte Carlo error may be optimistic. At or above 0.7 a few draws dominate and both are unreliable. Because the tempered weights are bounded (see Equation \@ref(eq:ess-growth)), the true shape is at most 0 and $\hat k$ falls as draws accumulate, though at very different rates: on the national calibrations of October 2026 it fell from 2.78 at 5,000 draws to 0.57 at 50,000 for South Africa, but by only about 0.03 per doubling of the draws for Côte d'Ivoire. The largest weights belong to the best-fitting draws, which are all members, so selecting the best-fit ensemble does not remove a heavy tail. $\hat k$ must also be computed on the tempered ratios actually used: on the untempered likelihood ($\eta = 1$) it is always large and says nothing about the posterior that is built.


### Data informativeness {#data-informativeness}

The informativeness check asks whether the data constrain the model at all. Its measure is the Kish ESS of the *untempered* likelihood weights as a share of the valid draws,
\begin{equation}
f_{1} \;=\; \frac{\widehat{\text{ESS}}\big(\tilde w(1)\big)}{n_{\text{sim}}}.
(\#eq:ess-untempered-frac)
\end{equation}
Where, $\tilde w(\eta)$ are the weights of Equation \@ref(eq:coarsened-weights) at learning rate $\eta$. By Equation \@ref(eq:ess-growth) at $\eta = 1$, $f_1$ converges to a fixed value, the share of the prior that the raw likelihood leaves plausible, so it does not depend on the number of draws. With informative data the raw likelihood collapses onto about one draw and $f_1 \approx 1/n_{\text{sim}}$; a likelihood that is flat over part of the prior keeps that part's share. We call the likelihood flat when $f_1 \ge 0.01$ and the untempered ESS is at least 20: the posterior is then close to the prior, the sampling can be adequate while the result is uninformative, and the check is yellow, never red. Among the 28 national calibrations, the share of Burkina Faso, whose likelihood has a plateau of draws tied at its maximum, was about 0.053 at every run length from 7,000 to 50,000 draws, while the largest share among the other 27 was 0.00027, so the threshold flags Burkina Faso with a five-fold margin and none of the others with a 37-fold margin. Note that $f_1$ is a share of prior volume, so it depends on the number of parameters: with MOSAIC's tens of parameters any real information drives it to $1/n_{\text{sim}}$, but in a one-parameter model a 20-fold contraction of the prior already gives about 5%.


### Convergence status and thresholds {#convergence-guidelines}

The four checks and their bands are shown in Table \@ref(tab:calibration). Each check is coloured green, yellow or red, and the overall status is the worst of the four: green, "Converged: enough simulations"; yellow, "Usable with caution"; or red, "Not converged: more simulations needed", which becomes "Run failed: no usable draws" for a run with fewer than two valid draws. A green status means that the posterior means carry a simulation standard error of at most about 10% of their posterior standard deviation. Every check that is not green contributes a plain-language reason naming its remedy, with the number of further simulations projected to fix it where that can be computed (Equation \@ref(eq:projection) for the ESS, and $\mathrm{MCE} \propto n_{\text{sim}}^{-1/2}$ for the Monte Carlo error). A value that cannot be computed is never green.



Table: (\#tab:calibration)Checks of the convergence status, with their default bands. The overall status is the worst of the four rows. The bands are conventions, not derived thresholds, and the fit to the data is never part of the status.

|Check                                                       |Green                    |Yellow                           |Red       |Basis                                                                                                                               |
|:-----------------------------------------------------------|:------------------------|:--------------------------------|:---------|:-----------------------------------------------------------------------------------------------------------------------------------|
|Ensemble ESS, $\text{ESS}_{\text{best}}$                    |$\ge 200$                |$100$ to $< 200$                 |$< 100$   |Monte Carlo error of a mean $\approx s_\theta/\sqrt{\text{ESS}}$ (7% at 200, 10% at 100); half the ESS of 400 of [Vehtari et al 2021](https://doi.org/10.1214/20-BA1221)|
|Monte Carlo error, 90th percentile of $\mathrm{MCE}_\theta$ |$\le 10\%$ of $s_\theta$ |$10\%$ to $15\%$                 |$> 15\%$  |Batch-means standard error ([Flegal & Jones 2010](https://doi.org/10.1214/09-AOS735)); bands matched to the ESS bands               |
|Validity guard, Pareto $\hat k$                             |$< 0.5$                  |$0.5$ to $< 0.7$                 |$\ge 0.7$ |Bands of [Vehtari et al 2024](https://jmlr.org/papers/v25/19-556.html) (plain importance sampling needs $< 0.5$)                    |
|Data informativeness, untempered ESS share $f_1$            |$f_1 < 0.01$             |$f_1 \ge 0.01$ (flat likelihood) |never     |Convention set from the national calibrations: sampling can be adequate while the data barely inform the posterior                  |



*Note that the bands are conventions, not derived thresholds.* [Vehtari *et al.* 2021](https://doi.org/10.1214/20-BA1221) recommend a rank-normalised ESS above 400 as typically sufficient for a stable estimate of the Monte Carlo standard error, for Markov chains whose ESS must itself be estimated from autocorrelations. MOSAIC's draws are independent and their Kish ESS needs no autocorrelation estimate, so that number transfers only loosely. We chose an ensemble ESS of 200 as a compromise with cost: a target of 400 would need roughly twice the draws (a median of about 93,000 draws per national model). A green run whose ensemble ESS reaches 400 also meets the stricter convention. The Monte Carlo error bands follow from the ESS bands rather than adding an independent standard, and the $\hat k$ bands are those of Vehtari *et al.* 2024. The bands can be changed in the calibration settings ([`mosaic_control_defaults()`](https://docs.idmod.org/MOSAIC-pkg/reference/mosaic_control_defaults.html)).

Posterior predictive checks of the fit are made separately from the status, to assess the fit to the data and to refine the definition of the priors.


### Adaptive and fixed-budget runs {#adaptive-and-fixed-budget-runs}

In the default adaptive mode the status is assessed after every batch, on all valid draws so far, and it is the stopping rule. The run stops when the three sampling checks (ensemble ESS, Monte Carlo error and $\hat k$) are green at two consecutive checks, after at least five batches and 5,000 valid draws, or when 150,000 simulations have been run. The informativeness check does not block the stop, because more simulations cannot make a flat likelihood informative; it still sets the reported status. Two greens rather than one guard against optional stopping: a run that stops at the first crossing of the green boundary stops on a favourable fluctuation, and on the borderline national models a fresh rerun of the same model at that size was green only 43--77% of the time. Until the minimum run length is met every batch has 500 simulations. After it, the next batch is sized from the projected total
\begin{equation}
n_{\text{sim}}^{\text{needed}} \;=\; n_{\text{sim}} \times \frac{\text{ESS}_{\text{all}}^{\text{target}}}{\text{ESS}_{\text{all}}}.
(\#eq:projection)
\end{equation}
Where, $n_{\text{sim}}$ is the number of valid draws so far and $\text{ESS}_{\text{all}}^{\text{target}}$ is the posterior ESS at which the ensemble reaches its ESS target (see [The best-fit ensemble](#the-best-fit-ensemble); 1,000 at the defaults). The projection is valid because the ESS grows in proportion to the draws (Equation \@ref(eq:ess-growth)), and the batch tops the run up to 1.1 times the projected total, a small overshoot so that the status is green at the next check rather than just short. The projection is used only while the measured log--log growth slope of $\text{ESS}_{\text{all}}$ is at least 0.8; otherwise the batch grows geometrically, by a quarter of the draws so far, which keeps the number of checks logarithmic in the length of the run.

In the fixed mode the same status is assessed once, at the end, and is not used to stop. A fixed-budget run that is not green is complete, and its status states how many more simulations the projection asks for.


### Design evidence for the status {#convergence-evidence}

The status, its bands and the two-greens rule rest on a replay of the stored draws of the 28 national calibrations of October 2026 (50,000 draws each, $\alpha = 10$, taken in simulation order). Assessed as fixed-budget runs, 15 of the 27 fitted models would be green, 6 yellow and 6 red, and Burkina Faso, whose likelihood is flat, would be yellow on informativeness alone. Under the adaptive mode with its cap of 150,000 draws, the 28 models would use about 2.07 million draws, 1.48 times the fixed suite of 50,000 draws each, and in bootstrap replicates of the models that stop green a fresh rerun at the stopping size was green 99.9% of the time under the two-greens rule against 89% under a single green. The full replay is documented in the package's convergence specification ([SPEC_CONVERGENCE.md](https://github.com/InstituteforDiseaseModeling/MOSAIC-pkg/blob/v2.0.0/dev/specs/SPEC_CONVERGENCE.md)).




## Calibration outputs and diagnostics {#calibration-outputs-and-diagnostics}

Each calibration records its inputs (the configuration, priors and calibration settings, with the versions of the software and data), the scored draws with their weights, the parameter posterior, the predictions of the ensemble and the medoid, and its figures, in a fixed directory structure documented with [`run_MOSAIC()`](https://docs.idmod.org/MOSAIC-pkg/reference/run_MOSAIC.html). A calibration interrupted part way can be resumed from the draws it has already written.

Each calibration is summarised in a report that answers three separate questions, and no part of it should be read as answering another part's question. *Are there enough simulations?* is answered by the convergence status of [Model convergence](#model-convergence), with the growth of the posterior ESS and of the best log-likelihood as draws accumulate; a best log-likelihood still climbing at the end of a run says that better fits may remain unfound, even when the status is green. *How informative are the data?* is answered by the Monte Carlo error and the prior-to-posterior divergence of each parameter (see [Identifiability diagnostics](#identifiability-diagnostics)); some priors are deliberately informative, so a parameter that stays near its prior is not a failure. *Does the model fit?* is answered by the in-sample fit of the ensemble to the weekly surveillance. That fit is in sample, so it says nothing about how well the model forecasts, which is the subject of [Model forecasting](#model-forecasting); and $R^2$ measures timing and shape only (a five-fold over-prediction can have $R^2 = 1$), which is why the bias ratio is reported beside it.

The marginal prior and posterior distributions of each parameter are drawn side by side, on a logarithmic axis for the parameters whose priors span several orders of magnitude. They are particularly useful for spotting calibration pathologies. A posterior concentrated against the boundary of a uniform or truncated prior typically indicates a prior shape that should be re-specified, and a posterior close to its prior typically indicates that the data carry little information about that parameter. Both warrant a check against the importance weights before any forecast is released.




## Sensitivity analysis {#sensitivity-analysis}

The BFRS calibration produces a weighted ensemble of $n_{\text{sim}}$ parameter vectors $\{\boldsymbol{\Theta}^{(i)}, \tilde{w}_i\}$ from which we quantify how each parameter contributes to model fit. We use two complementary methods: a global, post-hoc importance ranking of all sampled parameters against the log-likelihood, and identifiability diagnostics derived from the marginal posteriors themselves. The first ranks parameters cheaply once a calibration has run; the second detects parameters that are weakly constrained by the data regardless of their nominal importance score.

<div id="global-sensitivity-via-r²-hsic"></div>

### Global sensitivity via R²-HSIC {#global-sensitivity-via-r2-hsic}

For each sampled parameter $\theta_p$ (derived quantities, such as the route rates $\beta_{j0}^{\text{hum}}$ and $\beta_{j0}^{\text{env}}$ and the initial compartment counts, are left out) we compute the [Hilbert--Schmidt Independence Criterion](https://link.springer.com/chapter/10.1007/11564089_7) (HSIC) between the draws of $\theta_p$ and the per-simulation log-likelihood $\log \mathcal{L}_i = \log \mathcal{L}(\boldsymbol{\Theta}^{(i)})$, with the estimator of the R package [*sensitivity*](https://cran.r-project.org/package=sensitivity). So that the HSIC describes the posterior rather than the prior, the draws are taken from the posterior: up to 2,000 distinct draws, selected without replacement with probability proportional to the members' posterior weights, and no more than the Kish ESS of those weights, since a draw repeated by resampling with replacement reads as dependence to the HSIC. Each variable has a Gaussian kernel whose bandwidth is the standard deviation of its draws. The normalised statistic,
\begin{equation}
\widehat{R^2}_{\text{HSIC}}(\theta_p,\ \log\mathcal{L})
=
\frac{\widehat{\text{HSIC}}(\theta_p,\ \log\mathcal{L})}
     {\sqrt{\widehat{\text{HSIC}}(\theta_p,\ \theta_p)\,
      \widehat{\text{HSIC}}(\log\mathcal{L},\ \log\mathcal{L})}},
(\#eq:hsic)
\end{equation}
is a parameter-importance score in $[0,\,1]$ that captures non-linear and non-monotonic dependence without assuming a particular sampling design or input independence ([Da Veiga 2015](https://doi.org/10.1080/00949655.2014.945932); [De Lozzo & Marrel 2016](https://link.springer.com/article/10.1007/s00477-014-1004-2)). Its statistical significance is assessed by the asymptotic Gamma approximation of the HSIC independence test.

We use HSIC rather than [partial rank correlation coefficients](https://doi.org/10.1016/j.jtbi.2008.04.011) (PRCC) because PRCC requires Latin-hypercube inputs, monotonic input-output relationships, and approximately independent parameters --- none of which hold under BFRS with correlated posterior draws and the multi-modal log-likelihood surfaces typical of metapopulation cholera models.


### Identifiability diagnostics {#identifiability-diagnostics}

The marginal posteriors also give a check of parameter identifiability, from three measures.

The first is the prior-to-posterior [Kullback--Leibler divergence](https://doi.org/10.1214/aoms/1177729694) $D_{\text{KL}}(p_{\text{post}} \,\|\, p_{\text{prior}})$ of each parameter, the information gained from the data, with the ensemble members at their weights as the posterior and all valid draws as the prior. We estimate it on the prior's own percentile scale. Each posterior draw $x$ is mapped to its percentile under the prior, $F_{\text{prior}}(x)$, by the randomised probability integral transform against the empirical distribution of the prior draws (ties, as in integer-valued parameters, are spread at random over the percentiles they occupy). Under the prior these percentiles are uniform, and the divergence is unchanged by this monotone map, so it becomes the divergence of the distribution of the percentiles from the uniform. Cutting the unit interval into $n_{\text{bins}} = 20$ equal bins with posterior masses $p_b$,
$$
\widehat{D}_{\text{KL}} \;=\; \max\!\left(0,\; \sum_{b=1}^{n_{\text{bins}}} p_b \log(p_b\, n_{\text{bins}}) \;-\; \frac{n_{\text{bins}} - 1}{2\,\widehat{\text{ESS}}}\right).
$$
Where, $\widehat{\text{ESS}}$ is the Kish ESS of the posterior weights and the subtracted term is the leading finite-sample bias of the plug-in divergence of a histogram (the Miller--Madow correction), so that an unmoved posterior scores about 0. Binning can only lose information, so the estimate is at most $\log n_{\text{bins}} \approx 3.0$ nats, reached when the whole posterior falls in one twentieth of the prior's mass; it is not reported when $\widehat{\text{ESS}} < n_{\text{bins}}$. The estimate does not depend on the parameter's units, heavy prior tails, integer values or bounds, all of which defeat kernel-density estimates of the divergence. Values near 0 indicate that the posterior is close to the prior and the data carry little information about the parameter; large values indicate that the posterior has moved appreciably away from the prior and the parameter is well identified by the calibration ([Bernardo & Smith 1994](https://doi.org/10.1002/9780470316870), Ch. 5). The calibration report bands the divergence descriptively at 0.05 and 0.5 nats, as *largely prior*, *partly informed* and *data-informed*.

The second measure is the per-parameter ESS of Equation \@ref(eq:ess-param), which flags parameters whose effective posterior support has collapsed onto a small subset of draws. The third is the matrix of Spearman rank correlations across the ensemble members, hierarchically clustered to bring out trade-offs between parameters (e.g. between $\beta_{j0}^{\text{tot}}$ and $\rho$, or between $\zeta_1$ and $p_\beta$).

We read a parameter with a high HSIC score that nonetheless shows a small prior-to-posterior divergence or a near-degenerate per-parameter ESS not as truly important but as influential along a degenerate direction in the posterior, and as a candidate for re-specifying its prior.




## Model forecasting {#model-forecasting}

The calibration report measures how well the model reproduces the data it was calibrated to. How well the calibrated model *forecasts* is measured separately, by rolling-origin cross-validation: the calibration is repeated at a series of forecast origins, each time without the data after the origin, and the forecasts made at each origin are scored against the held-out observations and against simple baselines ([`run_rolling_cv()`](https://docs.idmod.org/MOSAIC-pkg/reference/run_rolling_cv.html)).

At each origin $T$ the model is calibrated on a copy of the configuration from which the reported cases and deaths after $T$ are removed, so the likelihood, and the dispersions estimated from the observations, see only the data up to $T$. The simulation still starts at the beginning of the model window and is not re-initialised at the origin; its part after $T$ is the forecast. Three inputs estimated from the surveillance are rebuilt as of $T$. The environmental suitability $\psi_{jt}$ is refitted with training data up to $T$: the targets, scaling and bias correction of the LSTM use only those data, and its number of training epochs is chosen by an inner rolling-origin cross-validation on the training period. The reported case fatality ratio $\mu_{jt}$ and its prior are refitted to the WHO annual data up to the year before $T$ and carried forward. And only the epidemic peaks dated at least two weeks before $T$ are kept. Other inputs are not as of $T$. The covariates after $T$ (the climate behind $\psi_{jt}$, vaccination, and the birth and death rates) are the values that actually occurred; the other priors were built from the full record; by default the anchors of the suitability targets and its flood-probability input are also fitted on the full record; and the WHO annual totals are the revised figures rather than those available at $T$. The results are therefore a *hindcast* of the model's performance given its covariates, not an operational forecast skill.

By default the origins are 12 cutoffs a month apart, the latest placed so that its longest horizon ends at the last observation. An embargo after each origin (one week by default) is not scored, and the forecast horizons of 1, 3 and 5 months are counted from the end of the embargo. The scoring windows are cumulative, so the three-month window holds every scorable day from the end of the embargo to three months after it, and only the days of observed or reconstructed weeks are scored. Each origin's calibration yields its best-fit ensemble and its medoid, whose daily predictions of reported cases and deaths are compared with the held-out observations. As in the calibration, the central line is computed from the member trajectories and the 50% and 95% intervals are posterior predictive intervals for the observed counts (see [Posterior predictive intervals](#posterior-predictive-intervals)).

The forecasts are scored by $R^2$, the bias ratio, the coverage of the 50% and 95% intervals, and the weighted interval score (WIS) of [Bracher *et al.* 2021](https://doi.org/10.1371/journal.pcbi.1008618), computed from the median and the 50% and 95% intervals. Each forecast is also scored against baselines fitted to the observations up to its origin: *climatology*, the mean daily count in the same ISO week of the in-sample years; *persistence*, the mean of the last four in-sample days, carried forward; and the last in-sample value. Each baseline carries intervals from the quantiles of its in-sample residuals. The *skill* of a forecast against a baseline is one minus the ratio of their WIS: it is positive when the model beats the baseline and 1 for a perfect forecast.

In the national forecast cross-validation we recalibrated the national models of six countries (the Democratic Republic of the Congo, Somalia, Mozambique, Zambia, Angola and Ethiopia) at quarterly origins from March 2024 to March 2026 (to September 2025 for Ethiopia), 52 forecasts in all. Each was refitted with the production settings of that time (50,000 simulations of five stochastic iterations each, weighted by the saturated best subset of the legacy scheme), with a four-week embargo for cases (six weeks for deaths, eight for Ethiopia) and horizons of up to three months. Over the three months after the embargo, the ensemble's forecasts of cases had a median skill against climatology of 0.346 (95% interval 0.185--0.392, from a bootstrap over origins), beat climatology in 43 of the 52 forecasts, and had a positive median skill in every country: from 0.007 in Somalia and 0.011 in Angola, whose 2025 outbreak followed a silent period and was not forecast, to 0.60 in Zambia. The skill was similar at one and two months (0.32 and 0.33). On average the 95% intervals covered 85% of the scored days and the 50% intervals 49%: out of sample the 95% intervals are too narrow, while in sample they over-cover. The forecasts of deaths had a median skill of 0.46 against climatology. Figure \@ref(fig:forecast-cv-moz) shows the forecasts of cases for Mozambique, where the ensemble beat climatology at all nine origins, with a median skill of 0.48.

(ref:forecast-cv-moz-cap) Rolling-origin forecasts of the reported cases of Mozambique at nine quarterly origins (rows, March 2024 to March 2026) in the national forecast cross-validation. Each row is a separate calibration that saw only the data up to its origin (dashed line). The line is the ensemble's weighted median and the shading its 95% posterior predictive interval, darker before the origin and lighter after it; the dotted line marks the end of the three-month scored horizon. Points are the reported cases used for calibration (filled), those in the embargo after the origin (crosses) and those held out (open).

\begin{figure}

{\centering \includegraphics[width=0.85\linewidth]{figures/forecast_cv_MOZ} 

}

\caption{(ref:forecast-cv-moz-cap)}(\#fig:forecast-cv-moz)
\end{figure}

The same 52 forecasts are the test bed for the comparisons of weighting rules in this chapter (see [The coarsened posterior](#the-coarsened-posterior) and [The best-fit ensemble](#the-best-fit-ensemble)): the ensembles of each forecast are rebuilt from its stored draws under another rule, and the skill of each forecast is compared with the original. These comparisons have a limited resolution. The members of an ensemble are simulated with seeds set by their position in the member list, so the same members in a different order give slightly different forecasts: for ensembles rebuilt from the original members in reverse order, the median change in skill per forecast was +0.0025 (95% interval 0.000 to 0.0055), so differences of about 0.005 or less between rules cannot be resolved with 52 forecasts. Nor is a pooled median skill a comparison statistic: $\alpha = 50$ had the highest pooled median (0.381) while losing to the original ensemble in 32 of the 52 forecasts, so rules are compared forecast by forecast.
