# Model description {#model-description}

Here we describe the methods of MOSAIC 2.0.0, the final release of the MOSAIC framework (earlier versions are listed in [Model versions](#model-versions)). The model describes cholera transmission in Sub-Saharan Africa and incorporates important drivers of disease dynamics such as human mobility, environmental conditions, and vaccination campaigns.

The model operates on daily time steps and is fitted to historical incidence data. The default configuration (`config_default`) runs from 1 January 2018 to 1 July 2027 --- surveillance data extend to the week ending 22 November 2026 (see [Data](#data-vintage)), and the remaining days are a forecast --- and includes 40 countries in Sub-Saharan Africa (SSA), see Figure \@ref(fig:map) and the [Table of MOSAIC framework countries](#mosaic-table). A model location need not be a country: any named area with its own inputs, such as a province, can be one. The WHO weekly surveillance series begins in January 2023; the five years before it rest on the Johns Hopkins back-history, AI-extracted weekly counts and, for about 30% of their weeks with a case count, imputed counts, which the likelihood scores at reduced confidence weights (see [Initial conditions](#initial-conditions)).

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/africa_map} 

}

\caption{A map of Sub-Saharan Africa with countries that have experienced a cholera outbreak in the past 5 and 10 years highlighted in green. The 40 countries included in the MOSAIC modeling framework are indicated in blue.}(\#fig:map)
\end{figure}


## Transmission dynamics {#transmission-dynamics}

The model has a metapopulation structure with familiar compartments for Susceptible, Exposed, Infected, and Recovered individuals with SEIRS dynamics. The model also contains compartments for one- and two-dose vaccination ($V_1$ and $V_2$) and Water & environment based transmission (W) which we refer to as SVEIWRS.

(ref:diagram-cap) The SVEIWRS (Susceptible-Vaccinated-Exposed-Infected-Water/environmental-Recovered-Susceptible) model for one location $j$ (Equation \@ref(eq:system)). Circles are compartments, solid arrows are flows between them, and blue lines are the environmental route through the reservoir $W$; effective first doses move their recipients to $V_1$ from any compartment inside the dashed box $\mathcal{V}^{\text{src}}$, and fatal symptomatic onsets leave the population at onset. Dashed arrows are the observation model and grey squares are data: reported OCV doses enter as the dose inputs $\nu_{1,jt}$ and $\nu_{2,jt}$, the model is fitted to reported cases and deaths, and grey arrows are births and natural deaths.

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{diagrams/v_2_0.drawio} 

}

\caption{(ref:diagram-cap)}(\#fig:diagram)
\end{figure}

The SVEIWRS metapopulation model, shown in Figure \@ref(fig:diagram), is governed by the following difference equations. Vaccination is delivered proportionally across a configurable set of eligible source compartments $\mathcal{V}^{\text{src}} \subseteq \{S, E, I_1, I_2, R\}$ (configuration field `nu_jt_sources`; default: all five), with effective doses transferring the recipient to $V_1$ and ineffective doses remaining in the source compartment. We write $N^{\text{src}}_{jt} = \sum_{X \in \mathcal{V}^{\text{src}}} X_{jt}$ for the total population eligible for first-dose vaccination, which serves as the denominator of the per-compartment dose-allocation fraction:

\begin{equation}
\begin{aligned}
\mathbf{\text{Susceptible population:}}\\[1mm]
S_{j,t+1} = \ &
S_{jt}
+ b_{jt}\,N_{jt}
+ \varepsilon\,R_{jt}
+ \omega_1\,V_{1,jt}
+ \omega_2\,V_{2,jt}
- \frac{\phi_1\,\nu_{1,jt}\,S_{jt}}{N^{\text{src}}_{jt}}
- \left( \Lambda_{j,t+1} + \Psi_{j,t+1} \right)
- d_{jt}\,S_{jt}\\[3mm]
\mathbf{\text{One-dose vaccination:}}\\[1mm]
V_{1,j,t+1} = \ &
V_{1,jt}
+ \phi_1\,\nu_{1,jt}
- \phi_2\,\nu_{2,jt}
- \omega_1\,V_{1,jt}
- d_{jt}\,V_{1,jt}\\[3mm]
\mathbf{\text{Two-dose vaccination:}}\\[1mm]
V_{2,j,t+1} = \ &
V_{2,jt}
+ \phi_2\,\nu_{2,jt}
- \omega_2\,V_{2,jt}
- d_{jt}\,V_{2,jt}\\[3mm]
\mathbf{\text{Infection dynamics:}}\\[1mm]
E_{j,t+1} = \ &
E_{jt}
+ \left( \Lambda_{j,t+1} + \Psi_{j,t+1}\right)
- \frac{\phi_1\,\nu_{1,jt}\,E_{jt}}{N^{\text{src}}_{jt}}
- \iota\,E_{jt}
- d_{jt}\,E_{jt}\\[3mm]
I_{1,j,t+1} = \ &
I_{1,jt}
+ \big(1 - p^{\text{fatal}}_{jt}\big)\,\sigma\,\iota\,E_{jt}
- \frac{\phi_1\,\nu_{1,jt}\,I_{1,jt}}{N^{\text{src}}_{jt}}
- \gamma_1\,I_{1,jt}
- d_{jt}\,I_{1,jt}\\[3mm]
I_{2,j,t+1} = \ &
I_{2,jt}
+ \left(1-\sigma\right)\,\iota\,E_{jt}
- \frac{\phi_1\,\nu_{1,jt}\,I_{2,jt}}{N^{\text{src}}_{jt}}
- \gamma_2\,I_{2,jt}
- d_{jt}\,I_{2,jt}\\[3mm]
R_{j,t+1} = \ &
R_{jt}
+ \left( \gamma_1\,I_{1,jt} + \gamma_2\,I_{2,jt} \right)
- \frac{\phi_1\,\nu_{1,jt}\,R_{jt}}{N^{\text{src}}_{jt}}
- \varepsilon\,R_{jt}
- d_{jt}\,R_{jt}\\[5mm]
\mathbf{\text{Environment:}}\\[1mm]
W_{j,t+1} = \ &
W_{jt}
+ \left(1-\theta_j\right)\left( \zeta_1\,I_{1,jt} + \zeta_2\,I_{2,jt} \right)
- \delta_{jt}\,W_{jt}\\[3mm]
\end{aligned}
(\#eq:system)
\end{equation}

In the vaccination terms above, the per-dose vaccine effectiveness $\phi_1, \phi_2$ acts at the moment of dose delivery rather than as an ongoing dilution of the vaccinated compartment. Of the $\nu_{1,jt}$ first doses delivered, the $\phi_1\nu_{1,jt}$ *effective* doses transfer their recipients from the source compartment to $V_1$; the $(1-\phi_1)\nu_{1,jt}$ ineffective doses leave the recipient in the source compartment, which is why no $(1-\phi_1)$ term appears in the $V_1$ equation. Second doses are restricted to existing $V_1$ recipients: effective second doses transfer to $V_2$ at rate $\phi_2\nu_{2,jt}$, and ineffective second doses leave the recipient in $V_1$ (so the $V_1$ equation loses only the effective fraction $\phi_2\nu_{2,jt}$). Waning brings $V_1$ and $V_2$ recipients back to $S$ at rates $\omega_1$ and $\omega_2$ respectively. While in $V_1$ or $V_2$, individuals are not subject to the force of infection, so the human and environmental force of infection terms act only on $S$ (see Equations \@ref(eq:foi-human) and \@ref(eq:foi-environment) below).

Equation \@ref(eq:system) gives the expected daily flows, to first order in the daily rates (the engine turns each rate $r$ into the probability $1-e^{-r}$). The engine draws them as whole numbers of people (see [Engine modes](#engine-modes)) in a fixed order within each day: first the deaths, births, waning, recovery and progression of the unvaccinated compartments; then the deaths, waning and doses of $V_1$ and $V_2$; then human-to-human infection, environment-to-human infection and the update of the reservoir. Three bounds keep every compartment non-negative. A day's second doses are capped at the $V_1$ population after that day's deaths and waning, and are given before its first doses, so that nobody moves from a source compartment to $V_2$ within a single day. A day's first doses are capped at the population of the source compartments, the donor pool $N^{\text{src}}_{jt}$. And the day's decay of the reservoir, a Poisson draw with mean $\delta_{jt}W_{jt}$, is capped at $W_{jt}$.

For detailed descriptions of all parameters appearing in Equation \@ref(eq:system), see the [Table of model parameters](#parameters-table). Transmission dynamics in the model are governed primarily by two distinct force-of-infection terms: the human-to-human force of infection, $\Lambda_{jt}$, and the environmental force of infection, $\Psi_{jt}$.

The human-to-human force of infection at time $t+1$ in location $j$ acts on the local susceptible population $S_{jt}$, accounting for departure ($\tau_j$) and incoming infectious contacts from other locations via the diffusion matrix $\pi_{ij}$:

\begin{equation}
\Lambda_{j,t+1} = \max\left(0,\ \frac{
\beta_{jt}^{\text{hum}} \, (1-\tau_{j})S_{jt} \, \left[ (1-\tau_{j}) (I_{1,jt} + I_{2,jt}) + \sum_{\forall i \neq j} \pi_{ij}\tau_i(I_{1,it} + I_{2,it}) \right]^{\alpha_1}}{N_{jt}^{\alpha_2}}\right).
(\#eq:foi-human)
\end{equation}

The floor at zero binds only on days when the seasonal envelope of $\beta_{jt}^{\text{hum}}$ is negative (see [Seasonality](#seasonality)).

The environmental force of infection $\Psi_{j,t+1}$ at location $j$ and time $t+1$ also acts on the local susceptibles, dose-responding to the per-capita environmental load $W_{jt}/N_{jt}$ through the half-saturation constant $\kappa$:

\begin{equation}
\Psi_{j,t+1} = \frac{\beta_{jt}^{\text{env}}\, (1-\tau_{j})S_{jt}\,(1-\theta_j)\,W_{jt}/N_{jt}}{\kappa + W_{jt}/N_{jt}}.
(\#eq:foi-environment)
\end{equation}

Here, $\beta_{jt}^{\text{hum}}$ and $\beta_{jt}^{\text{env}}$ are the human-to-human and environment-to-human transmission rates; $\tau_i$ is the probability of departing origin location $i$; $\pi_{ij}$ is the relative probability of travel from origin $i$ to destination $j$ (see section on [spatial dynamics](#spatial-dynamics)); $\theta_j$ is the proportion of the population at location $j$ with at least basic access to Water, Sanitation, and Hygiene (WASH); and $\kappa$ is the half-saturation constant of the environmental dose-response, the per-capita load $W_{jt}/N_{jt}$ (*V. cholerae* cells in the reservoir per resident) at which the environmental hazard reaches half its maximum (see [Infectious dose ($\kappa$)](#infectious-dose-kappa)). Within a day the two routes act one after the other on the same pool: the human-to-human infections are drawn from the susceptibles that remain after that day's deaths, births, waning and vaccination, and the environmental infections from those that remain after the human-to-human draw, so $S_{jt}$ in Equations \@ref(eq:foi-human) and \@ref(eq:foi-environment) stands for these post-vaccination susceptibles. Vaccinated individuals are excluded from both force-of-infection terms; this is a deliberate simplification that absorbs vaccine effectiveness into the dose-delivery step and treats $V_1$ and $V_2$ as fully protected for the duration of immunity.

Dividing the reservoir by the population keeps the dose-response density dependent: without it a single symptomatic shedder saturates $W_{jt}/(\kappa + W_{jt})$ near unity at the literature shedding rates, and $\kappa$, $\zeta_1$ and $\beta_{j0}^{\text{env}}$ cannot be identified. Where the dose-response sits follows from the reservoir update of Equation \@ref(eq:system): at quasi-steady state ($W_{j,t+1} = W_{jt}$) the per-capita load is $W_{jt}/N_{jt} \approx (1-\theta_j)(\zeta_1 I_{1,jt} + \zeta_2 I_{2,jt})/(\delta_{jt} N_{jt})$, so the environmental hazard reaches half its maximum when

$$
\frac{\zeta_1 I_{1,jt} + \zeta_2 I_{2,jt}}{N_{jt}} = \frac{\kappa\,\delta_{jt}}{1-\theta_j},
$$

and is approximately linear in prevalence below that level and saturates above it. Where symptomatic shedding dominates, the threshold is a symptomatic prevalence $I_{1,jt}/N_{jt} \approx \kappa\,\delta_{jt}/\big[(1-\theta_j)\,\zeta_1\big]$, which depends on $\zeta_1$, $\delta_{jt}$ and $\theta_j$ as much as on $\kappa$. With the values of the default configuration ($\kappa = 10^6$, $\zeta_1 = 3.29 \times 10^8$) it lies between about 0.003% and 0.2% of the population across locations and days (median 0.05%); at the prior median of $\zeta_1$ ($1.4 \times 10^{11}$, see [Shedding of *V. cholerae*](#sec:shedding)) it is about 400 times lower, and the environmental hazard is saturated through most outbreaks.

### Engine modes {#engine-modes}

The model is simulated by the engine of MOSAIC-pkg (`run_simulation()`), an R implementation of the [laser-cholera](https://github.com/InstituteforDiseaseModeling/laser-cholera) metapopulation engine, which runs in one of three modes (argument `rng`):

- **`rng`**, the default and the mode of every simulation and calibration run, simulates integer counts stochastically. Births, the shedding of *V. cholerae* into the reservoir and its decay are Poisson draws. Every other flow between compartments --- natural deaths, waning, progression from $E$, the split of new infections between $I_1$ and $I_2$, fatal onsets, recovery, infection by either route, and the reporting of cases and deaths --- is a binomial draw on the source compartment, with each daily rate $r$ converted to the probability $1-e^{-r}$ of the exponential waiting-time distribution (see [Ross 2007](https://www.google.com/books/edition/Introduction_to_Probability_Models/1uxBwhAb_zYC?hl=en)). For example, the number of symptomatic infections in location $j$ that recover on day $t$ is a draw from $\text{Binom}\big(I_{1,jt},\ 1-e^{-\gamma_1}\big)$. Vaccine doses are not drawn: each day's doses are rounded to whole doses and given as scheduled (see [Estimating Vaccination Rates](#estimating-vaccination-rates)).
- **`expected`** runs the same equations deterministically: every binomial and Poisson draw is replaced by its mean and the integer roundings are skipped, so compartments are continuous. This is the mean-field version of the model, not the mean of stochastic runs. Where counts stay large the two agree; where they become small the mean-field run has no extinction, so a location whose infections fall to a fraction of a person keeps them through the low season, where stochastic runs die out, and its counts are biased upward. On the default configuration the expected-value run reports about 80 times as many cases as the mean of 100 stochastic runs, nearly all of them in South Sudan, and more cases than that mean in every location, by at least 18%.
- **`replay`** is a test mode. It re-runs a simulation recorded from laser-cholera and checks every draw against it, to verify the R engine. It keeps laser-cholera's forms where MOSAIC departs from them, such as the absolute reservoir $W_{jt}$ in place of the per-capita load $W_{jt}/N_{jt}$ in the dose-response and a daily death hazard in place of fatal onsets, so it does not simulate the model described here.

For a detailed list of all stochastic transitions in the model, see the [Table of stochastic transitions](#transitions-table) below.

## Latency

An important feature of the SVEIWRS model is the inclusion of an exposed compartment $\left(E\right)$ , which captures the latent period between exposure and the onset of infectiousness. In our model, individuals who become infected first enter the $E$ compartment, where they remain for a period governed by the incubation rate $\iota$ (the reciprocal of the mean incubation period), before progressing to the infectious compartments $I_1$ (severe symptomatic infection) or $I_2$ (mild and/or asymptomatic infection).

A systematic review by [Azman et al (2013)](http://www.sciencedirect.com/science/article/pii/S0163445312003477) estimated the median incubation period for cholera to be approximately $1.4 \ \text{days} \ (1.3–1.6 \ 95\% \text{CI})$. This relatively short latency is one of the key characteristic governing cholera dynamics and is critical for accurately capturing the rapid spatial spread observed during outbreaks. We place a lognormal prior on the daily rate $\iota$, centred on the Azman et al. median and widened well beyond its confidence interval to cover between-setting variation:

$$
\iota \sim \text{Lognormal}(-0.337,\ 0.4) \ \ \text{day}^{-1}
\quad (\text{median} \approx 0.71 \ \text{day}^{-1}\text{, i.e. an incubation period of} \approx 1.4 \ \text{days; 95\% CI} \approx 0.64\text{--}3.1 \ \text{days}).
$$

Each day an exposed individual progresses to infection with probability $1 - e^{-\iota}$.


## Seasonality {#seasonality}

Cholera transmission is seasonal and is typically associated with the rainy season, so both transmission rate terms $\beta_{jt}^{\text{*}}$ are temporally forced. For human-to-human transmission we use a sinusoidal mechanism as in [Altizer et al 2006](https://onlinelibrary.wiley.com/doi/epdf/10.1111/j.1461-0248.2005.00879.x). Specifically, the function is a truncated sine-cosine form of the [Fourier series](https://en.wikipedia.org/wiki/Fourier_series) with two harmonic features which has the flexibility to capture seasonal transmission dynamics driven by extended rainy seasons and/or biannual trends:

\begin{equation}
\beta_{jt}^{\text{hum}} = \beta_{j0}^{\text{hum}} \left(1 + a_1 \cos\left(\frac{2\pi t}{p}\right) + b_1 \sin\left(\frac{2\pi t}{p}\right) + a_2 \cos\left(\frac{4\pi t}{p}\right) + b_2 \sin\left(\frac{4\pi t}{p}\right)\right).
(\#eq:beta1)
\end{equation}

Where, $\beta_{j0}^{\text{hum}}$ is the mean human-to-human transmission rate at location $j$ over all time steps. The parameters $a_1$ and $b_1$ are the cosine and sine coefficients of the annual wave and $a_2$ and $b_2$ those of the semi-annual wave, so the amplitudes of the two waves are $\sqrt{a_1^2 + b_1^2}$ and $\sqrt{a_2^2 + b_2^2}$ and the ratio of each pair of coefficients sets the phase of its wave. The periodic cycle $p$ is 365, so the function controls the temporal variation in $\beta_{jt}^{\text{hum}}$ over each day of the year. Note that $t$ in Equation \@ref(eq:beta1) is the *calendar day of the year* ($t = 1$ on 1 January), not the simulation day: the coefficients are fitted against calendar day of year (below), and the engine evaluates the envelope on each simulated day at that day's calendar day of the year, offsetting the simulation clock by the day of the year of the start date (code-name `season_t0`). The coefficients therefore keep their seasonal meaning whatever date a simulation starts on. The clock is not reset at each new year, so with $p = 365$ the last day of a leap year moves the envelope one day ahead of the calendar: in the default window it runs one day ahead from 31 December 2020 and two days ahead from 31 December 2024.

Because the seasonal term multiplies $\beta_{j0}^{\text{hum}}$, the envelope $1 + f(t)$, where $f(t)$ is the sum of the four harmonic terms in Equation \@ref(eq:beta1), must stay positive; multiplicative seasonal forcing requires an amplitude below one ([Keeling & Rohani 2008](https://press.princeton.edu/books/hardcover/9780691116174/modeling-infectious-diseases-in-humans-and-animals), section 5.2). A Fourier fit to normalised case counts is not constrained this way and can dip below $-1$, which would switch human-to-human transmission off for weeks at a time. When a case-fitted envelope has $\min_t\,[1 + f(t)] < 0.1$, we multiply all four coefficients (and their standard errors) by the single factor $0.9 / \left[-\min_t f(t)\right]$, which lowers the amplitude so that the minimum of the envelope is exactly $0.1$ while keeping the phase and the relative shape of the season. The floor of $0.1$ (code-name `envelope_floor`) is a numerical positivity margin that leaves room for prior draws around the fitted means, not an estimated seasonal trough; the factor applied to each country is recorded as `envelope_scale` in the coefficient table.

The priors on $a_1$, $b_1$, $a_2$ and $b_2$ are Normal distributions centred on the fitted coefficients with standard deviations of $\sqrt{2}$ times their standard errors, so the envelope is positive at the prior means but not in every draw: when the four coefficients are drawn independently, $1 + f(t)$ falls below zero somewhere in the year in 32% of draws averaged over the 40 locations, from none in six locations to 72% in Gabon, most often in countries whose fitted trough sits at the floor. The engine clamps a negative human force of infection to zero, so such a draw has no human-to-human transmission in the part of the low season where the envelope is negative, while environmental transmission continues. We did not shrink the prior standard deviations to prevent this, because doing so would pin each seasonal amplitude to the floor-scaled fit.

We estimated the parameters in the Fourier series ($a_1$, $b_1$, $a_2$, $b_2$) using the [Levenberg–Marquardt](https://en.wikipedia.org/wiki/Levenberg%E2%80%93Marquardt_algorithm) algorithm in the [`minpack.lm`](https://rdrr.io/cran/minpack.lm/) R library. Given the lack of reported cholera case data for many countries in SSA and the association between cholera transmission and the rainy season, we leveraged seasonal precipitation data to help fit the Fourier wave function to all countries. We first gathered weekly precipitation values for 30 uniformly distributed points within each country from the [Open-Meteo Historical Weather Data API](https://open-meteo.com/en/docs/historical-weather-api). Then we fit the Fourier series to the weekly precipitation data and used these parameters as the starting values when fitting the model to the more sparse cholera case data. Both fits use the weeks from September 2010 to August 2025.

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/seasonal_transmission_example_MOZ} 

}

\caption{Example of a grid of 30 uniformly distributed points within Mozambique (A). The scatterplot shows weekly summed precipitation values at those 30 grid points and cholera cases plotted on the same scale of the Z-Score which shows the variance around the mean in terms of the standard deviation. Fitted Fourier series functions are shown as blue (fit precipitation data) and red (fit to cholera case data) lines.}(\#fig:seasonal-example)
\end{figure}


For countries with no reported case data, we inferred seasonal dynamics using the fitted wave function of a neighboring country with available case data. The selected neighbor was chosen from the same cluster of countries (grouped hierarchically into four clusters based on precipitation seasonality using [Ward's method](https://en.wikipedia.org/wiki/Ward%27s_method); see Figure \@ref(fig:seasonal-cluster)) that had the highest correlation in seasonal precipitation with the country lacking case data. In the rare event that no country with reported case data was found within the same seasonal cluster, we expanded the search to the 10 nearest neighbors and continued expanding by adding the next nearest neighbor until a match was found.

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/seasonal_precip_ward.D2_cluster} 

}

\caption{A) Map showing the clustering of African countries based on their seasonal precipitation patterns (September 2010 to August 2025). Countries are colored according to their cluster assignments, identified using hierarchical clustering. B) Fourier series fitted to weekly precipitation for each country. Each line plot shows the seasonal pattern for countries within a given cluster. Clusters are used to infer the seasonal transmission dynamics for countries where there are no reported cholera cases.}(\#fig:seasonal-cluster)
\end{figure}

Using the model fitting methods described above, and the cluster-based approach for inferring the seasonal Fourier series pattern in countries without reported cholera cases, we modeled the seasonal dynamics for all 40 countries in the MOSAIC framework. These dynamics are visualized in Figure \@ref(fig:seasonal-all), with the corresponding Fourier model coefficients presented in Table \@ref(tab:seasonal-table).

(ref:seasonal-all-cap) Seasonal transmission patterns for all countries modeled in MOSAIC as modeled by the truncated Fourier series in Equation \@ref(eq:beta1). Blue lines give the Fourier series model fits for precipitation and the red lines give model fits to reported cholera cases (both September 2010 to August 2025). For countries where reported case data were not available, the Fourier model was inferred by the nearest country with the most similar seasonal precipitation patterns as determined by the hierarchical clustering; these countries are labelled with the country they were inferred from, and their case fit is dashed. The X-axis represents the day of the year, while the Y-axis shows the Z-score of weekly precipitation and cholera cases.

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/seasonal_transmission_all} 

}

\caption{(ref:seasonal-all-cap)}(\#fig:seasonal-all)
\end{figure}



Table: (\#tab:seasonal-table)Estimated coefficients of the truncated Fourier model in Equation \@ref(eq:beta1) for the 31 countries whose seasonal pattern is fitted to their own reported cholera cases, as the model uses them (after the envelope scaling): the mean and, in brackets, the mean plus or minus 1.96 standard errors. Model fits are shown in Figure \@ref(fig:seasonal-all).

|Country                  |$a_1$                  |$a_2$                  |$b_1$                  |$b_2$                  |
|:------------------------|:----------------------|:----------------------|:----------------------|:----------------------|
|Angola                   |-0.23 (-0.37 to -0.08) |-0.22 (-0.37 to -0.07) |1 (0.85 to 1.15)       |-0.3 (-0.45 to -0.15)  |
|Benin                    |0.08 (-0.06 to 0.22)   |-0.46 (-0.6 to -0.32)  |-1.02 (-1.15 to -0.88) |-0.23 (-0.37 to -0.09) |
|Burkina Faso             |-0.88 (-1.13 to -0.64) |0.45 (0.21 to 0.69)    |-0.44 (-0.69 to -0.2)  |0.5 (0.26 to 0.74)     |
|Burundi                  |-0.45 (-0.53 to -0.36) |-0.16 (-0.25 to -0.07) |-0.21 (-0.3 to -0.13)  |0.01 (-0.07 to 0.1)    |
|Cameroon                 |-0.48 (-0.58 to -0.39) |-0.36 (-0.45 to -0.26) |0.03 (-0.07 to 0.12)   |-0.02 (-0.11 to 0.07)  |
|Central African Republic |-0.66 (-0.84 to -0.49) |0.18 (0 to 0.35)       |-0.52 (-0.69 to -0.34) |0.76 (0.58 to 0.93)    |
|Chad                     |-0.39 (-0.55 to -0.24) |-0.42 (-0.58 to -0.27) |-0.92 (-1.07 to -0.77) |0.53 (0.37 to 0.68)    |
|Congo                    |-0.73 (-0.88 to -0.58) |0.3 (0.14 to 0.45)     |-0.5 (-0.65 to -0.34)  |0.7 (0.55 to 0.85)     |
|Côte d’Ivoire            |-0.52 (-0.71 to -0.32) |0.75 (0.55 to 0.95)    |-0.08 (-0.28 to 0.12)  |0.34 (0.14 to 0.54)    |
|DRC                      |0.04 (0.01 to 0.08)    |-0.09 (-0.13 to -0.06) |-0.16 (-0.2 to -0.12)  |0.07 (0.03 to 0.1)     |
|Eswatini                 |-0.36 (-0.66 to -0.06) |-0.47 (-0.82 to -0.13) |-0.12 (-0.55 to 0.32)  |0.35 (0.16 to 0.54)    |
|Ethiopia                 |-0.41 (-0.48 to -0.35) |-0.35 (-0.42 to -0.29) |-0.13 (-0.19 to -0.07) |0.27 (0.21 to 0.34)    |
|Ghana                    |-0.02 (-0.16 to 0.12)  |-0.44 (-0.58 to -0.3)  |-0.95 (-1.09 to -0.81) |0.23 (0.09 to 0.37)    |
|Guinea                   |-0.56 (-0.72 to -0.4)  |-0.17 (-0.33 to -0.01) |-0.66 (-0.82 to -0.5)  |0.73 (0.57 to 0.89)    |
|Kenya                    |0.12 (0.02 to 0.22)    |0.09 (-0.02 to 0.19)   |0.49 (0.39 to 0.59)    |-0.23 (-0.33 to -0.13) |
|Liberia                  |0.14 (0.04 to 0.23)    |-0.31 (-0.4 to -0.21)  |0.28 (0.19 to 0.38)    |-0.18 (-0.27 to -0.08) |
|Malawi                   |0.75 (0.61 to 0.9)     |0.25 (0.1 to 0.39)     |0.58 (0.43 to 0.73)    |0.64 (0.49 to 0.78)    |
|Mozambique               |0.15 (0.03 to 0.27)    |-0.53 (-0.64 to -0.41) |0.87 (0.76 to 0.98)    |-0.07 (-0.19 to 0.04)  |
|Namibia                  |0.37 (0.3 to 0.44)     |0.37 (0.28 to 0.46)    |0.51 (0.42 to 0.59)    |0.33 (0.26 to 0.4)     |
|Niger                    |-0.49 (-0.6 to -0.38)  |-0.39 (-0.5 to -0.28)  |-0.79 (-0.9 to -0.68)  |0.54 (0.43 to 0.65)    |
|Nigeria                  |-0.7 (-0.79 to -0.61)  |-0.19 (-0.28 to -0.1)  |-0.62 (-0.71 to -0.53) |0.41 (0.32 to 0.5)     |
|Rwanda                   |0.32 (0.02 to 0.63)    |-0.39 (-0.79 to 0.02)  |1.04 (0.53 to 1.55)    |0.38 (-0.01 to 0.78)   |
|Sierra Leone             |-0.52 (-0.67 to -0.38) |-0.21 (-0.35 to -0.07) |-0.67 (-0.81 to -0.53) |0.74 (0.6 to 0.89)     |
|Somalia                  |-0.37 (-0.46 to -0.27) |-0.17 (-0.27 to -0.08) |0.76 (0.67 to 0.85)    |-0.24 (-0.34 to -0.15) |
|South Africa             |-0.59 (-0.78 to -0.4)  |0.31 (0.12 to 0.51)    |0.43 (0.24 to 0.63)    |-0.71 (-0.9 to -0.52)  |
|South Sudan              |0.16 (0.06 to 0.26)    |0.41 (0.32 to 0.51)    |0.46 (0.37 to 0.56)    |-0.07 (-0.17 to 0.03)  |
|Tanzania                 |0.62 (0.55 to 0.69)    |-0.09 (-0.16 to -0.02) |-0.45 (-0.53 to -0.38) |-0.18 (-0.25 to -0.11) |
|Togo                     |1.02 (0.83 to 1.22)    |0.14 (-0.05 to 0.33)   |-0.6 (-0.8 to -0.41)   |-0.38 (-0.57 to -0.18) |
|Uganda                   |0.33 (0.16 to 0.51)    |-0.15 (-0.32 to 0.02)  |0.7 (0.54 to 0.87)     |0.6 (0.43 to 0.77)     |
|Zambia                   |0.92 (0.74 to 1.1)     |0.52 (0.34 to 0.7)     |0.37 (0.19 to 0.55)    |0.36 (0.18 to 0.54)    |
|Zimbabwe                 |0.75 (0.61 to 0.9)     |0.02 (-0.13 to 0.16)   |-0.1 (-0.24 to 0.04)   |0.03 (-0.11 to 0.17)   |





## Environmental transmission

Environmental transmission is a critical factor in cholera spread and consists of several key components: the rate at which infected individuals shed *V. cholerae* into the environment, the pathogen's survival rate in environmental conditions, and the overall suitability of the environment for sustaining the bacteria over time.

To capture the impacts of climate-drivers on cholera transmission, we have included the parameter $\psi_{jt}$, which represents the current state of environmental suitability with respect to: *i*) the survival time of *V. cholerae* in the environment and, *ii*) the rate of environment-to-human transmission which contributes to the overall force of infection. 

\begin{equation}
\beta_{jt}^{\text{env}} = \beta_{j0}^{\text{env}} \Bigg(1 + \frac{\psi_{jt}-\bar\psi_j}{\bar\psi_j} \Bigg) \quad \text{and} \quad \bar\psi_j = \frac{1}{T} \sum_{t=1}^{T} \psi_{jt}
(\#eq:beta2)
\end{equation}

This formulation effectively scales the base environmental transmission rate $\beta_{j0}^{\text{env}}$ so that the realised rate $\beta_{jt}^{\text{env}}$ varies over time according to the climatically driven model of suitability. Note that, unlike the cosine wave function of $\beta_{jt}^{\text{hum}}$, this temporal term can increase or decrease over time following multi-annual cycles. Equation \@ref(eq:beta2) is undefined for a location whose suitability is zero on every day ($\bar\psi_j = 0$): the engine and `make_simulation_config()` refuse such a location, and environmental transmission is switched off there by setting its $\beta_{j0}^{\text{env}}$ to 0 instead.

Both transmission rates can also be scaled by an optional configuration field, `beta_jt_multiplier`: a matrix with one finite, non-negative value per location and day (the shape of `psi_jt`) that multiplies $\beta_{jt}^{\text{hum}}$ and $\beta_{jt}^{\text{env}}$ after Equations \@ref(eq:beta1) and \@ref(eq:beta2) are evaluated, in every engine mode. It imposes an external spatial risk map on a model whose locations share their transmission parameters; the default configuration has none, so its rates are those of the two equations.


### Suitability-dependent decay rate

Suitability also influences how long *V. cholerae* survives in the environment. The decay rate \( \delta_{jt} \) is modeled as the inverse of survival time, which varies with suitability. This is defined as:

$$
\delta_{jt} = \frac{1}{\text{days}_{\text{short}} + f\big(\psi_{jt}\big) \cdot \big(\text{days}_{\text{long}} - \text{days}_{\text{short}}\big)}.
(\#eq:delta)
$$

Where $\text{days}_{\text{short}}$ is the survival time at low suitability ($\psi_{jt}\!\to\!0$) and $\text{days}_{\text{long}}$ is the survival time at high suitability ($\psi_{jt}\!\to\!1$). Suitability is mapped to the *V. cholerae* decay rate through a transformation function $f(\psi_{jt})$ that scales suitability values using a cumulative [Beta distribution](https://en.wikipedia.org/wiki/Beta_distribution) and two shape parameters $s_1$ and $s_2$: $f\big(\psi_{jt}\big) = \text{pbeta}(\psi_{jt} \mid s_1, \, s_2)$.

The transformation $f\big(\psi_{jt}\big) \in [0, 1]$ enables a range of functional forms, including linear, convex, concave, sigmoidal, or arcsine responses to suitability. This flexibility ensures that survival dynamics can reflect a variety of empirically plausible relationships with environmental conditions which can be seen in Figure \@ref(fig:vibrio-decay-rate).

Rather than sampling $\text{days}_{\text{long}}$ directly --- which would occasionally produce draws with $\text{days}_{\text{long}} < \text{days}_{\text{short}}$ contrary to biology --- we sample a non-negative spread $\text{days}_{\text{spread}}$ and set $\text{days}_{\text{long}} = \text{days}_{\text{short}} + \text{days}_{\text{spread}}$, which guarantees that the longest survival time exceeds the shortest by construction. The priors on the four decay parameters are truncated normals, chosen so that the modal survival time is approximately 16 days at low suitability and approximately 196 days at high suitability (16 + 180), shown as the horizontal bounds in Figure \@ref(fig:vibrio-decay-rate):

$$
\begin{aligned}
\text{days}_{\text{short}} \ \sim\ & \text{Truncnorm}(16,\ 7,\ 0.01,\ 60),\\
\text{days}_{\text{spread}} \ \sim\ & \text{Truncnorm}(180,\ 95,\ 1,\ 365),\\
\text{days}_{\text{long}} \ =\ & \text{days}_{\text{short}} + \text{days}_{\text{spread}},\\
s_1,\, s_2 \ \sim\ & \text{Truncnorm}(3,\ 5,\ 0.1,\ 10).
\end{aligned}
(\#eq:decay-priors)
$$

The four-argument truncated normals are notated $\text{Truncnorm}(\mu, \sigma, a, b)$: a normal distribution with mean $\mu$ and standard deviation $\sigma$, truncated to the support $[a, b]$. Truncated normals, rather than Uniform priors, keep the posteriors of $s_1$ and $s_2$ from drifting toward the boundaries of their support during [staged calibration](#staged-calibration).

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/vibrio_decay_rate} 

}

\caption{Relationship between environmental suitability ($\psi_{jt}$) and the survival and decay rate of *V. cholerae* in the environment ($\delta_{jt}$). The five curves correspond to alternative shape choices for the cumulative-Beta transformation $f(\psi_{jt}) = \text{pbeta}(\psi_{jt}\mid s_1, s_2)$: Linear $(s_1{=}1, s_2{=}1)$, Concave $(s_1{=}1, s_2{=}5)$, Convex $(s_1{=}5, s_2{=}1)$, Sigmoidal $(s_1{=}5, s_2{=}5)$, and Arcsine $(s_1{=}0.5, s_2{=}0.5)$. The primary y-axis shows survival time in days; the secondary y-axis shows the corresponding decay rate $\delta_{jt} = 1/\text{days}(\psi_{jt})$. The horizontal dashed lines are placed at the modal values of the two MOSAIC priors: $\text{days}_{\text{short}} \approx 16$ days at low suitability (the mode of $\text{Truncnorm}(16, 7, 0.01, 60)$) and $\text{days}_{\text{long}} = \text{days}_{\text{short}} + \text{days}_{\text{spread}} \approx 16 + 180 = 196$ days at high suitability.}(\#fig:vibrio-decay-rate)
\end{figure}

### Modeling environmental suitability {#modeling-environmental-suitability}

#### Environmental data

The mechanism for environment-to-human transmission (Equation \@ref(eq:beta2)) and rate of decay of *V. cholerae* in the environment (Equation \@ref(eq:delta)) is driven by the parameter $\psi_{jt}$, which we refer to as environmental suitability. The parameter $\psi_{jt}$ is modeled as a time series for each location using a Long Short-Term Memory (LSTM) Recurrent Neural Network (RNN) model (`est_suitability()` in MOSAIC-pkg) and 38 weekly covariates, the feature set `v7.3`, which we selected from a larger set of candidates with an ablation sweep over 6 fitting cutoffs and 22 countries (Table \@ref(tab:climate-data-variables)). Sixteen are local climate covariates built from four variables (2 m air temperature, precipitation, 2 m relative humidity and soil moisture): the variables themselves, lags of 8 to 16 weeks, 12-week totals and means, standardized anomalies from each country's week-of-year climatology, and an approximate standardized precipitation-evapotranspiration index (SPEI). They come from the ERA5 reanalysis and, after its last date, from the [MRI-AGCM3-2-S](https://www.wdc-climate.de/ui/cmip6?input=CMIP6.HighResMIP.MRI.MRI-AGCM3-2-S.highresSST-present) climate-model projection, both through the OpenMeteo APIs (see the [Data](#climate-data) page). Eight are flood covariates: the weekly probability that a flood recorded in the [EM-DAT](https://www.emdat.be/) database is active in the country, which a binomial generalized additive model (GAM) of local precipitation, soil moisture, humidity and wind and of the ENSO and Indian Ocean Dipole indices predicts for every country-week (`impute_flood_probability()`), its 12-week maximum, and its anomaly from the country's mean at lags of 0 to 20 weeks. Twelve are the Niño3.4 and Niño4 indices of the El Niño Southern Oscillation (ENSO), each at six lags between 0 and 36 weeks, and the last two are the annual and semi-annual cosines of the week of the year.

Note that the Indian Ocean Dipole Mode Index (DMI), the Niño3 index and mean elevation are not direct inputs; the DMI and Niño3 enter only through the flood model. Example time series of the raw climate variables for one country (Mozambique) are shown in Figure \@ref(fig:climate-data-moz), and the DMI and ENSO indices in Figure \@ref(fig:climate-data-enso).

The ENSO indices set how far ahead $\psi_{jt}$ can be predicted. They combine NOAA observations with forecasts from NOAA's North American Multi-Model Ensemble (NMME), which end before the climate series do, so the prediction window ends at the last day with values for every ENSO index: 1 July 2027 for the shipped series, 32 weeks after the last week of surveillance. Over those weeks the model is driven by forecasts and projections rather than observations, apart from lagged covariates that still reach back into the observed record: the ENSO indices are NMME forecasts; the local climate covariates come from the MRI-AGCM3-2-S projection, which replaces ERA5 after 25 November 2026 and is not a weather forecast; and the flood covariates are the flood model's predictions from both. The forecast also extrapolates beyond the ENSO conditions the network was trained on. The El Niño of 2026 is stronger than any other event in the training record: Niño3.4 and Niño4 exceed their 2015--2025 maxima only in the last 10 and 8 weeks of training data, and the NMME forecasts keep them above those maxima until late March and late February 2027; for the first six forecast weeks, to late December 2026, Niño3.4 is above the highest value of the whole training record. Because NOAA's observations end with October 2026, we took the 1 November 2026 values of the three Niño indices from the NMME ensemble mean, baselined to NOAA, rather than from the Bureau of Meteorology's relative indices, which put a spurious dip into Niño4 (0.64 rather than 2.19) and a spike into Niño3 (4.26 rather than 3.62). Cyclone and drought covariates are available as an option (feature set `v7.4`, 42 covariates) but are not part of the default feature set or of the shipped series.

(ref:climate-data-moz-cap) Weekly values of the 17 OpenMeteo climate variables for Mozambique from January 2015, each averaged over 30 uniformly distributed points across the country: ERA5 reanalysis (black) to 25 November 2026 (vertical line) and the MRI-AGCM3-2-S projection (blue) after it. The model uses four of these variables (mean 2 m temperature, precipitation, mean 2 m relative humidity and soil moisture) and covariates derived from them (Table \@ref(tab:climate-data-variables)).

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/climate_data_MOZ_weekly} 

}

\caption{(ref:climate-data-moz-cap)}(\#fig:climate-data-moz)
\end{figure}

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/climate_data_ENSO_weekly} 

}

\caption{Weekly values of the Indian Ocean Dipole Mode Index (DMI) and of the El Niño Southern Oscillation (ENSO) in three regions, Niño3 (central to eastern Pacific), Niño3.4 (central Pacific) and Niño4 (western-central Pacific), from January 2015, as used by the shipped suitability series. Values up to the vertical line (the week of 23 November 2026) are observations, apart from the Niño values of November 2026, which come from the NMME ensemble mean because NOAA had not yet published that month; values after the line are NMME forecasts. Only Niño3.4 and Niño4 are direct model inputs.}(\#fig:climate-data-enso)
\end{figure}



Table: (\#tab:climate-data-variables)The 38 covariates of the LSTM model of environmental suitability (feature set v7.3), as recorded in the manifest of the shipped series. A lag is the value of the covariate that many weeks earlier, and 0 is the concurrent week; in the data, each lagged column is named after its covariate and lag.

|Covariate                    |Lags (weeks)         |Description                                                                                     |Source                                                                                                           |
|:----------------------------|:--------------------|:-----------------------------------------------------------------------------------------------|:----------------------------------------------------------------------------------------------------------------|
|temperature_2m_mean          |0                    |Weekly mean air temperature at 2 meters                                                         |ERA5 reanalysis, then the [MRI-AGCM3-2-S](https://www.wdc-climate.de/ui/cmip6?input=CMIP6.HighResMIP.MRI.MRI-AGCM3-2-S.highresSST-present) projection, via the OpenMeteo [Historical Weather](https://open-meteo.com/en/docs/historical-weather-api) and [Climate Change](https://open-meteo.com/en/docs/climate-api) APIs|
|temp_mean_12w                |0                    |12-week rolling mean of `temperature_2m_mean`                                                   |ERA5 reanalysis, then the [MRI-AGCM3-2-S](https://www.wdc-climate.de/ui/cmip6?input=CMIP6.HighResMIP.MRI.MRI-AGCM3-2-S.highresSST-present) projection, via the OpenMeteo [Historical Weather](https://open-meteo.com/en/docs/historical-weather-api) and [Climate Change](https://open-meteo.com/en/docs/climate-api) APIs|
|temp_anom                    |0                    |Standardized anomaly of `temperature_2m_mean` from the country's week-of-year climatology       |ERA5 reanalysis, then the [MRI-AGCM3-2-S](https://www.wdc-climate.de/ui/cmip6?input=CMIP6.HighResMIP.MRI.MRI-AGCM3-2-S.highresSST-present) projection, via the OpenMeteo [Historical Weather](https://open-meteo.com/en/docs/historical-weather-api) and [Climate Change](https://open-meteo.com/en/docs/climate-api) APIs|
|precipitation_sum            |0, 8, 12, 16         |Weekly total precipitation                                                                      |ERA5 reanalysis, then the [MRI-AGCM3-2-S](https://www.wdc-climate.de/ui/cmip6?input=CMIP6.HighResMIP.MRI.MRI-AGCM3-2-S.highresSST-present) projection, via the OpenMeteo [Historical Weather](https://open-meteo.com/en/docs/historical-weather-api) and [Climate Change](https://open-meteo.com/en/docs/climate-api) APIs|
|precip_sum_12w               |0                    |12-week rolling total of `precipitation_sum`                                                    |ERA5 reanalysis, then the [MRI-AGCM3-2-S](https://www.wdc-climate.de/ui/cmip6?input=CMIP6.HighResMIP.MRI.MRI-AGCM3-2-S.highresSST-present) projection, via the OpenMeteo [Historical Weather](https://open-meteo.com/en/docs/historical-weather-api) and [Climate Change](https://open-meteo.com/en/docs/climate-api) APIs|
|precip_anom                  |0, 8, 12             |Standardized anomaly of `precipitation_sum` from the country's week-of-year climatology         |ERA5 reanalysis, then the [MRI-AGCM3-2-S](https://www.wdc-climate.de/ui/cmip6?input=CMIP6.HighResMIP.MRI.MRI-AGCM3-2-S.highresSST-present) projection, via the OpenMeteo [Historical Weather](https://open-meteo.com/en/docs/historical-weather-api) and [Climate Change](https://open-meteo.com/en/docs/climate-api) APIs|
|relative_humidity_2m_mean    |0                    |Weekly mean relative humidity at 2 meters                                                       |ERA5 reanalysis, then the [MRI-AGCM3-2-S](https://www.wdc-climate.de/ui/cmip6?input=CMIP6.HighResMIP.MRI.MRI-AGCM3-2-S.highresSST-present) projection, via the OpenMeteo [Historical Weather](https://open-meteo.com/en/docs/historical-weather-api) and [Climate Change](https://open-meteo.com/en/docs/climate-api) APIs|
|soil_moisture_0_to_10cm_mean |0, 16                |Weekly mean soil moisture (0 to 7 cm in ERA5, 0 to 10 cm in the projection)                     |ERA5 reanalysis, then the [MRI-AGCM3-2-S](https://www.wdc-climate.de/ui/cmip6?input=CMIP6.HighResMIP.MRI.MRI-AGCM3-2-S.highresSST-present) projection, via the OpenMeteo [Historical Weather](https://open-meteo.com/en/docs/historical-weather-api) and [Climate Change](https://open-meteo.com/en/docs/climate-api) APIs|
|soil_moisture_anom           |16                   |Standardized anomaly of soil moisture from the country's week-of-year climatology               |ERA5 reanalysis, then the [MRI-AGCM3-2-S](https://www.wdc-climate.de/ui/cmip6?input=CMIP6.HighResMIP.MRI.MRI-AGCM3-2-S.highresSST-present) projection, via the OpenMeteo [Historical Weather](https://open-meteo.com/en/docs/historical-weather-api) and [Climate Change](https://open-meteo.com/en/docs/climate-api) APIs|
|spei_approx                  |12                   |Approximate SPEI: precipitation minus FAO reference evapotranspiration, standardized by country |ERA5 reanalysis, then the [MRI-AGCM3-2-S](https://www.wdc-climate.de/ui/cmip6?input=CMIP6.HighResMIP.MRI.MRI-AGCM3-2-S.highresSST-present) projection, via the OpenMeteo [Historical Weather](https://open-meteo.com/en/docs/historical-weather-api) and [Climate Change](https://open-meteo.com/en/docs/climate-api) APIs|
|emdat_flood_prob             |0                    |Modeled probability that a flood recorded in EM-DAT is active in the country that week          |Binomial GAM fitted to [EM-DAT](https://www.emdat.be/) flood records (`impute_flood_probability()`)              |
|emdat_flood_prob_12w_max     |0                    |12-week rolling maximum of `emdat_flood_prob`                                                   |Binomial GAM fitted to [EM-DAT](https://www.emdat.be/) flood records (`impute_flood_probability()`)              |
|emdat_flood_prob_anom        |0, 4, 8, 12, 16, 20  |`emdat_flood_prob` minus its country mean over the EM-DAT record                                |Binomial GAM fitted to [EM-DAT](https://www.emdat.be/) flood records (`impute_flood_probability()`)              |
|ENSO34                       |0, 8, 12, 16, 24, 36 |El Niño Southern Oscillation, Niño3.4 region (central Pacific)                                  |[NOAA](https://psl.noaa.gov/enso/) observations and [NMME](https://www.cpc.ncep.noaa.gov/products/NMME/) forecasts|
|ENSO4                        |0, 4, 8, 12, 16, 28  |El Niño Southern Oscillation, Niño4 region (western-central Pacific)                            |[NOAA](https://psl.noaa.gov/enso/) observations and [NMME](https://www.cpc.ncep.noaa.gov/products/NMME/) forecasts|
|cos_annual                   |0                    |Cosine of the week of the year with an annual period (52.18 weeks)                              |Calendar                                                                                                         |
|cos_biannual                 |0                    |Cosine of the week of the year with a semi-annual period (26.09 weeks)                          |Calendar                                                                                                         |





#### Deep learning neural network model

As mentioned above, we model environmental suitability $\psi_{jt}$ using a Long Short-Term Memory (LSTM) Recurrent Neural Network (RNN) model, developed with [`keras3`](https://cran.r-project.org/package=keras3) and TensorFlow in R (`est_suitability()`, architecture `lstm_v2_hierarchical_film`) as a single network fitted jointly to all 40 countries. Environmental suitability, $\psi_{jt}$, is modeled as a function of the hidden state $h_t$ and the bias term $b_h$. Specifically, $\psi_{jt}$ is defined by a sigmoid activation function applied to the linear combination of the hidden state $h_t$ and the bias $b_h$, where $h_t$ is given by the 3 layers of the LSTM model:

\begin{equation}
\psi_{jt} \sim \text{Sigmoid}(w_h \cdot h_t + b_h)
(\#eq:psi)
\end{equation}

\begin{equation}
h_t = \text{LSTM}\big(\text{temperature}_{jt}, \ \text{precipitation}_{jt}, \ \text{ENSO}_{t}, \dots \big)
\end{equation}

In this formulation, $h_t$ represents the hidden state generated by the LSTM network from the 13 most recent weeks of the 38 covariates (input variables such as temperature, precipitation, and ENSO conditions), $w_h$ is the vector of output weights, and $b_h$ is a bias term added to the output of the hidden state transformation. We standardize each covariate by its mean and standard deviation over the training weeks. The three stacked LSTM layers have 128, 64 and 32 units, and the 32 values of the last layer form a climate response shared by all countries. Before the output layer, we rescale and shift each of these values by amounts learned for the location's region and then for its country (feature-wise linear modulation, FiLM; [Perez et al. 2018](https://doi.org/10.1609/aaai.v32i1.11671)), so $h_t$ is the hidden state after this modulation. The rescaling factors are bounded between 0 and 2, and the country terms are deviations from the region's that start at zero and are shrunk toward zero by an L2 penalty of 0.1, so countries with little data essentially take their region's modulation. The five regions are a similarity-network-fusion clustering of the 40 countries (`region_map = "snf_k5"`), broadly southern, eastern (with the Democratic Republic of the Congo), coastal West African, Sahelian and far-western, and central African groups.

We fit the network to a continuous measure of reported incidence rather than to a binary outbreak indicator (`target_D_rate_per_country_floored`, computed by `compile_suitability_data()`). For each country and week, the target is the logarithm of one plus the number of reported cases per 100,000 population, divided by the same quantity at the country's 99th-percentile weekly rate and capped at 1. The 99th percentile is taken over the country's directly reported weeks, leaving out AI-extracted and imputed weeks, and is floored at the rate equivalent to 5 cases per week. On this scale 0 is a week without reported cases and 1 a week at or above that anchor, and $\psi_{jt}$ is the model's prediction of the target. Weeks without a case report have no target and are left out of training. The loss is the binary cross-entropy between the network output and the target. We weight weeks with and without reported cases to contribute equally to the loss (in the shipped fit about two thirds of the training weeks have no cases), and multiply each week's weight by the confidence weight of its surveillance record (1 for counts reported directly by WHO, JHU and supplementary sources, and less for AI-extracted counts and for reconstructed and imputed weeks), rescaled so that the total weight is unchanged.

We train the network with expanding-window rolling-origin cross-validation, which validates strictly forward in time. The shipped fit has 12 origins, six months apart from 10 December 2020 to 10 June 2026 (a monthly grid over the second half of the fitting window, thinned to every sixth origin). At each origin the network is trained on the weeks up to the origin and validated on the five months that begin four weeks after it; the four-week gap is an embargo between the last training target and the first validation target. Training at each origin runs for up to 200 epochs and stops early when the validation loss has not improved for 10 epochs, keeping the best weights. We then train the final network on the whole fitting window for the median best epoch across origins, without early stopping (3 to 10 epochs across the seeds of the shipped fit). The optimizer is Adam with a learning rate of 0.001, which during cross-validation is halved after 8 epochs without improvement (down to $10^{-6}$), on batches of 128 windows; regularization is an L2 penalty of 0.0005 on the input weights of the LSTM layers and of 0.0001 on the learned region terms, dropout of 0.3 after each LSTM layer and recurrent dropout of 0.1.

We run the whole procedure, cross-validation and final fit, for 10 random seeds (11, 22, ..., 110). Each seed's weekly predictions are bounded to $[0.01, 0.99]$, carried forward to days and smoothed on the logit scale with a LOESS (span 0.025, local quadratic) to give a more stable value of $\psi_{jt}$, and we combine the ten smoothed series by their median on the logit scale. The spread across seeds is kept as a diagnostic (columns `q025` to `q975` of the prediction files), not as a prediction interval.

Finally, we correct the level and contrast of each country's series without retraining the network (`calibrate_psi_predictions()`). For each country, we regress the logit of the target on the logit of the pooled, smoothed prediction by least squares over the country's outbreak weeks (weeks with a positive target) in the fitting window, and apply the fitted slope and intercept on the logit scale to the whole series. The correction is guarded: a country with fewer than 8 outbreak weeks, too little variation in its prediction or a rank-deficient fit keeps the uncorrected series (the identity map); the slope is bounded to $[0.25, 4]$ and the intercept to $[-4, 4]$; a map that would more than double the series' standard deviation on the logit scale is blended toward the identity until it about doubles it; and a map whose bounded slope is below 0.5, which would shrink that standard deviation to less than half, is not applied and the country keeps the identity map. In the shipped series 20 countries carry a fitted map and 6 a blended one, with slopes from 0.77 to 2.02 between them, and 14 keep the identity: 11 under the first of these guards and 3 (the Central African Republic, Eritrea and Uganda) because their fitted slope is below 0.5. The slope rule is a cutoff rather than a test that the slope is identified, so a country near it can change class between refits: Togo's slope fell below 0.5 in one refit made in 2026 and is 1.10 in the shipped series. This correction is part of the shipped $\psi_{jt}$; it is distinct from the calibration of $\psi^{\ast}_{jt}$ within the transmission model described below.

The lower bound of 0.01 on each seed's prediction binds often. In the shipped series $\psi_{jt}$ sits at that floor, or in a corrected country at the value its map gives the floor, on 34% of location-days, and it is exactly 0.01 on 23% of them. In Burkina Faso and Senegal it is 0.01 on every day, so suitability is constant there and carries no timing ($\beta_{jt}^{\text{env}} = \beta_{j0}^{\text{env}}$ in Equation \@ref(eq:beta2)), and Guinea, Guinea-Bissau, Mauritania, the Gambia and Mali are at the floor on more than 80% of days.

After model training, we predict environmental suitability $\psi_{jt}$ at every time step for each location. The shipped series (MOSAIC-pkg `model/input/pred_psi_suitability_day.csv`, with the manifest `model/input/psi_suitability_config.json`) is fitted to the weekly record from 1 January 2015 to 19 November 2026, the midpoint of the last week of surveillance, and predicts $\psi_{jt}$ from 1 January 2018 to 1 July 2027, the window of the default configuration and the last day with values for every ENSO index; its final 32 weeks, after the fitting window, are a forecast. The default configuration carries it unchanged as `psi_jt`. Its provenance (training panel, ENSO input, scripts, checksums and repository revisions) is recorded in MOSAIC-data `processed/psi_provenance/v1.9.0_E/` and summarized in MOSAIC-pkg `model/README_psi_provenance.md`. Predictions for an example country, Mozambique, are compared with its reported cases in Figure \@ref(fig:psi-prediction-data), and predictions for all model locations are shown in Figure \@ref(fig:psi-prediction-countries).

*Note that $\psi_{jt}$ is a weak signal out of sample. On the held-out cross-validation windows of an earlier fit with the same model and settings (to the surveillance record of September 2026), a quasi-binomial regression of the target on the logit of the uncorrected network output, over all weeks, has a median slope of 0.34 across the 26 countries with at least five outbreak and five quiet weeks, against 1.15 in sample, where a calibrated predictor would have a slope of 1: out of sample, the series swings about three times more on the logit scale than the target supports. The out-of-sample value of the per-country correction is unproven. Most of its slopes are above 1 (23 of the 26 in the shipped series, and about 2 for the blended maps), so it steepens a series that is already too steep out of sample, and in a forward-chaining check on those windows the uncorrected series scored better than the fitted corrections (see [known limitations](#known-limitations)). Even these windows are not a strict forecast test, because they share target anchors, covariate scaling, climate anomalies and a flood model computed over the whole record. When suitability is estimated retrospectively (a fitting cutoff earlier than the end of the surveillance record, e.g. for forecast cross-validation), the default target is scaled by anchors computed over the whole data panel unless the panel was compiled with a matching anchor cutoff, so out-of-sample skill measured from such a fit is optimistic; the frozen `lstm_v1_legacy` path is never leak-free for a retrospective cutoff. The shipped series, fitted up to the end of surveillance, is not affected.*

*Also note that the shipped series can be reproduced statistically but not exactly. When it was fitted, Keras drew the seeds of its weight initializers and dropout from Python's unseeded `random` module, so the seeds 11 to 110 did not determine the fit. `est_suitability()` seeds them with `keras3::set_random_seed()`, so that a seed gives the same fit with the same TensorFlow thread configuration, but this cannot recover the shipped fit. A replicate of it with ten other seeds (121 to 220) agrees with it from 2023 onward at a median per-location correlation of 0.945 and a median per-location mean absolute difference of 0.026. We therefore recommend reading $\psi_{jt}$ as a weak, climate-driven indicator of the timing of reported transmission, not as a forecast of cases.*

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/suitability_cases_MOZ} 

}

\caption{Reported cases (top) and the shipped environmental suitability series $\psi_{jt}$ (bottom) for Mozambique, from 2018 to the end of the model window (1 July 2027). Values after the dashed line, Mozambique's last reported case (8 October 2026), are shown in orange.}(\#fig:psi-prediction-data)
\end{figure}

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/suitability_by_country} 

}

\caption{Weekly environmental suitability $\psi_{jt}$ for all countries in the MOSAIC framework from 2021, from the shipped suitability fit. Orange lines show predictions after the end of its fitting window (19 November 2026).}(\#fig:psi-prediction-countries)
\end{figure}

#### Calibration of suitability to surveillance ($\psi^{\ast}_{jt}$)

The suitability series $\psi_{jt}$ captures the climate-driven *potential* for *V. cholerae* survival and transmission, but the relationship between this potential and the observed surveillance signal varies by location. In some countries epidemics peak shortly after suitability peaks, while in others there is a lag of several weeks; in some countries the climate-driven seasonality is sharper than the cholera-case signal, while in others it is flatter. Fitting a separate LSTM to each country's case record would overfit the sparse surveillance data, so within the calibration of the transmission model we instead apply a per-location *logit affine calibration* with an optional time offset and causal exponential moving average:

\begin{equation}
\psi^{\ast}_{jt} = z_{\psi^{\ast},j}\, \sigma\!\big(a_{\psi^{\ast},j}\, \text{logit}\big(\psi_{j,\,t - k_{\psi^{\ast},j}}\big) + b_{\psi^{\ast},j}\big) + (1 - z_{\psi^{\ast},j})\, \psi^{\ast}_{j,t-1},
(\#eq:psi-star)
\end{equation}

where $\sigma(\cdot)$ is the logistic function and $\text{logit}(\cdot)$ its inverse. Equivalently, in odds-space the affine step is $\text{odds}^{\ast}_t = e^{b_{\psi^{\ast},j}} \cdot (\text{odds}_t)^{a_{\psi^{\ast},j}}$, so $a_{\psi^{\ast},j} > 1$ sharpens peaks and $a_{\psi^{\ast},j} < 1$ flattens them, while $b_{\psi^{\ast},j}$ shifts the baseline odds up or down. Each location has its own four calibration parameters, with the following priors:

$$
\begin{aligned}
a_{\psi^{\ast},j} \ \sim\ & \text{Truncnorm}(1,\ 1,\ 0,\ \infty),\\
b_{\psi^{\ast},j} \ \sim\ & \mathcal{N}(1,\ 2.5),\\
z_{\psi^{\ast},j} \ \sim\ & \text{Beta}(2,\ 1),\\
k_{\psi^{\ast},j} \ \sim\ & \text{Truncnorm}(0,\ 25,\ -90,\ 90).
\end{aligned}
(\#eq:psi-star-priors)
$$

The one exception is Mozambique, whose time-offset prior, carried over from an earlier calibration, is $\text{Truncnorm}(-5,\ 20,\ -90,\ 90)$. The shape prior is centred on the identity transformation $a_{\psi^{\ast},j} = 1$; the offset prior is centred at $+1$ (baseline odds multiplied by $e \approx 2.7$), which raises the generally low level of $\psi_{jt}$ and so moves the environmental decay rate of Equation \@ref(eq:delta), which reads $\psi^{\ast}_{jt}$ on its absolute level, off the $\text{days}_{\text{short}}$ floor (the level largely cancels in Equation \@ref(eq:beta2), which uses $\psi^{\ast}_{jt}$ relative to its mean), while its standard deviation of 2.5 allows the odds to shift by a further factor of approximately $e^{2.5} \approx 12$ in either direction; the smoothing prior $z_{\psi^{\ast},j} \sim \text{Beta}(2, 1)$ has its mode at $z = 1$ (no smoothing) and discourages aggressive over-smoothing during [staged calibration](#staged-calibration); and the time offset $k_{\psi^{\ast},j}$ permits both a forward lag of up to 90 days (e.g. epidemics that trail suitability) and a backward advance of up to 90 days (e.g. epidemics that precede suitability peaks). The calibrated quantity $\psi^{\ast}_{jt}$ enters the model wherever $\psi_{jt}$ would otherwise be used (Equations \@ref(eq:beta2) and \@ref(eq:delta)). Note that the calibration can also flatten $\psi^{\ast}_{jt}$: as $a_{\psi^{\ast},j} \to 0$ or $z_{\psi^{\ast},j} \to 0$ the calibrated series loses the timing of $\psi_{jt}$, so a fitted model may make little use of the suitability signal. A diagnostic plot comparing $\psi_{jt}$ and $\psi^{\ast}_{jt}$ for each location is produced by `plot_psi_star_diagnostic()` in the calibration pipeline.

In the implementation (`calc_psi_star()`), the offset $k_{\psi^{\ast},j}$ is rounded to whole days, $\psi_{jt}$ is bounded to $[10^{-6}, 1 - 10^{-6}]$ before the logit, and the days at the edge of the series that the offset leaves without a value take the nearest calibrated value. The transform is applied to a configuration when its parameters are sampled (`sample_parameters()`), whenever any of the four parameters is sampled or differs from the identity ($a_{\psi^{\ast},j} = 1$, $b_{\psi^{\ast},j} = 0$, $z_{\psi^{\ast},j} = 1$, $k_{\psi^{\ast},j} = 0$). A sampled configuration is marked as calibrated (field `psi_star_applied`), and sampling never applies the transform to it a second time. The engine itself reads `psi_jt` as given, so running the default configuration directly with `run_simulation()` uses the uncalibrated $\psi_{jt}$, although its pinned offset $b_{\psi^{\ast},j} = 1$ is not the identity, while every configuration sampled from it uses $\psi^{\ast}_{jt}$.


### Infectious dose ($\kappa$) {#infectious-dose-kappa}

The half-saturation constant $\kappa$ in Equation \@ref(eq:foi-environment) is the dose at which the environmental hazard reaches half its maximum. In the engine the dose is the per-capita load $W_{jt}/N_{jt}$ (cells in the reservoir per resident), not a water concentration, so the volunteer infectious-dose (ID$_{50}$) studies below anchor the *scale* of $\kappa$ rather than defining it directly; the residual conversion between cells per resident and cells per mL of ingested water is absorbed into the shedding rates $\zeta_1, \zeta_2$ (see [Shedding of *V. cholerae*](#sec:shedding)). Historical cholera transmission models have fixed $\kappa = 10^6$ cells, a value traceable to the unbuffered water-only volunteer studies of [Hornick et al. 1971](https://pubmed.ncbi.nlm.nih.gov/5286453/) and adopted by convention in subsequent modelling work (e.g. [Hartley et al. 2006](https://journals.plos.org/plosmedicine/article?id=10.1371/journal.pmed.0030007)). Modern re-analyses of buffered-exposure volunteer studies — in which sodium bicarbonate neutralises gastric acid, mimicking endemic exposure through food or contaminated water — support a lower central estimate near $10^5$ CFU with substantial between-study heterogeneity.

To reflect this evidence base we compiled a meta-analysis of 13 published infectious-dose estimates spanning four types of source: direct human-volunteer challenge studies, Beta-Poisson QMRA fits, expert-review summaries, and conventional modelling values. The volunteer challenge studies (Hornick et al. 1971, [Cash et al. 1974](https://doi.org/10.1093/infdis/129.1.45), Levine et al. 1981, [Levine et al. 1988](https://doi.org/10.1016/S0140-6736(88)90120-1), Tacket et al. 1999) provide the strongest primary evidence; QMRA syntheses ([Haas, Rose & Gerba 1999](https://www.wiley.com/en-us/Quantitative+Microbial+Risk+Assessment-p-9780471183976)) and expert reviews ([Kaper et al. 1995](https://doi.org/10.1128/cmr.8.1.48), [Nelson et al. 2009](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/)) provide supporting summaries; and conventional modelling values ([Codeço 2001](https://doi.org/10.1186/1471-2334-1-1), [Hartley et al. 2006](https://journals.plos.org/plosmedicine/article?id=10.1371/journal.pmed.0030007)) capture the values adopted in the cholera-transmission literature. Each source is weighted by its evidentiary quality and relevance to the endemic, buffered-exposure context: direct volunteer challenge studies receive a weight of 1.0, while expert reviews and QMRA syntheses receive weights between 0 and 0.5 (the modelling-convention values and the unbuffered water-only arm of Hornick et al. 1971 receive zero weight, so eight of the 13 estimates contribute to the fit). A weighted lognormal is then fit by maximum-likelihood on the log10 scale:

$$
\kappa \sim \text{Lognormal}(11.77,\ 1.82).
(\#eq:kappa)
$$

The resulting prior has a median of approximately $1.3 \times 10^5$ CFU and a 95% credible interval of approximately $3.6 \times 10^3$ to $4.6 \times 10^6$ CFU (Figure \@ref(fig:kappa-prior)). This is consistent with the lower modern-era central estimate while preserving the order-of-magnitude uncertainty that the volunteer-study literature genuinely reflects. Note that $\kappa$ is **pinned at $10^6$ rather than sampled** by default in calibration (`sample_kappa = FALSE`; $10^6$ is the value in the default configuration). The prevalence at which the environmental hazard then saturates depends on the shedding rates, the decay rate and WASH coverage as much as on $\kappa$ (see [Transmission dynamics](#transmission-dynamics)). The prior of Equation \@ref(eq:kappa) is retained as the literature record and for sensitivity runs that sample $\kappa$.

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/kappa_prior} 

}

\caption{Prior distribution for the environmental half-saturation constant $\kappa$, anchored on the *V. cholerae* dose at which the per-contact probability of infection is 50\%. Points and bars show the 13 literature anchors and their reported bounds; the lognormal fit (solid line) is weighted by evidentiary quality, with direct human-volunteer challenge studies receiving the highest weight.}(\#fig:kappa-prior)
\end{figure}


### Shedding of *V. cholerae* {#sec:shedding}

The rate at which infected individuals shed *Vibrio cholerae* into the environment is a critical factor influencing cholera transmission dynamics. Shedding rates vary widely depending on the severity of infection, the host immune response, and environmental conditions. To reflect this heterogeneity, the model distinguishes between two types of infected individuals:

- Symptomatic individuals ($I_1$), who tend to shed substantially more bacteria for longer due to more severe gastrointestinal symptoms;
- Asymptomatic individuals ($I_2$), who shed less per capita and for a shorter period of time, but may contribute significantly to environmental contamination due to their larger numbers.

According to the modeling study done by  [Fung et al. (2014)](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3926264/), estimates of *V. cholerae* shedding across the population can range from 0.01 to 10 cells per mL per person per day. However, this estimate does not fully capture the range of possible shedding that can occur depending on the type of infection. In contrast, [Nelson et al. (2009)](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/) report that individuals may shed between $10^3$ $\text{cells}~\text{g}^{-1}~\text{stool}$ in asymptomatic cases and up to $10^{12}$ $\text{cells}~\text{g}^{-1}~\text{stool}$ in severe symptomatic infections, implying that symptomatic individuals may shed several orders of magnitude more bacteria into the environment per day than asymptomatic individuals.

The shedding-rate parameters $\zeta_1$ and $\zeta_2$ enter the environmental reservoir update as cells deposited per infected person per day (see Equation \@ref(eq:system)). The reservoir $W$ tracks absolute *V. cholerae* cells and the dose-response is applied to the per-capita load $W/N$, so $\kappa$ is expressed in cells per resident. Shedding can equally be specified as a concentration ($\text{cells}~\text{mL}^{-1}~\text{person}^{-1}~\text{day}^{-1}$): under the assumption that watery stool has approximately the density of water, the two specifications differ only by whether the daily stool-volume integral is absorbed into $\zeta_k$ or left implicit.

With the absolute reservoir $W$ in the dose-response, the literature shedding rates would saturate $W/(\kappa + W)$ near unity from a single symptomatic shedder over the whole joint prior of $\kappa$ and $\zeta_1$, so that neither parameter (nor $\beta_{j0}^{\text{env}}$) could be identified. The per-capita dose $W/N$ of Equation \@ref(eq:foi-environment) restores density dependence, but it does not make $W/N$ a water concentration: cells per resident and cells per mL differ by a conversion that stays absorbed into $\zeta_k$, which is why $\kappa$ is pinned by default. Even with the per-capita dose, the environmental hazard is saturated through most outbreaks at the prior median of $\zeta_1$ (see [Transmission dynamics](#transmission-dynamics)), so joint identifiability of $\zeta_1$, $\beta_{j0}^{\text{env}}$ and $\kappa$ should still be inspected in the marginal-posterior diagnostics before strong conclusions are drawn from the environmental component of the force of infection.

To set priors that span the genuine biological range, we performed a literature meta-analysis. For $\zeta_1$ we assembled 16 per-person-per-day anchors from nine publications that report *V. cholerae* concentrations in cholera stool or shedding rates used in models (e.g. [Nelson et al. 2009](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/), [Harris et al. 2012](https://www.sciencedirect.com/science/article/pii/S014067361260436X), [Kaper et al. 1995](https://doi.org/10.1128/cmr.8.1.48), [Merrell et al. 2002](https://www.nature.com/articles/nature00778)), converting each stool concentration to a daily rate with time-averaged stool volumes for severe ($4~\text{L}~\text{day}^{-1}$), moderate ($2~\text{L}~\text{day}^{-1}$), and mild ($0.3~\text{L}~\text{day}^{-1}$) infections; time-averaged rather than peak volumes are used because $\gamma_1$ already sets the duration of shedding. Each anchor is weighted by its evidentiary quality and relevance, from 1 for the two primary measurements of severe stool down to 0.1 for some expert reviews and modelling conventions, and a weighted lognormal is fitted by maximum likelihood on the log10 scale. Thirteen anchors enter the fit; two severity-weighted pools of the severe, moderate and mild anchors (an endemic mix of 20% severe, 40% moderate and 40% mild, consistent with [Harris et al. 2012](https://www.sciencedirect.com/science/article/pii/S014067361260436X), and an outbreak mix) and an early calibration posterior are shown for comparison only, since the pools would count the same anchors twice. For $\zeta_2$ the evidence base is thin (essentially [Nelson et al. 2009](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/) and the [Kaper et al. 1995](https://doi.org/10.1128/cmr.8.1.48) expert review); the prior therefore applies a hard floor of $\sigma_{\log} \ge 2$ to honestly reflect that only one primary source contributes.

Rather than treating $\zeta_1$ and $\zeta_2$ as independent draws --- which can produce samples with $\zeta_1 < \zeta_2$ contrary to biology --- we sample $\zeta_1$ together with a shedding ratio $\zeta_{\text{ratio}} = \zeta_1 / \zeta_2$ and derive $\zeta_2$ algebraically. The ratio prior is the *direct channel*: a lognormal fitted to published symptomatic-to-asymptomatic ratios such as the household transmission odds ratio of [Smith et al. 2026](https://doi.org/10.64898/2026.01.09.26343785) (approximately 1.6), the paired stool concentrations of [Nelson et al. 2009](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/) (approximately $10^5$), and modelling anchors from [Chao et al. 2011](https://doi.org/10.1073/pnas.1102149108) and [Finger et al. 2018](https://journals.plos.org/plosmedicine/article?id=10.1371/journal.pmed.1002509). A *derived channel* (the closed-form ratio of the independent $\zeta_1$ and $\zeta_2$ lognormals) and its precision-weighted combination with the direct channel are computed for comparison but not used, because the combined median (approximately $2 \times 10^5$) overstates the ratio relative to the household-transmission and modelling evidence. The untruncated direct channel places about 16% of its mass below 1, inherited from the Smith et al. interval, which is a transmission odds ratio rather than a per-day shedding ratio; since symptomatic stool carries several orders of magnitude more vibrios than asymptomatic carriage ([Nelson et al. 2009](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/), [Kaper et al. 1995](https://doi.org/10.1128/cmr.8.1.48)), the prior is truncated below at 1 so that $\zeta_2 \le \zeta_1$ for every draw. The resulting priors are:

$$
\begin{aligned}
\zeta_1 \ \sim \ &\text{Lognormal}(25.65,\ 2.46) \quad \text{(symptomatic shedding)},\\
\zeta_{\text{ratio}} \ \sim \ &\text{Lognormal}(4.31,\ 4.39)\ \text{truncated to}\ [1, \infty) \quad \text{(symptomatic-to-asymptomatic ratio)},\\
\zeta_2 \ = \ & \zeta_1 \,/\, \zeta_{\text{ratio}} \quad \text{(asymptomatic shedding, derived)}.
\end{aligned}
(\#eq:shedding)
$$

The medians of these priors correspond to approximately $1.4 \times 10^{11}$ *V. cholerae* cells per symptomatic person per day and a ratio of approximately 185 between symptomatic and asymptomatic shedding (95% interval approximately 1.4 to $5.7 \times 10^5$; the Lognormal parameters are those of the untruncated distribution, whose median is approximately 75), giving a derived median of approximately $6.6 \times 10^8$ cells per asymptomatic person per day (Figures \@ref(fig:zeta1-prior) and \@ref(fig:zeta-ratio-prior)). These central values are anchored to the volumetric scale of *V. cholerae* shedding observed in clinical studies. The 95% credible intervals span the full range of values reported across the studies in the table below.

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/zeta_1_prior} 

}

\caption{Prior distribution for the symptomatic shedding rate $\zeta_1$ (cells per symptomatic person per day, log scale). The lognormal fit is weighted by the evidentiary quality of each anchor; the anchors are per-person-per-day rates derived from *V. cholerae* stool concentrations and time-averaged stool volumes, or taken from modelling studies. Points and bars show the 16 anchors, from nine publications, and their bounds; the three faded anchors (two severity-weighted pools and an early calibration posterior) are shown for comparison and do not enter the fit.}(\#fig:zeta1-prior)
\end{figure}

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/zeta_ratio_prior} 

}

\caption{Prior distribution for the symptomatic-to-asymptomatic shedding ratio $\zeta_{\text{ratio}} = \zeta_1 / \zeta_2$. The prior used in calibration is the direct literature channel (from household-transmission, paired-stool and modelling studies), truncated below at 1. The derived channel (the closed-form ratio of the $\zeta_1$ and $\zeta_2$ marginal lognormals) and the precision-weighted combined channel are shown for comparison only.}(\#fig:zeta-ratio-prior)
\end{figure}

Table \@ref(tab:shedding-estimates) summarizes key published estimates and assumptions regarding *V. cholerae* and related bacterial shedding rates.

<div id="shedding-table"></div>
| Value(s)           | Units                                                | Infection     | Description                                                              | Source                       |
|--------------------|------------------------------------------------------|---------------|---------------------------------------------------------------------------|------------------------------|
| $10^3$             | $\text{cells}~\text{g}^{-1}~\text{stool}$            | Asymptomatic  | Approx. 1 day of shedding at ~10³ vibrios per gram of stool              | [Mosley et al. (1968)](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC2554681/) |
| $10^6$--$10^9$     | $\text{cells}~\text{g}^{-1}~\text{stool}$            | NA            | Number of fecal coliform indicator bacteria in human feces               | [Feachem et al. (1983)](https://documents.worldbank.org/en/publication/documents-reports/documentdetail/en/704041468740420118) |
| $1$--$100$         | $\text{cells}~\text{mL}^{-1}~\text{person}^{-1}~\text{day}^{-1}$ | All          | Point estimate of 10; range 1–100 used in sensitivity analysis           | [Codeço (2001)](https://doi.org/10.1186/1471-2334-1-1) |
| $10$               | $\text{cells}~\text{mL}^{-1}~\text{person}^{-1}~\text{day}^{-1}$ | All          | Assumed shedding rate used in epidemic model incorporating hyperinfectivity | [Hartley et al. (2006)](https://journals.plos.org/plosmedicine/article?id=10.1371/journal.pmed.0030007) |
| $\leq 10^5$        | $\text{cells}~\text{g}^{-1}~\text{stool}$            | Asymptomatic  | No symptoms; low-level shedding of vibrios                               | [Nelson et al. (2009)](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/) |
| $\leq 10^8$        | $\text{cells}~\text{g}^{-1}~\text{stool}$            | Mild          | Diarrhoea with moderate vibrios in stool                                 | [Nelson et al. (2009)](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/) |
| $10^7$--$10^9$     | $\text{cells}~\text{g}^{-1}~\text{stool}$            | Severe        | Vomiting and profuse diarrhoea with high shedding                        | [Nelson et al. (2009)](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/) |
| $10^{10}$--$10^{12}$ | $\text{cells}~\text{L}^{-1}~\text{stool}$          | Severe        | Concentration in rice water stool from symptomatic individuals           | [Nelson et al. (2009)](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/) |
| $0.01$--$10$       | $\text{cells}~\text{mL}^{-1}~\text{person}^{-1}~\text{day}^{-1}$ | All          | Reported as general estimate across all infections                       | [Fung (2014)](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3926264/) |
| $10$--$100$        | $\text{cells}~\text{mL}^{-1}~\text{person}^{-1}~\text{day}^{-1}$ | All          | Represents shedding rates in two distinct sub-populations                | [Njagarah & Nyabadza (2014)](https://doi.org/10.1016/j.amc.2014.05.036) |

Table: (\#tab:shedding-estimates) Published estimates and assumptions of the shedding rate of V. cholerae and related bacteria.

### Recovery rates

The recovery rates in the MOSAIC model are defined as the inverse of the shedding duration for infected individuals. This reflects the period during which individuals contribute to the environmental load of *Vibrio cholerae* and to onward transmission, regardless of the severity of clinical symptoms. The model distinguishes between two compartments with substantially different shedding durations.

**Symptomatic individuals ($\gamma_1$).**

Individuals in the $I_1$ compartment experience acute watery diarrhoea and shed large quantities of *V. cholerae* over an extended infectious period. Clinical reviews place the typical symptomatic shedding duration at approximately one to two weeks ([Nelson et al. 2009](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/), [Harris et al. 2012](https://doi.org/10.1016/S0140-6736(12)60436-X), [Kaper et al. 1995](https://doi.org/10.1128/cmr.8.1.48)). To preserve this central estimate while admitting the genuine variability across cases, we fit a lognormal prior on the per-day recovery rate with median corresponding to a 10-day shedding duration:

$$
\gamma_1 \sim \text{Lognormal}(-2.303,\ 0.5) \ \ \text{day}^{-1}
\quad (\text{median duration} \approx 10 \ \text{days, 95\% CI} \approx 4\text{--}26 \ \text{days}).
$$

**Asymptomatic individuals ($\gamma_2$).**

Individuals in the $I_2$ compartment do not present clinically and shed *V. cholerae* for a substantially shorter period. The verbatim observation of [Nelson et al. 2009](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/) is that "asymptomatic patients typically shed vibrios for only one day at approximately $10^3$ vibrios per gram of stool", and the corroborating reviews ([Kaper et al. 1995](https://doi.org/10.1128/cmr.8.1.48), Mosley et al. 1968) place asymptomatic shedding in the range of approximately one to a few days. We therefore set the asymptomatic recovery rate to a lognormal prior with median corresponding to a 2-day shedding duration:

$$
\gamma_2 \sim \text{Lognormal}(-0.693,\ 0.4) \ \ \text{day}^{-1}
\quad (\text{median duration} \approx 2 \ \text{days, 95\% CI} \approx 1\text{--}4 \ \text{days}).
$$

The two priors encode the empirical pattern that symptomatic infections shed for substantially longer than asymptomatic infections, even though the latter outnumber the former: the cumulative *per-infection* environmental load is approximately $\zeta_1/\gamma_1$ for symptomatic and $\zeta_2/\gamma_2$ for asymptomatic, so the differences in $\zeta$ and $\gamma$ work in the same direction and reinforce the dominance of severe cases in the environmental signal. The combined effective removal rate $\gamma_{\mathrm{eff}}$ used in the basic reproductive number (Equation \@ref(eq:gamma-eff)) is the reciprocal of the symptomatic-proportion-weighted arithmetic mean of the *durations* $1/\gamma_1$ and $1/\gamma_2$ (not a harmonic mean of the rates $\gamma_1,\gamma_2$) and therefore inherits the same skew toward the symptomatic duration.

The default configuration uses the prior medians as point values:

$$
\gamma_1 \approx \frac{1}{10} = 0.1 \ \text{day}^{-1}, \qquad
\gamma_2 \approx \frac{1}{2} = 0.5 \ \text{day}^{-1}.
$$

These parameterisations reflect the empirical difference in shedding durations by symptom status reported in the cholera literature and are consistent with the environmental shedding structure of the model and with the per-day formulation of $\zeta_1$ and $\zeta_2$ in Section \@ref(sec:shedding).

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/recovery_rates} 

}

\caption{Shedding duration (days, x-axis) for symptomatic (red) and asymptomatic (blue) *V. cholerae* infections under the canonical MOSAIC lognormal recovery-rate priors. The shaded rectangles span each prior's 95\% credible interval on duration (symptomatic: approximately 4--26 days; asymptomatic: approximately 1--4 days), and the solid vertical lines mark the prior medians (symptomatic: 10 days; asymptomatic: 2 days). The recovery rates $\gamma_1$ and $\gamma_2$ used in the model are the inverses of the corresponding durations.}(\#fig:recovery-rates)
\end{figure}

### Water, Sanitation, and Hygiene (WASH)

Since *V. cholerae* is transmitted through fecal contamination of water and other consumables, the level of exposure to contaminated substrates significantly impacts transmission rates. Interventions involving Water, Sanitation, and Hygiene (WASH) have long been a first line of defense in reducing cholera transmission, and in this context, WASH variables can serve as proxy for the rate of contact with environmental risk factors. In the MOSAIC model, WASH variables are incorporated mechanistically, allowing for intervention scenarios that include changes to WASH. However, it is necessary to distill available WASH variables into a single parameter that represents the WASH-determined contact rate with contaminated substrates for each location $j$, which we define as $\theta_j$.

To parameterize $\theta_j$, we calculated a weighted mean of the 8 WASH variables in [Sikder et al 2023](https://doi.org/10.1021/acs.est.3c01317) and originally modeled by the [Local Burden of Disease WaSH Collaborators 2020](https://www.thelancet.com/journals/langlo/article/PIIS2214-109X(20)30278-3/fulltext). The 8 WASH variables (listed in Table \@ref(tab:wash-weights)) provide population-weighted measures of the proportion of the population that either: *i*) have access to WASH resources (e.g., piped water, septic or sewer sanitation), or *ii*) are exposed to risk factors (e.g. surface water, open defecation). For risk associated WASH variables, we used the complement ($1-\text{value}$) to give the proportion of the population *not* exposed to each risk factor. We used the [`optim`](https://www.rdocumentation.org/packages/stats/versions/3.6.2/topics/optim) function in R and the [L-BFGS-B](https://en.wikipedia.org/wiki/Limited-memory_BFGS) algorithm to estimate the set of optimal weights (Table \@ref(tab:wash-weights)) that maximize the correlation between the weighted mean of the 8 WASH variables and the mean annual cholera incidence per 1000 population over 2010--2016 that Sikder et al. report for 40 SSA countries. The optimal weighted mean has a correlation coefficient of $r = -0.33$ ($-0.58$ to $-0.02$ 95% CI by the Fisher transformation, an interval that does not allow for the weights having been chosen to maximize the correlation), stronger than that of the unweighted mean ($r = -0.18$) and of each individual WASH variable (see Figure \@ref(fig:wash-incidence)). The weighted mean then provides a single variable between 0 and 1 that represents the overall proportion of the population that has access to WASH and/or is not exposed to environmental risk factors. Thus, the WASH-mediated contact rate with sources of environmental transmission is represented as ($1-\theta_j$). WASH enters the model twice: as an attenuation on environmental *exposure* in the environment-to-human force of infection $\Psi_{jt}$ (Equation \@ref(eq:foi-environment)), and as an attenuation on environmental *contamination* in the shedding term of the reservoir update $W_{j,t+1}$ (Equation \@ref(eq:system)). These two effects act on opposite sides of the environmental transmission cycle but share the same WASH infrastructure (piped water, sanitation), and their product yields the $(1-\theta_j)^2$ factor in the environmental component of $R_{0,j}$ derived in the *Decomposition of $R_{0,j}$* subsection below. Values of $\theta_j$ for all countries are shown in Figure \@ref(fig:wash-country). The default configuration uses these values; in calibration $\theta_j$ is sampled from a per-location Beta prior whose mode is the location's WASH index and whose 95% interval around it is 0.10 to 0.12 wide.



Table: (\#tab:wash-weights)Optimized weights of the eight WASH variables in the WASH index.

|WASH variable              | Optimized weight|
|:--------------------------|----------------:|
|Piped Water                |            0.356|
|Septic or Sewer Sanitation |            0.014|
|Other Improved Water       |            0.000|
|Other Improved Sanitation  |            0.000|
|Surface Water              |            0.504|
|Unimproved Sanitation      |            0.000|
|Unimproved Water           |            0.000|
|Open Defecation            |            0.126|



\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/wash_incidence_correlation} 

}

\caption{Relationship between WASH variables and cholera incidences.}(\#fig:wash-incidence)
\end{figure}

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/wash_index_by_country} 

}

\caption{The optimized weighted mean of WASH variables for AFRO countries. Countries labeled in orange denote countries with an imputed weighted mean WASH variable. Imputed values are the weighted mean from the 3 most similar countries.}(\#fig:wash-country)
\end{figure}



## Immune dynamics

Aside from the current number of infections, population susceptibility is one of the key factors influencing the spread of cholera. Further, since immunity from both vaccination and natural infection provides long-lasting protection, it's crucial to quantify not only the incidence of cholera but also the number of past vaccinations. Additionally, we need to estimate how many individuals with immunity remain in the population at any given time step in the model.

To achieve this, we estimate the vaccination rate over time ($\nu_{jt}$) based on historical vaccination campaigns and incorporate a model of vaccine effectiveness ($\phi$) and immune decay post-vaccination ($\omega$) to estimate the current number of individuals with vaccine-derived immunity. We also account for the immune decay rate from natural infection ($\varepsilon$), which is generally considered to last longer than immunity from vaccination.

### Estimating Vaccination Rates {#estimating-vaccination-rates}

To estimate the past and current vaccination rates, we combine two records of OCV shipments (see [Vaccinations](#vaccinations) on the Data page). The campaign log of the [GTFCC OCV Dashboard](https://apps.epicentre-msf.org/public/app/gtfcc) lists each vaccine request with its deliveries (date and doses) and its campaign rounds (with the doses administered in each round, where reported). It covers both reactive requests to the WHO [International Coordinating Group](https://www.who.int/groups/icg) (ICG; request identifiers with an `I`) and preventive requests to the GTFCC (identifiers with a `G`); preventive requests carry 36.1 million (43%) of the 84.0 million doses released to the 40 MOSAIC countries in 2018--2022. The ICG [Cholera vaccine dashboard](https://app.powerbi.com/view?r=eyJrIjoiYmFmZTBmM2EtYWM3Mi00NWYwLTg3YjgtN2Q0MjM5ZmE1ZjFkIiwidCI6ImY2MTBjMGI3LWJkMjQtNGIzOS04MTBiLTNkYzI4MGFmYjU5MCIsImMiOjh9) lists reactive campaigns from 2016 onward, shipment by shipment, and a shipment that it shares with the GTFCC log is counted once. The combined record holds 220.7 million doses delivered to 22 of the 40 countries between July 2014 and October 2026.

To translate the reported OCV doses into the model parameter $\nu_{jt}$, we release each delivery on its own date (a shipment recorded only by the WHO on its campaign date) into a stock that is administered at up to 20,000 doses a day (`est_vaccination_rate()`); a request whose stock runs out resumes at its next delivery. Each identifier in the campaign log, the request number with its `D01`, `D02`, ... suffix, has its own stock and its own 20,000-dose cap, so stocks administered at the same time in a country add up, including two under one request number: Zambia's `2017-G07-D01` (2.1 million doses delivered on 6 January 2018) and `2017-G07-D02` (667,100 doses delivered on 28 March 2018) were administered together, at 40,000 doses a day, from 28 March to 20 April 2018. Therefore, the vaccination rate $\nu_{jt}$ is not an estimated quantity, it is defined by the reported number of OCV doses shipped with an assumption about the daily rate of distribution for an OCV campaign:

$$
\nu_{jt} = f\big(\text{reported OCV doses distributed}_{jt} \ | \ \text{daily distribution rate}\big).
$$

We then split each request's daily doses into first doses ($\nu_{1,jt}$) and second doses ($\nu_{2,jt}$) from its GTFCC campaign rounds. The request's shipped doses are divided across its rounds in proportion to the doses administered in each round (first rounds before second rounds within a campaign; a round whose dose count is unreported carries the request's mean reported round, or all rounds weigh equally when none is reported), and the rounds take consecutive stretches of the request's daily series, so that a campaign's second doses follow its first. Doses without round information (a GTFCC request without round records, or a shipment recorded only by the WHO) count as first doses, and on every day $\nu_{1,jt} + \nu_{2,jt} = \nu_{jt}$. Of the 84.0 million doses released in 2018--2022, 87.6% have a fully reported round split, 8.5% an imputed one and 3.9% none, which gives 51.9 million first and 32.1 million second doses (38.2%). Most second doses belong to campaigns up to 2022: the ICG suspended the two-dose regimen for outbreak response in October 2022 during the global OCV shortage ([WHO, 19 October 2022](https://www.who.int/news/item/19-10-2022-shortage-of-cholera-vaccines-leads-to-temporary-suspension-of-two-dose-strategy--as-cases-rise-worldwide)), and of the 36.9 million second doses in the default simulation window only 4.8 million come later: a reactive campaign in Zambia in July 2024 (88,150 doses) and two preventive campaigns in 2026, in the Democratic Republic of the Congo (2.9 million doses, May to October) and Mozambique (1.8 million, March to June). Shipped-but-unused doses are counted as delivered. Campaigns before the simulation start enter $V_1$ and $V_2$ through the initial conditions (see [Vaccinated initial conditions](#initial-conditions)).

Within each day, doses are *delivered deterministically*: the reported number of doses for that day is rounded to the nearest integer and processed without stochastic variation. First doses are then allocated proportionally across the configurable source set $\mathcal{V}^{\text{src}} \subseteq \{S, E, I_1, I_2, R\}$ (default: all five), so that a fraction $X_{jt} / N^{\text{src}}_{jt}$ of $\nu_{1,jt}$ is delivered to each eligible compartment $X$. Second doses are restricted to existing $V_1$ recipients and capped at the current $V_1$ population to prevent over-administration. Because the ineffective share $(1-\phi_2)$ of a day's second doses stays in $V_1$ and can be dosed again on a later day, a round of second doses moves about $\phi_2$ times its doses from $V_1$ to $V_2$, up to the $V_1$ stock; from the initial conditions of the default configuration, the $V_1$ cap admits 86--100% of each country's second doses of 2018--2022 (Zambia lowest) and all of those given after 2022. Two patch-level counters $\text{doses}^{(1)}_{j,t}$ and $\text{doses}^{(2)}_{j,t}$ record the daily totals for comparison with reported OCV-campaign data; these are tracking-only and do not feed back into the model dynamics.

A few features of the implementation deserve explicit mention:

- *Order of operations within a tick.* Second-dose delivery is processed before first-dose delivery so that a recipient who is eligible for a first dose on the same day cannot be advanced to $V_2$ in a single tick.
- *Vaccinating active infectives.* Because the default $\mathcal{V}^{\text{src}}$ includes $I_1$ and $I_2$, a small fraction of doses is delivered to currently-infectious individuals. This is a deliberate simplification that keeps the dose-allocation denominator equal to the eligible population without separately bookkeeping who is shedding; the effect at typical $I/N$ prevalences is negligible. Setting `nu_jt_sources` to `S`, `E` and `R` restricts $\mathcal{V}^{\text{src}}$ to $\{S, E, R\}$ for a scenario in which this simplification is undesired.
- *V protection is one-sided.* The vaccinated compartments $V_1, V_2$ are excluded from the force-of-infection terms — i.e. an individual in $V$ cannot be reinfected until they wane back to $S$. There is no "vaccinated-but-not-protected" compartment; the $(1-\phi_k)$ ineffective fraction remains in the source compartment and re-enters the FOI through normal $S$-side dynamics.

The default configuration administers doses at up to 20,000 a day (`update_mosaic_data()`), so a delivery of one million doses takes 50 days. Figure \@ref(fig:vaccination-example) illustrates the mechanism for a single shipment: the 628,300 doses that request 2023-I09 delivered to Zambia on 8 May 2023 are given at 20,000 a day for 31 days, with the last 8,300 on 8 June. Figures \@ref(fig:vaccination-countries) and \@ref(fig:vaccination-maps) show the combined, delivery-dated record that the configuration uses, as the daily series from which $\nu_{jt}$ is taken: 220.7 million doses released in 22 of the 40 countries from July 2014 to October 2026, of which 181.3 million are first doses and 39.4 million second doses; the other 18 countries have no doses in the record. Their percentages divide all doses, first and second, by the 2023 population, so they count second doses and repeated campaigns and are not the share of people vaccinated; for South Sudan the figure is 147.8%.

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/vaccination_example_ZMB} 

}

\caption{Release of a single OCV delivery at up to 20,000 doses a day (dashed line): the 628,300 doses delivered to Zambia on 8 May 2023 (dark green) are administered over 32 days (light green), on a square-root axis. The purple line is Zambia's cumulative doses since its first delivery in April 2016, and the percentage on the right divides them by the 2023 population.}(\#fig:vaccination-example)
\end{figure}

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/vaccination_by_country} 

}

\caption{Cumulative OCV doses released to each of the 40 MOSAIC countries from the combined GTFCC and WHO ICG record (deliveries from July 2014 to October 2026), administered at up to 20,000 doses a day per request, on a square-root axis. The label on the right of each panel is the country's total; the label on the left divides it by the 2023 population, counting first and second doses and repeated campaigns, so it is not the share of people vaccinated.}(\#fig:vaccination-countries)
\end{figure}

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/vaccination_maps} 

}

\caption{Cumulative OCV doses released to each MOSAIC country from the combined GTFCC and WHO ICG record (deliveries from July 2014 to October 2026): total doses (top) and doses relative to the 2023 population (bottom). The bottom row counts first and second doses and repeated campaigns alike (the single-dose assumption of the footnote), so it is not the share of people vaccinated and exceeds 100\% for South Sudan. The date in the title is the last day of the administered series.}(\#fig:vaccination-maps)
\end{figure}



### Immunity from vaccination
The impacts of Oral Cholera Vaccine (OCV) campaigns are incorporated into the model through two vaccinated compartments, $V_1$ (one-dose recipients) and $V_2$ (two-dose recipients), as introduced in the [system of difference equations](#eq:system). Vaccine effectiveness $\phi_1, \phi_2$ acts at the moment of dose delivery: of the $\nu_{1,jt}$ first doses delivered on day $t$, the $\phi_1 \nu_{1,jt}$ *effective* fraction enter $V_1$ while the $(1-\phi_1)\nu_{1,jt}$ ineffective fraction leave the recipient in the source compartment. The same logic applies to second doses with effectiveness $\phi_2$. Waning brings vaccinated individuals back to $S$ at rates $\omega_1, \omega_2$ per day.

To set priors for the effectiveness and waning rates, we draw on the systematic review and meta-regression of [Xu et al. 2024](https://doi.org/10.1101/2024.08.13.24311930v2) (medRxiv preprint; published 2025 in *Lancet Global Health* as [Xu et al. 2025](https://doi.org/10.1016/S2214-109X(25)00107-X)), which pools cohort studies in Bangladesh, South Sudan, and the Democratic Republic of Congo --- including Qadri et al. 2016 and 2018, Azman et al. 2016 and Malembaka et al. 2024 --- to produce time-varying effectiveness estimates with confidence intervals at five follow-up points for the one-dose schedule (6, 12, 18, 24, 30 months) and four for the two-dose schedule (12, 24, 36, 48 months). We fit an exponential-decay model

$$
\text{VE}_k(t) = \phi_k \exp(-\omega_k\, t)
$$

separately to the mean, lower, and upper effectiveness curves for each dose regimen $k \in \{1,2\}$ using Levenberg--Marquardt nonlinear least squares (the [`minpack.lm`](https://rdrr.io/cran/minpack.lm/) R library), then fit a Beta prior (for $\phi$) or a Gamma prior (for $\omega$) to each parameter, with the point estimate as its mode and its spread set from the 95% CI, slightly widened (by about 5% at each end). To enforce the biological monotonicity that two doses cannot reduce protection at the time of delivery, the two-dose fit is constrained so that $\phi_2 \ge \phi_1$; without this constraint the independent backward extrapolations from the later-starting two-dose follow-up window (12--48 months) yields $\phi_2 < \phi_1$, an artefact of the asymmetric follow-up windows rather than a feature of the underlying meta-regression. The resulting priors are:

$$
\begin{aligned}
\phi_1 \ \sim\ & \text{Beta}(84.37,\ 23.48) \quad \text{(one-dose effectiveness, mode} \approx 0.79\text{)},\\
\phi_2 \ \sim\ & \text{Beta}(196.47,\ 53.70) \quad \text{(two-dose effectiveness, mode} \approx 0.79\text{, constrained to } \ge \phi_1\text{)},\\
\omega_1 \ \sim\ & \text{Gamma}(23.33,\ 31{,}693.83) \quad \text{(one-dose waning, mode} \approx 0.00070\ \text{day}^{-1}\text{)},\\
\omega_2 \ \sim\ & \text{Gamma}(2.69,\ 4{,}720.84) \quad \text{(two-dose waning, mode} \approx 0.00036\ \text{day}^{-1}\text{)}.
\end{aligned}
(\#eq:effectiveness)
$$

After applying the constraint, the initial effectiveness is identical at the mode (both schedules reach approximately 0.79 immediately after the last dose), but the two-dose schedule decays substantially more slowly: the modal one-dose half-life of effectiveness is $\log(2) / \omega_1 \approx 984$ days $\approx 2.7$ years, while the modal two-dose half-life is $\log(2) / \omega_2 \approx 1939$ days $\approx 5.3$ years. The Gamma fit for $\omega_2$ is also more positively skewed (Figure \@ref(fig:effectiveness)F), reflecting the smaller number of two-dose follow-up time points in the meta-regression and the wider 95% CI bounds at later follow-up.

The $\phi_2 \ge \phi_1$ monotonicity constraint is enforced *during the data fit* — so the modes of the two Beta priors satisfy it exactly — but the priors themselves remain independent during BFRS sampling, and individual draws can therefore produce $\phi_2 < \phi_1$. Because both Beta priors are concentrated near 0.79 (Beta(84.37, 23.48) and Beta(196.47, 53.70)), this happens in about half of the draws, but the differences are small. In the default configuration $\phi_2$ acts on the 36.9 million second doses of the simulation window, 32.1 million of them given in 2018--2022, and its prior mean enters the $V_2$ initial condition (see [Vaccinated initial conditions](#initial-conditions)); a calibration draw of $\phi_2$ does not change that initial-condition prior.

(ref:effectiveness-cap) Vaccine effectiveness of the one-dose (top row, blue) and two-dose (bottom row, green) OCV regimens, fitted to the [Xu et al. 2024](https://doi.org/10.1101/2024.08.13.24311930v2) meta-regression; the density panels show these data fits, not the priors. Panels A and D show the fitted exponential decay $\text{VE}_k(t) = \phi_k \exp(-\omega_k t)$ (solid line) and 95% prediction envelope (dashed lines), with the Xu et al. mean estimates (filled circles) and 95% CI bars overlaid; the mode estimates from the fits are reported in the upper-right of each panel. The two-dose fit is constrained so that $\phi_2 \ge \phi_1$. Panels B and E show the Beta distributions fitted to the initial effectiveness $\phi_1, \phi_2$; panels C and F show the Gamma distributions fitted to the daily waning rates $\omega_1, \omega_2$. In each density panel, the solid vertical line marks the mode and the dashed coloured lines mark the 95% CI bounds carried over from the data fit. The priors of Equation \@ref(eq:effectiveness) are fitted to the same modes with these intervals slightly widened; they are close to the distributions shown for $\omega_1, \omega_2$ and markedly wider for $\phi_1, \phi_2$.

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/vaccine_all_combined} 

}

\caption{(ref:effectiveness-cap)}(\#fig:effectiveness)
\end{figure}

### Immunity from natural infection

The duration of immunity after a natural infection is likely to be longer lasting than that from vaccination with OCV (especially as most OCV campaigns since the vaccine shortage of 2022 have given a single dose). As in most SIR-type models, the rate at which individuals leave the Recovered compartment is governed by the immune decay parameter $\varepsilon$. We estimated the durability of immunity from natural infection based on two cohort studies and fit the following exponential decay model to estimate the rate of immunity decay over time:

$$
\text{Proportion immune}\ t \ \text{days after infection} = 0.99 \times (1 - \varepsilon) ^ {t-t_{\text{infection}}}
$$
Where we make the necessary and simplifying assumption that within 0--90 days after natural infection with *V. cholerae*, individuals are 95--99% immune. We fit this model to reported data from [Ali et al (2011)](https://doi.org/10.1093/infdis/jir416) and [Clemens et al (1991)](https://www.sciencedirect.com/science/article/pii/0140673691902076) (see Table \@ref(tab:immunity-sources)).



Table: (\#tab:immunity-sources)Sources for the duration of immunity from natural infection.

|  Day| Effectiveness| Upper CI| Lower CI|Source               |
|----:|-------------:|--------:|--------:|:--------------------|
|   90|          0.95|     0.95|     0.95|Assumption           |
| 1080|          0.65|     0.81|     0.37|[Ali et al (2011)](https://doi.org/10.1093/infdis/jir416)|
| 1260|          0.61|     0.81|     0.21|[Clemens et al (1991)](https://www.sciencedirect.com/science/article/pii/0140673691902076)|



We estimated the mean immune decay to be $\bar\varepsilon \approx 3.9 \times 10^{-4}$ day$^{-1}$, equivalent to a mean immune duration of approximately 7 years as shown in Figure \@ref(fig:immune-decay)A. This is slightly longer than previous modeling work estimating the duration of immunity to be approximately 5 years ([King et al. 2008](https://www.nature.com/articles/nature07084)). Uncertainty around $\varepsilon$ in the model is represented by a lognormal prior parameterised on the natural scale by the mean and standard deviation (matching the convention used in `priors_default.json`), as shown in Figure \@ref(fig:immune-decay)B:

$$
\varepsilon \sim \text{Lognormal}\big(\text{mean} = 3.9 \times 10^{-4},\ \text{sd} = 2.0 \times 10^{-4}\big) \ \ \text{day}^{-1}.
$$



(ref:immune-decay-cap) Waning of immunity after natural infection with *V. cholerae*. (A) The proportion immune, $0.99 \times (1-\varepsilon)^{t}$, at the prior mean of $\varepsilon$ (black) and at the bounds of its 95% prior interval (dashed), with the estimates of Table \@ref(tab:immunity-sources). (B) The lognormal prior on $\varepsilon$, with its mean (solid line) and 95% interval (dashed lines).

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/immune_decay} 

}

\caption{(ref:immune-decay-cap)}(\#fig:immune-decay)
\end{figure}




## Spatial dynamics {#spatial-dynamics}

The parameters in the model diagram in Figure \@ref(fig:diagram) that have a $jt$ subscript denote the spatial structure of the model. Each location $j$ is one sub-population (patch) of a metapopulation, and the patches are coupled through the human force of infection $\Lambda_{jt}$ (Equation \@ref(eq:foi-human)), which moves contagion among them according to the connectivity given by $\tau_i$ (the daily probability of departing origin $i$) and $\pi_{ij}$ (the probability that a departure from $i$ travels to destination $j$). In the default configuration the locations are the 40 countries of the MOSAIC framework; the model runs equally on a subset of them or on subnational units (see [Location sets](#location-sets)). Both parameters belong to the departure-diffusion model below, but they are informed by different data. We fit the diffusion kernel $\pi_{ij}$ to a fused origin-destination matrix for the 40 countries (Figure \@ref(fig:mobility-data)), the sum of average daily air passenger volume and an overland matrix built from bilateral migrant stock, migration flows, social connectedness and land contiguity (see [Human mobility data](#human-mobility-data) on the Data page). We take the departure probability $\tau_i$ from overland cross-border travel estimates rather than from air traffic, because air traffic captures only a minority of cross-border movement in the region.

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/mobility_flight_data_config} 

}

\caption{The average number of travelers per day among all countries in the fused origin-destination matrix, which combines air passenger volume with overland movement.}(\#fig:mobility-data)
\end{figure}
\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/mobility_network_config} 

}

\caption{A network map showing the average number of travelers per day in the fused origin-destination matrix.}(\#fig:mobility-network)
\end{figure}



### Human mobility model

The departure-diffusion model estimates diagonal and off-diagonal elements in the mobility matrix ($M$) separately and combines them using conditional probability rules. The model first estimates the probability of travel outside the origin location $i$---the departure process---and then the distribution of travel from the origin location $i$ by normalizing connectivity values across all $j$ destinations---the diffusion process. The values of $\pi_{ij}$ sum to unity along each row, but the diagonal is not included, indicating that this is a relative quantity. That is to say, $\pi_{ij}$ gives the probability of going from $i$ to $j$ given that travel outside origin $i$ occurs. Therefore, we can use basic conditional probability rules to define the travel routes in the diagonal elements (trips made within the origin $i$) as
$$
\Pr( \neg \text{depart}_i ) =  1 - \tau_i
$$
and the off-diagonal elements (trips made outside origin $i$) as
$$
\Pr( \text{depart}_i, \text{diffuse}_{i \rightarrow j}) = \Pr( \text{diffuse}_{i \rightarrow j} \mid \text{depart}_i ) \Pr(\text{depart}_i ) = \pi_{ij} \tau_i.
$$
The expected mean number of trips for route $i \rightarrow j$ is then:

\begin{equation}
M_{ij} = 
\begin{cases}
\theta^{\text{mob}} N_i (1-\tau_i) \ & \text{if} \ i = j \\
\theta^{\text{mob}} N_i \tau_i \pi_{ij} \ & \text{if} \ i \ne j.
\end{cases}
(\#eq:M)
\end{equation}

Where, $\theta^{\text{mob}}$ is a proportionality constant representing the overall number of trips per person in an origin population of size $N_i$, $\tau_i$ is the probability of leaving origin $i$, and $\pi_{ij}$ is the probability of travel to destination $j$ given that travel outside origin $i$ occurs.


### Estimating the departure process
The daily probability of travel outside the origin, $\tau_i$, is given a per-country prior built from overland cross-border travel evidence (`est_overland_tau_prior()`) rather than fitted to air traffic. The evidence is a set of weekly outbound departure probabilities assembled from border-throughput counts, IOM Displacement Tracking Matrix flow monitoring and national overland travel statistics, which span roughly $10^{-3}$ to $5 \times 10^{-3}$ per week. Each weekly value is divided by 7 to give a daily probability and scaled by the share of the country's outbound migrant stock whose destination lies inside the 40 MOSAIC locations, so that travel to countries outside the model is not re-routed onto in-set neighbours by the row normalisation of $\pi_{ij}$. The prior is
$$
\tau_i \sim \text{Lognormal}\!\left(\log \tau^{0}_i,\ \text{sd}_{\tau}\right),
$$
where $\tau^{0}_i$ is the resulting daily value (the prior median, and the value in the default configuration) and $\text{sd}_{\tau}$ gives a 95% interval spanning a factor of 10 ($\text{sd}_{\tau} = 0.587$) for the 26 countries with direct evidence and a factor of 30 ($\text{sd}_{\tau} = 0.868$) for the 14 countries without it, whose median is the median of the evidenced values. The wide band reflects that every underlying count is a floor (recorded crossings only). Across the 40 locations the default $\tau_i$ ranges from $5.0 \times 10^{-5}$ per day (Ethiopia, which has a low recorded crossing rate and only 35% of its emigrants in the other 39 countries) to $7.1 \times 10^{-4}$ per day (the Democratic Republic of the Congo).





### Estimating the diffusion process
We use a normalized formulation of the power law gravity model to define the diffusion process, the probability of travelling to destination $j$ given travel outside origin $i$ ($\pi_{ij}$) which is defined as:

\begin{equation}
\pi_{ij} = \frac{
N_j^{\omega^{\text{mob}}} d_{ij}^{-\gamma^{\text{mob}}}
}{
\sum\limits_{\forall j \ne i} N_j^{\omega^{\text{mob}}} d_{ij}^{-\gamma^{\text{mob}}}
}
(\#eq:gravity)
\end{equation}

Where, $\omega^{\text{mob}}$ scales the attractive force of each $j$ destination based on its population size $N_j$. The kernel function $d_{ij}^{-\gamma^{\text{mob}}}$ serves as a penalty on the proportion of travel from $i$ to $j$ based on distance. (The superscript distinguishes these gravity-model exponents, code-names `mobility_omega` and `mobility_gamma`, from the vaccine waning rates $\omega_1, \omega_2$ and the recovery rates $\gamma_1, \gamma_2$.) We fit $\omega^{\text{mob}}$ and $\gamma^{\text{mob}}$ to the fused origin-destination matrix (see [Human mobility data](#human-mobility-data) on the Data page), which gives $\hat\omega^{\text{mob}} = 0.627$ and $\hat\gamma^{\text{mob}} = 1.900$ (the values in the default configuration). In calibration both are sampled from Gamma priors with rate 2 whose modes equal the fitted values:
$$
\begin{aligned}
\omega^{\text{mob}} &\sim \text{Gamma}(2.25, 2)\\
\gamma^{\text{mob}} &\sim \text{Gamma}(4.80, 2)
\end{aligned} 
$$

We fit $\pi_{ij}$ to the fused matrix, which adds air traffic data from [OAG](https://www.oag.com/flight-data-sets) to the overland matrix, using the `mobility` R package ([Giles 2020](https://covid-19-mobility-data-network.github.io/mobility/)). The engine does not read $\pi_{ij}$ from the configuration: it computes Equation \@ref(eq:gravity) once at the start of each simulation from the configuration's coordinates (great-circle distances $d_{ij}$ between them), the populations of its locations on the first day and the values of $\omega^{\text{mob}}$ and $\gamma^{\text{mob}}$, with a zero diagonal and each row normalised over the other locations, and holds it fixed for the rest of the simulation. The departure probability $\tau_i$ is taken from the overland cross-border travel estimates of the previous subsection. The mobility parameters of the default configuration are shown in Figures \@ref(fig:mobility-departure) and \@ref(fig:mobility-diffusion).

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/mobility_travel_prob_tau_config} 

}

\caption{(A) The daily departure probability $\tau_i$ of each location in the default configuration, which is the median of its prior, with the 95\% prior interval; the red dashed line is the mean across the 40 locations. (B) The expected number of daily departures from each origin, $N_i \tau_i$, on a square-root axis.}(\#fig:mobility-departure)
\end{figure}


\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/mobility_diffusion_pi_config} 

}

\caption{The diffusion probabilities $\pi_{ij}$ of the default configuration: the probability that a departure from origin $i$ (rows) travels to destination $j$ (columns). The diagonal is grey because a departure always leaves its origin.}(\#fig:mobility-diffusion)
\end{figure}

### The spatial hazard

Onward spread across locations can occur whenever infectious individuals travel. We quantify this cross-border seeding risk with a spatial importation hazard adapted from [Bjørnstad & Grenfell (2008)](http://link.springer.com/10.1007/s10651-007-0059-3).

Let $\mathcal{H}_{jt}\in[0,1)$ denote the daily probability that at least one new infection is introduced into destination location $j$ on day $t$. In our implementation the travel probability and gravity-model weights are folded directly into the prevalence terms, and both local and non-local infectious contributions are included:
\begin{equation}
\mathcal{H}_{jt} =
\frac{\displaystyle
  \beta_{jt}^{\text{hum}}\,S^{*}_{jt}
  \left[1-\exp\left(-x_{jt}\,\bar y_{jt}\right)\right]}
     {\displaystyle 1+\beta_{jt}^{\text{hum}}\,S^{*}_{jt}}
(\#eq:spatial-hazard)
\end{equation}

Here $\beta_{jt}^{\text{hum}}$ is the human-to-human transmission rate that the engine applies on day $t$ in the force of infection (Equation \@ref(eq:foi-human)): the seasonal rate of Equation \@ref(eq:beta1) floored at zero, so that a day on which the seasonal pattern dips below zero has no human-to-human transmission and a zero hazard, and multiplied by the configuration's optional `beta_jt_multiplier` where one is given. The locally susceptible pool is
\begin{equation}
S^{*}_{jt}
  = \left(1-\tau_{j}\right) S_{jt},
(\#eq:susceptible-pool)
\end{equation}
where $\tau_{j}$ is the daily probability that a resident of $j$ travels outside the home location. The per-capita susceptible probability at the destination is therefore $x_{jt} = S^{*}_{jt}/N_{jt}$, with $N_{jt}$ the total population in location $j$ on day $t$.

The gravity-weighted mean infection prevalence across the metapopulation is
\begin{equation}
\bar y_{jt} =
\frac{\left(1-\tau_{j}\right)\left(I_{1,jt}+I_{2,jt}\right)
      +\sum_{i\neq j}\tau_{i}\,\pi_{ij}\left(I_{1,it}+I_{2,it}\right)}
     {\displaystyle \sum_{k} N_{kt}},
(\#eq:grav-prevalence)
\end{equation}
where $I_{1,it}$ and $I_{2,it}$ denote symptomatic and asymptomatic infections in origin $i$. These are weighted by the mobility matrix $\pi_{ij}$ and the travel probability $\tau_{i}$, and the denominator normalizes by the total metapopulation size $\sum_{k}N_{kt}$.

In the numerator of Equation \@ref(eq:spatial-hazard) the factor $1-\exp(-x_{jt}\,\bar y_{jt})$ converts a per-capita arrival rate into a daily hazard, while the denominator $1+\beta_{jt}^{\text{hum}}\,S^{*}_{jt}$ keeps $\mathcal{H}_{jt}$ below 1. This formulation therefore yields the daily probability that there is at least one human-derived infection in location $j$ on day $t$, conditional on the local susceptible pool and on infection prevalence across the metapopulation. It does not include infection from the local environmental reservoir.

The engine computes $\mathcal{H}_{jt}$ for every location and day once a simulation has finished, from the simulated states at the end of each day ($S_{jt}$, $I_{1,jt}$, $I_{2,jt}$ and $N_{jt}$ after that day's transitions) and that day's applied rate $\beta_{jt}^{\text{hum}}$. It is a diagnostic output: nothing in the simulation reads it back. A calibration summarises it over the posterior ensemble by the element-wise median across members (`spatial_hazard_ensemble.rds`, plotted in `spatial_hazard.png`). The exported helper `calc_spatial_hazard()` computes a quantity of the same name for analysis, but not the engine's: it adds vaccinated people whose protection has waned to the susceptible pool and uses the transmission rates it is given as they are.


### Coupling among locations

To characterize how strongly infection dynamics in one location reflect those in another we follow the spatial–correlation metric of [Keeling & Rohani (2002)](https://onlinelibrary.wiley.com/doi/abs/10.1046/j.1461-0248.2002.00268.x). For each pair of locations $i$ and $j$, simulated over days $t = 1, \dots, T$ from the initial state at $t = 0$, we define the prevalence for each location over time as
\begin{equation}
y_{it} = \frac{I_{1,it}+I_{2,it}}{N_{it}}
\qquad \text{and} \qquad
y_{jt} = \frac{I_{1,jt}+I_{2,jt}}{N_{jt}},
(\#eq:location-prevalence)
\end{equation}
with the population $N_{jt}$ of the same day, and the corresponding mean prevalence over the $T+1$ states as
\begin{equation}
\bar y_i = \frac{1}{T+1}\sum_{t=0}^{T} y_{it}
\qquad \text{and} \qquad
\bar y_j = \frac{1}{T+1}\sum_{t=0}^{T} y_{jt}.
(\#eq:location-mean-prevalence)
\end{equation}

Using these quantities, we write the spatial–correlation coefficient as a set of explicit sums:
\begin{equation}
\mathcal{C}_{ij} = 
\frac{ \sum_{t=0}^{T}\bigl(y_{it}-\bar y_i\bigr)\bigl(y_{jt}-\bar y_j\bigr) }
     { \sqrt{\sum_{t=0}^{T}\bigl(y_{it}-\bar y_i\bigr)^{2}}
       \;\sqrt{\sum_{t=0}^{T}\bigl(y_{jt}-\bar y_j\bigr)^{2}} }.
(\#eq:correlation)
\end{equation}
The coefficient $\mathcal{C}_{ij}\in[-1,1]$ therefore measures the degree to which fluctuations in infection prevalence are synchronized between locations, a complementary view of spatial heterogeneity alongside the importation hazard $\mathcal{H}_{jt}$. Like $\mathcal{H}_{jt}$, the engine computes $\mathcal{C}_{ij}$ from each finished simulation as a diagnostic. A location whose prevalence never changes, typically one that no infection reached, has no defined correlation, and its row and column are left undefined rather than set to zero. A calibration summarises $\mathcal{C}_{ij}$ over the posterior ensemble by the element-wise median across members (`coupling_ensemble.rds`, plotted in `spatial_coupling.png`).


### Location sets {#location-sets}

The locations of a simulation are whatever the configuration names in `location_name`: the 40 countries of the default configuration, a subset of them (`get_location_config()` and `get_location_priors()` extract the configuration and priors of any subset), or subnational units such as provinces or districts in a configuration built for them. Names need not be ISO country codes. Any set of unique names that start with a letter and contain only letters (of any script), digits, `_`, `.` or `-` is accepted, for example `MOZ_Cabo_Delgado` or `Lusaka-1`. The names `all` and `global`, and any name ending in `_all` (in any case), are reserved because output files use them, and a name that cannot be encoded in Latin-1 raises a warning because it prints as dots in the PDF figures. `run_MOSAIC()` checks the names before it writes anything and stops on names that are empty, duplicated (also ignoring case), contain other characters, clash with a parameter or output column, or would make parameter names ambiguous (such as `X` together with `tot_X`, since `beta_j0_tot_X` could then be read as `beta_j0` at `tot_X`).

Nothing in the model is tied to the 40-country set. The diffusion kernel $\pi_{ij}$ is rebuilt at run time from the coordinates and first-day populations of the configuration's own locations (see [Estimating the diffusion process](#estimating-the-diffusion-process)), so a subset or a subnational set has its own row-normalised kernel. The departure probabilities $\tau_i$ are per-location configuration values and are not rescaled: the default values are scaled to each country's share of emigrants living in the other 39 countries, so a subset of countries keeps that share and routes it among the countries it includes. A configuration with a single location, such as a country fitted on its own, has no other location to exchange infections with: its $\pi_{ij}$ is zero, so no infection is imported, and the departing share $\tau_j$ of its residents (below $10^{-3}$ per day in the default configuration) neither infects nor is infected.



## The observation process

### Rate of symptomatic infection

The presentation of infection with *V. cholerae* can be extremely variable. The severity of infection depends many factors such as the amount of the infectious dose, the age of the host, the level of immunity of the host either through vaccination or previous infection, and naivety to the particular strain of *V. cholerae*. Additional circumstantial factors such as nutritional status and overall pathogen burden may also impact infection severity. At the population level, the observed proportion of infections that are symptomatic is also dependent on the endemicity of cholera in the region. Highly endemic areas (e.g. parts of Bangladesh; [Hegde et al 2024](https://www.nature.com/articles/s41591-024-02810-4)) may have a very low proportion of symptomatic infections due to many previous exposures. Inversely, populations that are largely naive to *V. cholerae* will exhibit a relatively higher proportion of symptomatic infections (e.g. Haiti; [Finger et al 2024](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10635253/)).

The model does not resolve these factors: the proportion of infections that are symptomatic ($\sigma$) is a single value shared by all locations. Past studies do, however, contain useful information that can help set sensible bounds on it. We have therefore compiled a short list of sero-surveys and cohort studies that assess the likelihood of symptomatic infection in different locations, summarised in Table \@ref(tab:symptomatic-table).

To provide a reasonably informed prior for the proportion of infections that are symptomatic, we calculated the combined mean and confidence intervals of all studies in Table \@ref(tab:symptomatic-table) and fit a Beta distribution that corresponds to these quantiles using least-squares and a Nelder-Mead algorithm. The resulting prior distribution for the symptomatic proportion $\sigma$ is:

\begin{equation}
\sigma \sim \text{Beta}(3.75, 7.12)
\end{equation}

which has a mean of 0.34, the value of $\sigma$ in the default configuration, and a median of 0.33 (95% interval 0.11--0.64). The [Harris et al. (2008)](https://journals.plos.org/plosntds/article?id=10.1371/journal.pntd.0000221) household cohort enters the table as 127 of 202 culture-confirmed infections symptomatic (0.629, exact binomial 95% CI 0.558--0.695).




Table: (\#tab:symptomatic-table)Summary of studies of the proportion of cholera infections that are symptomatic.

|  Mean| Low CI| High CI|Location        |Source                 |Note                                                                                                                               |
|-----:|------:|-------:|:---------------|:----------------------|:----------------------------------------------------------------------------------------------------------------------------------|
| 0.570|       |        |                |[Nelson et al (2009)](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3842031/)|Review                                                                                                                             |
| 0.250|       |        |                |[Leung & Matrajt (2021)](https://journals.plos.org/plosntds/article?id=10.1371/journal.pntd.0009383)|Review                                                                                                                             |
|      |  0.200|   0.600|Endemic regions |[Harris et al (2012)](https://www.sciencedirect.com/science/article/pii/S014067361260436X)|Review                                                                                                                             |
| 0.238|  0.227|   0.250|Haiti           |[Finger et al (2024)](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10635253/)|Sero-survey and clinical data                                                                                                      |
| 0.213|  0.194|   0.231|Haiti           |[Jackson et al (2013)](https://www.ajtmh.org/view/journals/tpmd/89/4/article-p654.xml)|Cross-sectional sero-survey                                                                                                        |
| 0.204|       |        |Pakistan        |[Bart et al (1970)](https://doi.org/10.1093/infdis/121.Supplement.S17)|Sero-survey during epidemic; El Tor Ogawa strain                                                                                   |
| 0.371|       |        |Pakistan        |[Bart et al (1970)](https://doi.org/10.1093/infdis/121.Supplement.S17)|Sero-survey during epidemic; Inaba strain                                                                                          |
| 0.629|  0.558|   0.695|Bangladesh      |[Harris et al (2008)](https://journals.plos.org/plosntds/article?id=10.1371/journal.pntd.0000221)|Household cohort; culture-confirmed infections (high-dose exposure, rectal-swab detection under-ascertains asymptomatic infection) |
| 0.001|  0.000|   0.001|Bangladesh      |[Hegde et al (2024)](https://www.nature.com/articles/s41591-024-02810-4)|Sero-survey and clinical data                                                                                                      |




The prior distribution for $\sigma$ is plotted in Figure \@ref(fig:symptomatic-fig)A with the reported values of the proportion symptomatic from previous studies shown in \@ref(fig:symptomatic-fig)B.

(ref:symptomatic-fig-cap) Proportion of infections that are symptomatic, $\sigma$. (A) The prior (line) and a histogram of 1,000 draws from it; dashed lines mark its median, 0.33, and 95% interval, 0.11 to 0.64. (B) Estimates from the studies in Table \@ref(tab:symptomatic-table).

\begin{figure}

\includegraphics[width=1.03\linewidth]{figures/proportion_symptomatic} \hfill{}

\caption{(ref:symptomatic-fig-cap)}(\#fig:symptomatic-fig)
\end{figure}


### Suspected cases, reported cases, and deaths

The clinical presentation of cholera-like illness is similar across diarrhoeal pathogens, so reported case counts are a noisy function of the true symptomatic incidence in the model. We write $\text{onsets}_{jt}$ for the symptomatic onsets of day $t$ in location $j$ (the engine's `new_symptomatic`): each of the $E_{jt}$ exposed people still alive after the day's background deaths becomes infectious with probability $1-e^{-\iota}$, and each of those is symptomatic with probability $\sigma$, so that $\mathbb{E}[\text{onsets}_{jt}] = \sigma\,(1-e^{-\iota})\,E_{jt}$ up to those deaths. The onsets include the fatal ones, which never enter $I_1$ (see the [Case fatality rate](#case-fatality-rate) subsection). We resolve the reporting with a two-stage observation model. In the *care-seeking* stage, each onset is independently presented to the surveillance system as a suspected case with probability $\rho$, a Binomial thinning of the daily onsets. In the *confirmation* stage, a suspected case is classified as true cholera with probability $\chi$, the positive predictive value (PPV) of the suspected-case definition. Combining the two stages and accounting for a reporting lag of $l_{\text{cases}}$ days from symptom onset, the modelled count of reported cases at location $j$ on day $t+1$ is

\begin{equation}
\text{reported cases}_{j,t+1} \;=\; \text{round}\!\left[\, \frac{\text{Binom}\!\left(\text{onsets}_{j,\,t - l_{\text{cases}}},\ \rho\right)}{\chi_{j,t+1}^{\text{eff}}} \,\right],
(\#eq:reported-cases)
\end{equation}

where $\rho$ is the per-onset probability of the Binomial care-seeking stage, and $\chi_{j,t+1}^{\text{eff}}$ enters the denominator as a deterministic back-correction for the PPV. Note that $\rho$ is the only true probability here; $1/\chi_{j,t+1}^{\text{eff}}$ is a multiplicative gross-up (true cholera plus false positives among suspected cases) and so stays outside the Binomial. This is the unique relationship consistent with the joint probability of being both truly cholera-positive and presenting as a suspected case:

$$
P(\text{true}\cap\text{suspected}) = P(\text{true}\mid\text{suspected})\,P(\text{suspected}) = P(\text{suspected}\mid\text{true})\,P(\text{true}).
$$

Reporting thins the onsets rather than the symptomatic stock $I_{1,jt}$, which would count each person on every day they remain symptomatic (about $\gamma_1^{-1} = 10$ days). In the engine's mean-field `expected` mode the Binomial draw is replaced by its mean and the count is not rounded (see [Engine modes](#engine-modes)).

The effective PPV $\chi_{j,t+1}^{\text{eff}}$ switches between an endemic and an epidemic value depending on whether the local symptomatic prevalence at the end of the onset day, when the reported onsets have joined $I_1$, is below or above a per-location threshold $\eta_j$:

\begin{equation}
\chi_{j,t+1}^{\text{eff}} =
\begin{cases}
\chi^{\text{end}}, & \text{if} \ \ I_{1,\,j,t+1 - l_{\text{cases}}} \big/ N_{j,\,t+1 - l_{\text{cases}}} < \eta_j,\\[3pt]
\chi^{\text{epi}}, & \text{otherwise}.
\end{cases}
(\#eq:chi-eff)
\end{equation}

The prior on the care-seeking rate $\rho$ is derived from a random-effects meta-analytic pool of the two case-definition strata reported by [Wiens et al. 2025](https://pmc.ncbi.nlm.nih.gov/articles/PMC12013865/) -- general diarrhea (29.9%, 95% CI [25.3, 35.1] from 122 observations) and severe diarrhea + cholera (58.6%, 95% CI [39.9, 75.2] from 22 observations). Pooling both strata captures the severity spectrum of symptomatic cholera (mild-to-moderate + severe), avoiding the upward bias of the severe-only stratum (dominated by outbreak-response settings) and the downward bias of the general stratum (which includes many self-resolving mild episodes). The 95% confidence interval of the pooled mean is fit to a Beta distribution:

$$
\rho \sim \text{Beta}(5.38,\ 7.10),
(\#eq:rho)
$$

with mean 0.43 (Figure \@ref(fig:rho)A). Its default value is the pooled estimate itself, 0.42: roughly 42% of true symptomatic infections enter the surveillance pipeline as a suspected case. The endemic and epidemic PPVs are derived from the meta-analysis of [Wiens et al. 2023](https://journals.plos.org/plosmedicine/article?id=10.1371/journal.pmed.1004286), which reports suspected-case PPVs of 0.52 (95% interval 0.24--0.80) across all settings and 0.78 (0.40--0.99) during outbreaks. We fit Beta distributions to these medians and 95% intervals by least squares:

$$
\begin{aligned}
\chi^{\text{end}} \ \sim\ & \text{Beta}(5.56,\ 5.10) \quad \text{(endemic PPV, mean} \approx 0.52\text{)},\\
\chi^{\text{epi}} \ \sim\ & \text{Beta}(4.97,\ 1.58) \quad \text{(epidemic PPV, mean} \approx 0.76\text{)}.
\end{aligned}
(\#eq:chi-priors)
$$

The lower endemic PPV reflects the higher background rate of acute watery diarrhoea from other pathogens that is misclassified as cholera in non-outbreak settings, while the epidemic PPV is informed by laboratory-confirmed outbreak studies. The case reporting lag is a small truncated-normal prior:

$$
l_{\text{cases}} \sim \text{Truncnorm}(1,\ 1.5,\ 0,\ 7) \ \ \text{(days)}.
(\#eq:reporting-lag-cases)
$$

The epidemic threshold $\eta_j$ is a per-location daily symptomatic prevalence $I_1/N$ above which the location is in the epidemic regime. Its prior is a truncated normal centred on a location-specific value, with standard deviation 0.65 times that centre, truncated below at one tenth of the centre and above at ten times the centre or 0.01, whichever is smaller. The centre converts the location's median weekly reported incidence per person, over its weeks with a positive WHO, JHU or supplementary case count, into a symptomatic prevalence by the steady-state relation of the reporting chain: it is multiplied by $\chi^{\text{end}}/\rho$ and divided by $7\gamma_1$, at the default values of $\rho$, $\chi^{\text{end}}$ and $\gamma_1$. A location with fewer than 10 such weeks takes instead 0.7 reported cases per 100,000 people per week, a sub-Saharan reference value from [Zheng et al. 2022](https://doi.org/10.1016/j.ijid.2022.05.039). In the default configuration 11 locations use this fallback, and the centres, which are the default values of $\eta_j$, range from $6.7 \times 10^{-8}$ to $3.2 \times 10^{-5}$, so the upper bound is ten times the centre in every location.

A parallel observation process applies to cholera-attributable deaths. The outcome of a symptomatic infection is decided **at symptom onset**: each onset is fatal with probability $p^{\text{fatal}}_{jt}$ (Eq. \@ref(eq:p-fatal) in the [Case fatality rate](#case-fatality-rate) subsection), and fatal onsets never enter $I_1$. Each true cholera death is then captured by surveillance with probability $\rho_{\text{deaths}}$ and reported on the *case* lag $l_{\text{cases}}$, so a death is reported on the same day as its case, as the surveillance data record it. With the same indexing as Eq. \@ref(eq:reported-cases):

\begin{equation}
\begin{aligned}
\text{true deaths}_{jt} \ &\sim\ \text{Binom}\!\left(\text{onsets}_{jt},\ p^{\text{fatal}}_{jt}\right),\\[3pt]
\text{reported deaths}_{j,t+1} \ &\sim\ \text{Binom}\!\left(\text{true deaths}_{j,\,t - l_{\text{cases}}},\ \rho_{\text{deaths}}\right),
\end{aligned}
(\#eq:reported-deaths)
\end{equation}

where the first line thins the same onsets that feed the reported cases. The death-detection probability has a literature prior,

$$
\rho_{\text{deaths}} \ \sim\ \text{Beta}(36.95,\ 51.02) \quad \text{(mean} \approx 0.42,\ \text{sd} \approx 0.05\text{)},
(\#eq:rho-deaths)
$$

fit by quantile-matching a random-effects meta-analysis (DerSimonian-Laird, logit scale) of three SSA studies that directly measure cholera-death surveillance capture: [Routh et al. 2017](https://doi.org/10.3201/eid2313.170529) (Tanzania, 0.48), [Shikanga et al. 2009](https://doi.org/10.4269/ajtmh.2009.09-0400) (Kenya, 0.34), and [Bwire et al. 2013](https://doi.org/10.1371/journal.pntd.0002545) (Uganda, 0.50). The pooled mean is 0.42 with a 95% prediction interval of [0.16, 0.73] ($\tau^2 = 0.046$, $I^2 = 32\%$); see Figure \@ref(fig:rho-deaths-prior). The prior is the **informative variant** Beta(36.95, 51.02), fit to the 95% CI of the pooled mean (ESS $\approx$ 88, sd $\approx$ 0.05); the wider variant Beta(6.30, 8.52), kept for sensitivity analysis, reflects the between-study heterogeneity. Note that $\rho_{\text{deaths}}$ is **pinned at 0.42 rather than sampled** in calibration. It cancels exactly from the expected number of reported deaths: the per-onset fatality probability of Eq. \@ref(eq:p-fatal) divides by $\rho_{\text{deaths}}$ and the reporting draw of Eq. \@ref(eq:reported-deaths) multiplies by it, so the expected reported deaths from the onsets of day $t$ are $\mu_{jt}\,(\rho/\chi^{\text{epi}})\,\text{onsets}_{jt}$ whatever value is drawn. The cancellation holds in distribution, not only in expectation: a Binomial thinning of a Binomial draw is itself Binomial, so given the onsets the reported deaths are $\text{Binom}\big(\text{onsets}_{jt},\ \mu_{jt}\,\rho/\chi^{\text{epi}}\big)$. The prior therefore fixes the *interpretation* of the true-death stage -- what fraction of true cholera deaths the surveillance product is taken to represent, and hence the scale of the modelled true deaths -- rather than being informed by the deaths data. It is not entirely inert: it sets how many fatal onsets are withheld from $I_1$ (a transmission effect of at most a few percent, see the $R_0$ remark below) and where the bound $p^{\text{fatal}}_{jt} < 1$ falls. The conceptual framework separating facility CFR from community deaths comes from [Finger et al. 2024](https://doi.org/10.1016/S1473-3099(24)00237-8) (*Lancet Infect Dis*).

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/rho_deaths_prior} 

}

\caption{Prior for the cholera death-detection probability $\rho_{\text{deaths}}$. (A) Informative variant Beta(36.95, 51.02) (plum, solid) fit by quantile-matching the 95\% CI of the pooled mean from a random-effects meta-analysis of three SSA direct-capture studies (ESS $\approx$ 88, sd $\approx$ 0.05); its mean, 0.42, is the value $\rho_{\text{deaths}}$ is pinned at. The wider variant Beta(6.30, 8.52) (blue, dashed), kept for sensitivity analysis, reflects the between-study heterogeneity. Neither is sampled in calibration, because $\rho_{\text{deaths}}$ cancels from the expected reported deaths: the per-onset fatality probability divides by it and the reporting draw multiplies by it. (B) Per-study estimates, the pooled random-effects estimate and its 95\% prediction interval (logit-scale DerSimonian-Laird, k = 3, $\tau^2$ = 0.046, $I^2$ = 32\%).}(\#fig:rho-deaths-prior)
\end{figure}

\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/case_reporting_priors} 

}

\caption{Priors of the case observation model. (A) The care-seeking rate $\rho \sim \text{Beta}(5.38, 7.10)$ (mean $\approx 0.43$), fitted to the random-effects pool of the two case-definition strata of [Wiens et al. 2025](https://pmc.ncbi.nlm.nih.gov/articles/PMC12013865/) (points and 95\% intervals). (B) The endemic and epidemic positive predictive values $\chi^{\text{end}} \sim \text{Beta}(5.56, 5.10)$ (mean $\approx 0.52$) and $\chi^{\text{epi}} \sim \text{Beta}(4.97, 1.58)$ (mean $\approx 0.76$), fitted to the suspected-case PPVs of [Wiens et al. 2023](https://journals.plos.org/plosmedicine/article?id=10.1371/journal.pmed.1004286) in all settings and during outbreaks (medians and 95\% intervals).}(\#fig:rho)
\end{figure}

Apart from the noise of the transmission process itself, the reported cases and deaths of Equations \@ref(eq:reported-cases) and \@ref(eq:reported-deaths) carry only the binomial noise of these reporting stages, whereas surveillance counts typically scatter more widely about their expected values. Calibration therefore scores reported cases with a Negative Binomial whose dispersion is estimated from weekly totals (by default one cell per day, optionally one per reporting week), and weekly reported deaths with a quasi-Poisson likelihood of dispersion $\varphi_j$ (see the [Case fatality rate](#case-fatality-rate) subsection). The posterior predictive intervals of the calibrated model add observation noise at these dispersions to the simulated weekly counts, whichever rule scored the cases, while its central lines summarise the simulated counts themselves (see [Posterior predictive intervals](#posterior-predictive-intervals) on the Model Calibration page).


### Case fatality rate {#case-fatality-rate}

We parameterise cholera mortality directly by the time-varying **reported case fatality ratio** $\mu_{jt}$: the expected number of reported deaths per reported suspected case in location $j$ on day $t$, which is the quantity that surveillance measures. The engine converts $\mu_{jt}$ on each day into the probability that a symptomatic onset is fatal:

\begin{equation}
p^{\text{fatal}}_{jt} \;=\; \mu_{jt}\,\frac{\rho}{\rho_{\text{deaths}}\,\chi^{\text{epi}}}.
(\#eq:p-fatal)
\end{equation}

Where, $\rho$ is the care-seeking probability, $\chi^{\text{epi}}$ the epidemic-period PPV and $\rho_{\text{deaths}}$ the death-detection probability defined in the previous subsection. A configuration for which $p^{\text{fatal}}_{jt} \ge 1$ at any location and day is refused rather than clamped. Because reported cases (Eq. \@ref(eq:reported-cases)) and reported deaths (Eq. \@ref(eq:reported-deaths)) are drawn from the same onsets, taking expectations over the reports of one day's onsets gives

$$
\frac{\mathbb{E}[\text{reported deaths}]}{\mathbb{E}[\text{reported cases}]} \;=\; \frac{\rho_{\text{deaths}}\,p^{\text{fatal}}_{jt}}{\rho\,/\,\chi^{\text{eff}}} \;=\; \mu_{jt}\,\frac{\chi^{\text{eff}}}{\chi^{\text{epi}}},
$$

up to the rounding in Eq. \@ref(eq:reported-cases), where $p^{\text{fatal}}_{jt}$ and $\mu_{jt}$ are those of the onset day $t$ and $\chi^{\text{eff}}$ is the PPV of Eq. \@ref(eq:chi-eff) applied to the reports of these onsets. Thus, in the epidemic regime ($\chi^{\text{eff}} = \chi^{\text{epi}}$) the modelled reported CFR equals $\mu_{jt}$ exactly, and in the endemic regime it is $\mu_{jt}\,\chi^{\text{end}}/\chi^{\text{epi}}$ (approximately $0.69\,\mu_{jt}$ at the prior means). Neither $\sigma$, $\gamma_1$ nor $\rho_{\text{deaths}}$ enters this ratio, so no derivation through the recovery dwell or the symptomatic stock is needed. At the default configuration $p^{\text{fatal}}_{jt}$ has a median of 2.8% of symptomatic onsets (range 0.2--10%). Fatal onsets leave the population at onset and never enter $I_1$, so they neither shed into $W$ nor contribute to the force of infection. (The engine's `replay` mode, which exists to verify the engine draw for draw against laser-cholera, keeps that engine's daily mortality hazard on $I_1$; the production `rng` mode and the mean-field `expected` mode use the form described here. See [Engine modes](#engine-modes).)

**Prior for $\mu_{jt}$.** The prior centre of $\mu_{jt}$ comes from a hierarchical binomial GAM (`est_CFR_hierarchical()`) fit by fREML with `mgcv::bam()` to every country-year of the WHO annual cholera record from 1970 onward, for every country in the file (not only the 40 MOSAIC locations, so that the additional countries inform the global curve). For country $j$ in calendar year $\text{yr}$, with $D_{j,\text{yr}}$ reported deaths among $C_{j,\text{yr}}$ reported cases,

\begin{equation}
D_{j,\text{yr}} \sim \text{Binom}\!\left(C_{j,\text{yr}},\ p_{j,\text{yr}}\right), \qquad
\text{logit}\,p_{j,\text{yr}} \;=\; f(\text{yr}) + u_j + g_j(\text{yr}) + e_{j,\text{yr}},
(\#eq:cfr-gam)
\end{equation}

where $f$ is a global smooth trend, $u_j \sim \mathcal{N}(0,\ \text{sd}_{\text{country}}^2)$ is a country random intercept, $g_j$ is a country-specific penalised trend (a factor smooth, shrunk toward the global curve), and $e_{j,\text{yr}} \sim \mathcal{N}(0,\ \text{sd}_{\text{year}}^2)$ is a country-year random effect that absorbs the large year-to-year scatter of annual CFR. A calendar year still in progress when its WHO dashboard snapshot was taken is excluded, because its deaths lag its cases. The point estimate for a country-year excludes $e_{j,\text{yr}}$, so it is the mean of that year's reported CFR on the logit scale (the median, not the mean, on the probability scale), and each estimate carries the standard error $\text{se}_{j,\text{yr}}$ of $f + u_j + g_j$. Years after the data are carried forward: the global trend is held flat after the last year in the data, and each country's trend after that country's own last WHO-annual year. In the fit behind the default configuration $\text{sd}_{\text{year}} \approx 0.70$ on the logit scale; $\text{sd}_{\text{country}}$ is weakly identified (the factor smooth carries its own per-country intercept) but no MOSAIC location depends on it, since all 40 appear in the WHO annual data.

The annual centres are expanded to the daily matrix $\mu^{0}_{jt}$ (locations $\times$ days) that the engine reads as `config$mu_jt` by `make_mu_jt()`: the logit-scale centres are interpolated linearly between 1 July anchors of consecutive years and held flat before the 1 July anchor of the first estimated year and after that of the last (the estimated years include three carried-forward years past the last WHO-annual year). A simulation run from a configuration draws its deaths at $\mu_{jt} = \mu^{0}_{jt}$.

**Integrating $\mu_{jt}$ out of the deaths likelihood.** In calibration $\mu_{jt}$ is not sampled. Given one simulated path, the expected reported deaths on each day are $\mu_{jt}$ times a known exposure, $(\rho/\chi^{\text{epi}})\,\text{onsets}_{jt}$, the path's simulated symptomatic onsets on the onset day, so the level of the reported CFR can be solved for per path (`calc_log_likelihood_deaths_integrated()`). The reported CFR is modelled as the prior centre shifted on the logit scale by a location offset and one level per calendar year:

\begin{equation}
\text{logit}\,\mu_{jt} \;=\; \text{logit}\,\mu^{0}_{jt} \;+\; \xi_j \;+\; \sum_{\text{yr}} B_{\text{yr}}(t)\, e_{j,\text{yr}},
(\#eq:mu-jt)
\end{equation}

$$
\xi_j \sim \mathcal{N}\!\left(0,\ \text{sd}_{\text{product}}^2 + \overline{\text{se}^2_{j}}\right), \qquad
e_{j,\text{yr}} \sim
\begin{cases}
\mathcal{N}\!\left(0,\ \text{sd}_{\text{year}}^2\right), & \text{yr} \le \text{yr}^{\ast}_j,\\[3pt]
\mathcal{N}\!\left(\bar{e}_j,\ \text{sd}_{\text{year}}^2\right), & \text{yr} > \text{yr}^{\ast}_j.
\end{cases}
$$

Where, $\xi_j$ is the location offset, whose prior variance adds $\text{sd}_{\text{product}} = 0.3$ (the residual error of the GAM centre against the observed reported CFR in the calibration window) to $\overline{\text{se}^2_{j}}$, the mean squared GAM standard error $\text{se}_{j,\text{yr}}^2$ over the calendar years of the scored window that carry deaths observations; $e_{j,\text{yr}}$ is the deviation for calendar year $\text{yr}$ -- the country-year effect of Eq. \@ref(eq:cfr-gam), now estimated from the weekly surveillance given the simulated path -- with the GAM's country-year SD $\text{sd}_{\text{year}}$; and $B_{\text{yr}}(t)$ equals 1 inside calendar year $\text{yr}$ and blends linearly into the next year over the 60 days centred on each 1 January (weight 0.5 on each year on 1 January), so the reported CFR has no step at a year boundary. Each deviation is a *level* for its year: a year observed only in part is fitted to the months observed and applied unchanged to the rest of that year. $\text{yr}^{\ast}_j$ is the latest year observed past its New Year blend (the year of the last scored day minus 30 days), and every later year is a *forecast year* whose deviation is centred on the forecast shift $\bar{e}_j$ described below (zero during calibration).

Deaths are scored at the weekly reporting cadence with a quasi-Poisson likelihood. For location $j$ and reporting week $w$ (the week boundary is detected per location; a week cut by the edge of the scored window is scored on its own days), let $D_{jw}$ be the observed deaths and

$$
m_{jw} \;=\; \sum_{t \in w} \mu_{jt}\,\frac{\rho}{\chi^{\text{epi}}}\,\text{onsets}_{jt} \;+\; m^{\text{bg}}_j
$$

the expected reported deaths, with the CFR and onsets both taken at the onset day of the deaths reported in week $w$. The deaths log-likelihood of location $j$ given $(\xi_j, e_{j,\cdot})$ is

\begin{equation}
\ell_j \;=\; \frac{1}{\varphi_j}\sum_{w} \bar{w}_{jw}\left[D_{jw}\log m_{jw} - m_{jw} - \log D_{jw}!\right].
(\#eq:deaths-quasipoisson)
\end{equation}

Where, $\bar{w}_{jw}$ is the mean scoring weight of the week's days (the per-observation confidence weights are rescaled so that they redistribute, but do not change, the location's total weight); $m^{\text{bg}}_j = \max\!\left(10^{-4},\ 0.02\,\bar{D}_j\right)$ is a small additive background, 2% of the location's mean scored weekly deaths (the cases channel's relative floor, `control$likelihood$eps_rel_cases`), so that a week with observed deaths but no simulated onsets costs a bounded amount; and $\varphi_j \ge 1$ is a per-location dispersion, the quasi-Poisson dispersion of observed weekly deaths about a year-specific multiple of observed weekly cases (a log-link fit with the cases as offset and one effect per year), floored at 1 and set to 1 when a location's weeks with a positive case count hold fewer than 10 deaths or number fewer than their calendar years plus three; weeks that fall in a single calendar year are fitted with one year effect. When the configuration carries the surveillance trust tiers `reported_tier` (see [Surveillance reconciliation](#surveillance-reconciliation) on the Data page), $\varphi_j$ is estimated from the observed weeks only, those whose days are all observed: a reconstructed week (a WHO multi-week report spread over its weeks, deaths and cases alike) or an imputed one has a synthetic shape, so its scatter about the cases is not the reporting noise that $\varphi_j$ describes. A location whose observed weeks alone are too few keeps the estimate from all its scored weeks rather than taking $\varphi_j = 1$, and every scored week is still scored. The Poisson score for the CFR level is total-preserving up to the prior shrinkage, the background and the logit link's $(1-\mu_{jt})$ factor, so given a path the fitted reported CFR approximately reproduces the observed deaths totals; a negative-binomial score would weight low-count weeks far above the peak weeks and bias the level. For each location the offsets are fitted by Newton's method, and the deaths contribution to the calibration log-likelihood is the Laplace approximation to the marginal likelihood at the mode $(\hat\xi_j, \hat{e}_{j,\cdot})$, which has $K_j$ components (the offset and one deviation per calendar year of the simulation window),

$$
\log \mathcal{L}^{\text{deaths}}_j \;\approx\; \ell_j(\hat\xi_j, \hat{e}_{j,\cdot}) + \log P(\hat\xi_j, \hat{e}_{j,\cdot}) + \tfrac{K_j}{2}\log 2\pi - \tfrac{1}{2}\log\det\!\left(-\mathbf{H}_j\right),
$$

where $\mathbf{H}_j$ is the Hessian of the log posterior at the mode. This term enters the total log-likelihood of the calibration chapter weighted by $w_{\text{deaths}}$ and $w_j$; when the reported CFR is integrated out, the level-dependent deaths shape terms (peak magnitude, cumulative progression and WIS) are dropped, because they would score engine deaths drawn at the prior $\mu^{0}_{jt}$.

**Posterior deaths and forecasts.** Because fatal onsets are the only route by which deaths feed back on transmission, the deaths of each posterior ensemble member can be redrawn after its simulation. For each stochastic run of each member and each location we fit $(\xi_j, e_{j,\cdot})$ to the observed deaths given that member's onsets, draw them from the Laplace posterior, rebuild the daily $\mu_{jt}$ with the same year basis, and draw true and reported deaths with Eqs. \@ref(eq:p-fatal) and \@ref(eq:reported-deaths). A draw that would need $p^{\text{fatal}}_{jt} \ge 1$ is redrawn (up to 20 times, then the mode is used); a location whose posterior mode itself is infeasible -- a path with far too few onsets for the observed deaths -- keeps the engine's deaths at the prior $\mu^{0}_{jt}$ and is counted and reported, rather than the member being dropped. The redraw ignores the small transmission effect of the difference between the prior and posterior $p^{\text{fatal}}_{jt}$. The resulting reported CFR by location and year (the weighted median and 95% interval, over members and their stochastic runs, of each run's mean daily $\mu_{jt}$ in that year, beside the prior's mean daily $\mu^{0}_{jt}$) is written to `cfr_posterior.csv`; it is conditional on each member's modelled cases, so a year whose cases a member over-predicts receives a lower CFR. The medoid configuration's $\mu_{jt}$ is shifted per calendar year on the logit scale, with the same blend, so that each year's mean daily reported CFR matches the posterior median from the medoid's own stochastic ensemble (the run-level `cfr_posterior.csv` is used only if that ensemble fails).

Forecast years carry the ensemble's latest calibrated CFR rather than reverting to the prior level. After calibration, one stochastic run of each posterior member gives its posterior-mode deviation for $\text{yr}^{\ast}_j$, and the forecast shift $\bar{e}_j$ is the weighted mean of these over members. Averaging keeps the CFR change the members share while discarding each member's own case error in $\text{yr}^{\ast}_j$, which its deviation also absorbs. The same $\bar{e}_j$ centres every forecast year's deviation in the ensemble, the medoid, `cfr_posterior.csv` and any post hoc re-run from the saved deaths integration.

A configuration that carries the mortality fields of the hazard-based mortality model (`mu_j_baseline`, `mu_j_epidemic_factor`, `CFR_target` or `mu_j`) is run with its `CFR_target` as a constant $\mu_{jt}$, with a warning and ignoring any `mu_jt` matrix it carries, and is refused if it has no `CFR_target`. The fields `delta_reporting_deaths` and `mu_j_slope` are accepted and ignored.

The table and figures below summarise the observed WHO AFRO reported CFR from 2014 onward. They are descriptive: the per-country Beta shapes are not used as model priors.



Table: (\#tab:cfr)Reported case fatality ratios (CFR) from 2014 to 2025 with their 95% confidence intervals and the shape parameters of the Beta distributions fitted to them, for the WHO African Region and its countries.

|Country                      | Cases (2014-2025)| Deaths (2014-2025)|   CFR| CFR Lower| CFR Upper| Beta Shape1| Beta Shape2|
|:----------------------------|-----------------:|------------------:|-----:|---------:|---------:|-----------:|-----------:|
|AFRO Region                  |           1444871|              28215| 0.020|     0.019|     0.020|   28129.179| 1412325.180|
|Angola                       |             38984|                969| 0.025|     0.023|     0.026|     953.638|   37395.542|
|Benin                        |              3617|                 56| 0.015|     0.012|     0.020|      52.836|    3333.368|
|Burkina Faso                 |                 7|                  0| 0.020|     0.019|     0.020|   28129.179| 1412325.180|
|Burundi                      |              9186|                 57| 0.006|     0.005|     0.008|      53.820|    8552.414|
|Cameroon                     |             29981|                926| 0.031|     0.029|     0.033|     910.950|   28569.445|
|Chad                         |              4338|                257| 0.059|     0.052|     0.067|     249.279|    3951.948|
|Comoros                      |             11171|                153| 0.014|     0.012|     0.016|     147.348|   10580.402|
|Congo                        |               970|                 77| 0.079|     0.063|     0.098|      73.029|     842.449|
|Cote d'Ivoire                |               949|                 38| 0.040|     0.028|     0.055|      35.465|     840.642|
|Democratic Republic of Congo |            392319|               7889| 0.020|     0.020|     0.021|    7843.949|  382213.550|
|Eswatini                     |                 2|                  0| 0.020|     0.019|     0.020|   28129.179| 1412325.180|
|Ethiopia                     |             82536|               1015| 0.012|     0.012|     0.013|     999.365|   80230.442|
|Ghana                        |             36994|                302| 0.008|     0.007|     0.009|     293.808|   35644.339|
|Guinea                       |                 1|                  0| 0.020|     0.019|     0.020|   28129.179| 1412325.180|
|Guinea-Bissau                |                11|                  2| 0.020|     0.019|     0.020|   28129.179| 1412325.180|
|Kenya                        |             48656|                709| 0.015|     0.014|     0.016|     696.033|   47040.922|
|Liberia                      |               580|                  0| 0.000|     0.000|     0.006|       0.500|     580.500|
|Malawi                       |             63060|               1858| 0.029|     0.028|     0.031|    1836.401|   60476.465|
|Mali                         |                12|                  4| 0.020|     0.019|     0.020|   28129.179| 1412325.180|
|Mozambique                   |             91969|                392| 0.004|     0.004|     0.005|     382.590|   89277.356|
|Namibia                      |               578|                 14| 0.024|     0.013|     0.040|      12.704|     496.068|
|Niger                        |             12705|                357| 0.028|     0.025|     0.031|     347.935|   12019.841|
|Nigeria                      |            289605|               7790| 0.027|     0.026|     0.027|    7745.079|  280174.350|
|Rwanda                       |               765|                  0| 0.000|     0.000|     0.005|       0.500|     765.500|
|Somalia                      |            134839|               1849| 0.014|     0.013|     0.014|    1827.633|  131421.924|
|South Africa                 |              1403|                 47| 0.033|     0.025|     0.044|      44.123|    1261.285|
|South Sudan                  |            127398|               2274| 0.018|     0.017|     0.019|    2250.175|  123789.226|
|Sudan                        |               362|                 11| 0.030|     0.015|     0.054|       9.906|     303.917|
|Tanzania                     |             50270|                727| 0.014|     0.013|     0.016|     713.862|   48618.232|
|Togo                         |               851|                 40| 0.047|     0.034|     0.063|      37.372|     749.656|
|Uganda                       |              9461|                181| 0.019|     0.016|     0.022|     174.775|    8939.112|
|Zambia                       |             31790|                912| 0.029|     0.027|     0.031|     897.087|   30358.670|
|Zimbabwe                     |             46155|                812| 0.018|     0.016|     0.019|     798.052|   44540.049|




\begin{figure}

{\centering \includegraphics[width=1\linewidth]{figures/case_fatality_ratio_and_cases_total_by_country} 

}

\caption{Case Fatality Rate (CFR) and Total Cases by Country in the AFRO Region from 2014 through the last complete calendar year (a year still in progress when its WHO dashboard snapshot was taken is excluded, because its deaths lag its cases). Panel A: Case Fatality Ratio (CFR) with 95\% confidence intervals. Panel B: total number of cholera cases. The AFRO Region is highlighted in black; countries with fewer than 3/0.02 = 150 total reported cases are assigned the mean CFR for AFRO.}(\#fig:cfr-cases)
\end{figure}



\begin{figure}

{\centering \includegraphics[width=0.95\linewidth]{figures/case_fatality_ratio_beta_distributions} 

}

\caption{Beta distributions of the overall Case Fatality Rate (CFR) from 2014 onward for the AFRO region (black) and for the countries with the highest and lowest CFR, on a square-root density scale. With about 1.4 million reported cases, the AFRO distribution is a narrow spike at about 2\%.}(\#fig:cfr-beta)
\end{figure}




## Demographics

The model includes demographic change through a birth rate $b_{jt}$ and a background death rate $d_{jt}$ for each location, both per person per day. They are derived from the crude birth and death rates of the United Nations Department of Economic and Social Affairs Population Division [World Population Prospects 2024](https://population.un.org/wpp/), held constant within each calendar year, so that they change on each 1 January; the death rate excludes the reported cholera deaths of the WHO annual record, which the model produces itself. Each day the engine adds births to $S_{jt}$ as a Poisson draw with mean $b_{jt} N_{jt}$, and removes background deaths from every compartment, each person dying with probability $1 - e^{-d_{jt}}$. The population $N_j$ on the first day is the World Population Prospects estimate for the starting year. Table \@ref(tab:demographics) lists the values of the default configuration at its start.



Table: (\#tab:demographics)Demographics of the 40 locations of the default configuration on its first day, 1 January 2018: the population, and the birth and background death rates of 2018 expressed per 1,000 people per year (the engine uses them per person per day). Source: UN World Population Prospects 2024.

|Country                      |  Population| Births per 1,000 per year| Deaths per 1,000 per year|
|:----------------------------|-----------:|-------------------------:|-------------------------:|
|Angola                       |  31,297,155|                      40.1|                       7.9|
|Benin                        |  12,383,348|                      37.0|                       9.5|
|Botswana                     |   2,299,141|                      25.9|                       6.7|
|Burkina Faso                 |  20,438,288|                      36.0|                       8.8|
|Burundi                      |  11,859,446|                      37.2|                       7.6|
|Cameroon                     |  24,806,383|                      36.9|                       8.4|
|Central African Republic     |   4,878,657|                      43.8|                      12.4|
|Chad                         |  16,156,530|                      44.4|                      12.8|
|Congo                        |   5,483,118|                      32.8|                       6.8|
|Côte d’Ivoire                |  27,464,173|                      35.1|                       8.8|
|Democratic Republic of Congo |  90,047,644|                      42.9|                       9.6|
|Equatorial Guinea            |   1,616,422|                      32.4|                       8.7|
|Eritrea                      |   3,192,760|                      29.2|                       6.5|
|Eswatini                     |   1,168,929|                      26.4|                       9.8|
|Ethiopia                     | 112,664,152|                      33.4|                       6.6|
|Gabon                        |   2,212,318|                      30.5|                       6.8|
|Gambia                       |   2,399,632|                      32.3|                       7.0|
|Ghana                        |  30,637,585|                      28.4|                       7.4|
|Guinea                       |  12,704,774|                      36.3|                      10.1|
|Guinea-Bissau                |   1,922,168|                      32.4|                       8.0|
|Kenya                        |  50,207,107|                      29.0|                       7.2|
|Liberia                      |   4,944,726|                      33.0|                       8.6|
|Malawi                       |  18,528,081|                      33.2|                       6.5|
|Mali                         |  20,442,030|                      42.6|                       9.8|
|Mauritania                   |   4,337,685|                      36.6|                       6.3|
|Mozambique                   |  29,018,644|                      39.4|                       8.3|
|Namibia                      |   2,577,326|                      29.1|                       8.1|
|Niger                        |  22,188,069|                      44.2|                       9.8|
|Nigeria                      | 204,938,755|                      35.7|                      12.9|
|Rwanda                       |  12,487,996|                      31.2|                       6.2|
|Senegal                      |  15,914,498|                      31.6|                       6.1|
|Sierra Leone                 |   7,554,563|                      33.3|                       9.7|
|Somalia                      |  15,452,487|                      45.7|                      12.4|
|South Africa                 |  58,613,001|                      19.8|                       8.8|
|South Sudan                  |  10,122,977|                      29.1|                      12.4|
|Tanzania                     |  57,437,145|                      37.3|                       6.4|
|Togo                         |   8,258,778|                      33.4|                       8.6|
|Uganda                       |  41,565,831|                      37.7|                       5.6|
|Zambia                       |  17,973,569|                      35.5|                       6.8|
|Zimbabwe                     |  15,034,452|                      31.3|                       8.3|






## The basic reproductive number \(R_{0,j}\)

To evaluate the *intrinsic* transmission potential of *Vibrio cholerae* in each country \(j\), we compute a location‐specific basic reproductive number.  Vaccination, susceptible depletion, and cross-border travel are set to zero; only baseline contact rates and local WASH coverage remain.

> **What MOSAIC computes.** This basic reproductive number \(R_{0,j}\) and the mechanistic effective reproductive number \(R_{jt}^{\mathrm{mech}}\) that follows are presented here as **reference theory**. MOSAIC computes neither. The reproductive number it reports is the **Cori** effective reproductive number \(R_{jt}^{\mathrm{cori}}\) (see the Cori section below), computed post hoc from a calibration's output with `add_reproductive_numbers()`.

### Effective removal rate

The mean infectious period combines symptomatic (\(\gamma_1^{-1}\)) and asymptomatic (\(\gamma_2^{-1}\)) durations, weighted by the symptomatic proportion \(\sigma\):

\begin{equation}
\gamma_{\mathrm{eff}}
  = \left[\frac{\sigma}{\gamma_1}
          +\frac{1-\sigma}{\gamma_2}\right]^{-1}.
(\#eq:gamma-eff)
\end{equation}

### Worst-case environmental persistence

Following the "upper-bound" convention for \(R_0\), the pathogen-decay rate is fixed at its **slowest** value for the given parameters, the decay at full suitability (\(\psi_{jt} = 1\) in Eq. \@ref(eq:delta)):

\[
\widehat{\delta}_j
  = \frac{1}{\text{days}_{\text{long}}},
  \qquad
  \text{days}_{\text{long}} = \text{days}_{\text{short}} + \text{days}_{\text{spread}}.
\]

In the default configuration $\text{days}_{\text{long}} = 200$ days, so \(\widehat{\delta}_j = 1/200\;\text{day}^{-1}\). This is a central value of its prior, not a high one: the sum of the priors of $\text{days}_{\text{short}}$ and $\text{days}_{\text{spread}}$ (Equation \@ref(eq:decay-priors)) has a median of about 197 days and a 95% interval of about 42--353 days.

Because \(R_{0,j}^{\text{env}}\propto 1/\widehat{\delta}_j\), fixing \(\widehat{\delta}_j\) at the slowest decay (longest persistence) **maximizes** the environmental contribution. \(R_{0,j}^{\text{env}}(\widehat{\delta}_j)\) is therefore a deliberate **sensitivity ceiling**, not the realized environmental reproduction number: the decay rate that actually governs dynamics is the time-varying, suitability-driven \(\delta_{jt}\) of Eq. \@ref(eq:delta), which is never slower (\(\delta_{jt}\ge\widehat{\delta}_j\) at every suitability) and shortens reservoir persistence whenever \(\psi_{jt} < 1\). \(R_{0,j}^{\text{env}}(\widehat{\delta}_j)\) should be presented as an upper envelope on intrinsic environmental potential, not as an operative rate.

### Decomposition of \(R_{0,j}\)

*Human-to-human contribution (reference case \(\alpha_1 = \alpha_2 = 1\))*

\[
R_{0,j}^{\text{hum}}
  = \beta_{j0}^{\text{hum}}
    \left[\frac{\sigma}{\gamma_1}
          +\frac{1-\sigma}{\gamma_2}\right].
\]

This expression holds for the mass-action reference case \(\alpha_1 = \alpha_2 = 1\) of the human force of infection (Eq. \@ref(eq:foi-human)), not for the engine's exponents. With \(\alpha_1 < 1\) (0.27 in the default configuration) the force of infection is not linear in \(I\) near the disease-free state, where its derivative grows without bound, so no next-generation \(R_0\) exists for the human route; and with \(\alpha_2 \neq 1\) (0.5 by default) the human route scales with \(N_j^{1-\alpha_2}\). \(R_{0,j}^{\text{hum}}\) is therefore a reference scale for \(\beta_{j0}^{\text{hum}}\), not the engine's invasion threshold.

*Environment-to-human contribution*

\[
R_{0,j}^{\text{env}}
  = \frac{\beta_{j0}^{\text{env}}\,(1-\theta_j)^{2}}
         {\kappa\,\widehat{\delta}_j}
    \left[\zeta_1\frac{\sigma}{\gamma_1}
          +\zeta_2\frac{1-\sigma}{\gamma_2}\right].
\]

The \(1/\kappa\) factor here is the *linearization* of the saturating per-capita dose-response \((W/N)/(\kappa+W/N)\) (Eq. \@ref(eq:foi-environment)) evaluated at the **disease-free equilibrium**, where the reservoir is empty (\(W\!\to\!0\)) and the population is fully susceptible (\(S_j\!\approx\!N_j\)): the derivative of the dose-response is \(\partial\,[(W/N_j)/(\kappa+W/N_j)]/\partial W = 1/(\kappa N_j)\), and multiplying by the \(S_j \approx N_j\) susceptibles it acts on gives \(1/\kappa\). The same cancellation applies to the mechanistic numbers below, where the susceptible fraction \(f_{jt}\) carries the \(S_{jt}/N_{jt}\) factor. Consequently \(R_{0,j}^{\text{env}}\) measures the *invasion potential* of *V. cholerae* into a pathogen-free reservoir — the secondary infections a single introduction would seed before the reservoir has accumulated. It is **not** the operative environmental transmission during an established outbreak: once \(W/N_j\) is large compared with \(\kappa\) the dose-response saturates near unity, the marginal effect of additional shedding collapses, and the effective environmental transmission is far below the \(1/\kappa\)-scaled invasion value. \(R_{0,j}^{\text{env}}\) should therefore be read as an introduction-phase quantity, not as the realised environmental reproduction number mid-epidemic.

*Total basic reproductive number*

\[
R_{0,j}
  = R_{0,j}^{\text{hum}} + R_{0,j}^{\text{env}}.
\]

This additive decomposition is **exact**, not an approximation: because both transmission routes — the human force of infection \(\Lambda\) and the environmental force of infection \(\Psi\) — deposit newly infected individuals into the *single* Exposed compartment \(E\), the next-generation transmission matrix \(F\) is rank one. The spectral radius of a rank-one matrix equals its trace, so \(R_{0,j}\) is simply the sum of the two route-specific contributions, with no square-root or dominant-eigenvalue coupling between them. (With separate exposed compartments per route the matrix would not be rank one, and \(R_{0,j}\) would be its dominant eigenvalue.)

The durations \(1/\gamma_k\) are those of continuous time. In the engine's daily steps a person leaves \(I_1\) with daily probability \(1-e^{-\gamma_1}\), so the expected time in \(I_1\) is \(1/(1-e^{-\gamma_1})\) days, 10.5 rather than 10 days at \(\gamma_1 = 0.1\) (2.5 rather than 2 days in \(I_2\) at \(\gamma_2 = 0.5\)), which raises the bracket of the human route by about 11% and that of the environmental route by about 5% at the default parameters (compare \(D_{\mathrm{hum}}\) in Eq. \@ref(eq:gen-time-human)).

This \(R_{0,j}\) also drops two small losses. Background mortality \(d_{jt}\) removes individuals from \(E\), \(I_1\) and \(I_2\), and including it would scale each route by factors of order \(\iota/(\iota+d_{jt})\) and \(\gamma_k/(\gamma_k+d_{jt})\). Cholera mortality does not act as an exit rate from \(I_1\): a fatal symptomatic onset is removed at onset and never enters \(I_1\) (Eq. \@ref(eq:p-fatal)), so it would multiply the symptomatic terms \(\sigma/\gamma_1\) and \(\zeta_1\sigma/\gamma_1\) by \((1-p^{\text{fatal}}_{jt})\), a reduction of about 3% at the median default \(p^{\text{fatal}}_{jt}\) (at most about 10%). The removal terms therefore use \(\iota\) and \(\gamma_{1},\gamma_{2}\) alone, and both omitted factors are close to 1 for cholera.

### Interpretation

* **\(R_{0,j}^{\text{hum}}\)** dominates in settings with high baseline contact (\(\beta_{j0}^{\text{hum}}\)) and short infectious periods.  
* **\(R_{0,j}^{\text{env}}\)** grows when WASH access is poor (\(\theta_j\!\to\!0\)) and pathogen survival is long (small \(\widehat{\delta}_j\), \(1/200\;\text{day}^{-1}\) in the default configuration).
  Because the WASH factor appears squared, improving basic services reduces both contamination and ingestion, driving \(R_{0,j}^{\text{env}}\) down rapidly.

\(R_{0,j}\) is a strictly **within-patch** quantity: the stated convention zeroes cross-border travel, so each \(R_{0,j}\) describes invasion in patch \(j\) treated in isolation. The per-patch \(R_{0,j}\) values therefore **cannot be summed or averaged into a single metapopulation \(R_0\)** — that operation has no epidemiological meaning here. A true network-level \(R_0\) would be the spectral radius of the *full* multi-patch next-generation matrix, in which patches are coupled through the mobility terms \(\tau_i\pi_{ij}\) (Eq. \@ref(eq:foi-human)) and through any shared environmental exposure; MOSAIC does not compute that coupled eigenvalue. The \(R_{0,j}\) reported here are patch-isolated reference scales, and metapopulation-level invasion should be assessed from the coupled system directly rather than aggregated from them.

These patch-specific numbers serve as a reference scale for the effective reproductive numbers reported later. They provide an upper ceiling only **conditionally** — when the susceptible fraction satisfies \(f_{jt}\le 1\) and the time-varying transmission rates stay at or below baseline (\(\beta_{jt}\le\beta_{j0}\); the decay always satisfies \(\delta_{jt}\ge\widehat{\delta}_j\)); seasonal and suitability forcing can push \(\beta_{jt}>\beta_{j0}\) at peak season, in which case the mechanistic \(R_{jt}^{\mathrm{mech}}\) can exceed \(R_{0,j}\) (see the mechanistic-number section below).




## The mechanistic effective reproductive number \(R_{jt}^{\mathrm{mech}}\)

We distinguish **two effective-reproductive-number estimands** that answer different questions and will **not** be numerically equal in general (MOSAIC computes only the Cori estimator; see the note in the basic reproductive number section above):

* **\(R_{jt}^{\mathrm{mech}}\)** (this section) — the *mechanistic* (next-generation-matrix–scaled) number. It is the basic reproductive number \(R_{0,j}\) re-evaluated with the current susceptible fraction \(f_{jt}=(1-\tau_j)S_{jt}/N_{jt}\), the time-varying transmission rates \(\beta_{jt}^{\text{hum}},\beta_{jt}^{\text{env}}\), and the time-varying environmental decay \(\delta_{jt}\). It is a *forward* quantity derived from the model's parameters and current state, and answers: *given the model mechanism and the present state, how many secondary infections does a typical case produce?*
* **\(R_{jt}^{\mathrm{cori}}\)** (next section) — the *Cori* instantaneous estimator (Cori et al. 2013), computed from the realised route incidence and route-specific generation-interval kernels, as \(R_{jt}^{\mathrm{hum}} + R_{jt}^{\mathrm{env}}\). It is a *backward/observational* quantity and answers: *given the incidence trajectory and an assumed generation interval, what reproductive number is consistent with the observed growth?*

The two are different estimands, not two estimators of the same number. The mechanistic form documented below comes in an **intrinsic** variant (resident–resident transmission only) and an **extrinsic** variant (adding cross-border importation); it is provided as **reference theory**, and MOSAIC does not compute it. Like \(R_{0,j}^{\text{hum}}\), its human-route terms are written for the reference case \(\alpha_1 = \alpha_2 = 1\) of Eq. \@ref(eq:foi-human); under the engine's exponents the human transmission per infection depends on prevalence, scaling with \(I^{\alpha_1-1}\) (see the caveats of the Cori section), and the durations are the continuous-time ones discussed above.

### Intrinsic mechanistic number \(R_{jt}^{\mathrm{mech,intr}}\)

The **intrinsic** mechanistic number measures the secondary cases produced *within* location \(j\) when only resident–resident transmission pathways are active.

*Susceptible fraction*
\[
f_{jt}
  = (1-\tau_j)\,
    \frac{S_{jt}}{N_{jt}} .
\]

*Effective removal rate*  
\[
\gamma_{\mathrm{eff}}
  = \left[\frac{\sigma}{\gamma_1}
          +\frac{1-\sigma}{\gamma_2}\right]^{-1}.
\]

*Environmental decay*  
\[
\delta_{jt}
  = \frac{1}{\text{days}_{\text{short}}
             +\text{pbeta}(\psi_{jt}\,|\,s_1,s_2)
              \bigl(\text{days}_{\text{long}}-\text{days}_{\text{short}}\bigr)} .
\]

*Analytic expression*
\[
R_{jt}^{\mathrm{mech,intr}}
  = f_{jt}\Bigl[
        \beta_{jt}^{\text{hum}}\,(1-\tau_j)
        \Bigl(\frac{\sigma}{\gamma_1}
              +\frac{1-\sigma}{\gamma_2}\Bigr)
      + \frac{\beta_{jt}^{\text{env}}\,(1-\theta_j)^{2}}
             {\kappa\,\delta_{jt}}
        \Bigl(\zeta_1\frac{\sigma}{\gamma_1}
              +\zeta_2\frac{1-\sigma}{\gamma_2}\Bigr)
    \Bigr].
\]

The factor \((1-\tau_j)\) of the human term is the share of the location's infectious residents who stay at home; it is close to 1, since \(\tau_j < 10^{-3}\) per day in the default configuration. When \(R_{jt}^{\mathrm{mech,intr}}<1\) local transmission would fade out in the absence of new importations.

---

### Extrinsic mechanistic number \(R_{jt}^{\mathrm{mech,extr}}\)

The **extrinsic** mechanistic number augments the human‐to‐human term with infections sparked by visiting infectious travellers. To avoid a symbol collision with the infection-incidence series \(I^{\ast}_{jt}\) of the Cori section (Eq. \@ref(eq:I-star)), we denote the relative imported prevalence by \(\Phi_{jt}\).

*Relative imported prevalence*
\[
\Phi_{jt}
  = \frac{\sum_{i\neq j}\tau_i\pi_{ij}\bigl(I_{1,it}+I_{2,it}\bigr)}
         {(1-\tau_j)\bigl(I_{1,jt}+I_{2,jt}\bigr)} .
\]

*Analytic expression*
\[
R_{jt}^{\mathrm{mech,extr}}
  = f_{jt}\Bigl[
        \beta_{jt}^{\text{hum}}\,(1-\tau_j)
        \bigl(1+\Phi_{jt}\bigr)
        \Bigl(\frac{\sigma}{\gamma_1}
              +\frac{1-\sigma}{\gamma_2}\Bigr)
      + \frac{\beta_{jt}^{\text{env}}\,(1-\theta_j)^{2}}
             {\kappa\,\delta_{jt}}
        \Bigl(\zeta_1\frac{\sigma}{\gamma_1}
              +\zeta_2\frac{1-\sigma}{\gamma_2}\Bigr)
    \Bigr].
\]

*Key points*

* \(R_{jt}^{\mathrm{mech,extr}} \ge R_{jt}^{\mathrm{mech,intr}}\); equality holds when imported prevalence is negligible \((\Phi_{jt}\approx0)\).
* **The linear \((1+\Phi_{jt})\) add-in is an \(\alpha_1=1\) approximation.** In the human force of infection (Eq. \@ref(eq:foi-human)) the resident and imported infectious pressures are summed *inside* a bracket raised to the exponent \(\alpha_1\), i.e. \([(1-\tau_j)(I_{1,jt}+I_{2,jt}) + \sum_{i\neq j}\pi_{ij}\tau_i(I_{1,it}+I_{2,it})]^{\alpha_1}\). Factoring out the resident term gives a multiplier of \((1+\Phi_{jt})^{\alpha_1}\), not \((1+\Phi_{jt})\). With \(\alpha_1\) fixed at \(0.27\) in the default calibration the concave exponent substantially damps the import contribution, so the linear form here **overstates** it. The exact mechanistic multiplier is \((1+\Phi_{jt})^{\alpha_1}\); the linear expression above is retained only as the \(\alpha_1=1\) limiting case. For spatial settings where importation matters, note that the Cori estimator \(R_{jt}^{\mathrm{cori}}\) (next section) does not resolve this either: it reads transmission from local incidence, so imported infectiousness is not in its denominator and infections caused by visitors are credited to local infectiousness, and the \(\alpha_1\) exponent makes its human-route value depend on prevalence (see the caveats there).
* When \(f_{jt}\le 1\) **and** \(\beta_{jt}^{\text{hum}}\le\beta_{j0}^{\text{hum}}\), \(\beta_{jt}^{\text{env}}\le\beta_{j0}^{\text{env}}\), the intrinsic number is bounded above by the local basic value \(R_{0,j}\) (the decay always satisfies \(\delta_{jt}\ge\widehat{\delta}_j\)). This bound is **conditional**: seasonal and suitability forcing can drive \(\beta_{jt}>\beta_{j0}\) at peak season, and importation adds the factor \(1+\Phi_{jt}\) to the extrinsic number, so \(R_{jt}^{\mathrm{mech}}\) can *exceed* \(R_{0,j}\). There is no unconditional ceiling at \(R_{0,j}\).








## The Cori effective reproductive number \(R_{jt}^{\mathrm{cori}}\)

The **Cori** instantaneous effective reproductive number \(R_{jt}^{\mathrm{cori}}\) is the second of MOSAIC's two reproductive-number estimands (contrast the mechanistic \(R_{jt}^{\mathrm{mech}}\) above). It is computed from the realised incidence time series rather than from the model parameters, and will **not** in general equal \(R_{jt}^{\mathrm{mech}}\). It quantifies epidemic growth as the average number of secondary infections generated by one infection at time $t$. Because MOSAIC has two transmission routes with very different timing, it is computed **per route** and summed.

The input is the **infection incidence**: the number of *new* infections per timestep at location $j$, i.e. the realised $S\!\to\!E$ flow, recorded separately for each route (the engine channels `incidence_human` and `incidence_env`):
\begin{equation}
I_{jt}^{\ast} \;=\; I_{jt}^{\ast,\mathrm{hum}} + I_{jt}^{\ast,\mathrm{env}}
\;=\; \texttt{incidence\_human}_{jt} + \texttt{incidence\_env}_{jt}.
(\#eq:I-star)
\end{equation}
Critically, $I_{jt}^{\ast}$ is a **flow** (new infections), not a compartment **stock** ($I_1,I_2$ occupancy). A stock is already a $\gamma$-convolution of past incidence, so feeding occupancy into the renewal equation would double-apply the infectious-period structure and bias $R_{jt}^{\mathrm{cori}}$ toward $1$.

### Route decomposition

Every infection, whichever route produced it, becomes infectious through **both** routes (there is a single $E$ compartment), so both route denominators are driven by the total incidence $I_{j}^{\ast}$, while each numerator is that route's own incidence. Following [Cori et al. 2013](https://academic.oup.com/aje/article/178/9/1505/89262),
\begin{equation}
R_{jt}^{\mathrm{hum}} = \frac{I_{jt}^{\ast,\mathrm{hum}}}{\Lambda_{jt}^{\mathrm{hum}}},\qquad
R_{jt}^{\mathrm{env}} = \frac{I_{jt}^{\ast,\mathrm{env}}}{\Lambda_{jt}^{\mathrm{env}}},\qquad
R_{jt}^{\mathrm{cori}} = R_{jt}^{\mathrm{hum}} + R_{jt}^{\mathrm{env}},
(\#eq:R)
\end{equation}
where the route **infectiousness** is the generation-weighted past incidence
\begin{equation}
\Lambda_{jt}^{\mathrm{hum}} = \sum_{u<t} I_{ju}^{\ast}\, g^{\mathrm{hum}}(t-u),
\qquad
\Lambda_{jt}^{\mathrm{env}} = \sum_{u<t} I_{ju}^{\ast}\, g^{\mathrm{env}}_{ju}(t-u),
(\#eq:route-infectiousness)
\end{equation}
and each generation-interval profile sums to one over a cohort's lifetime, so each $R$ is secondary infections per infection **if conditions stayed as they are at $t$** (Cori's instantaneous reproduction number). The sum is exact: it equals the Cori estimate under a mixture kernel whose route weights are $R^{\mathrm{hum}}_{jt}/R^{\mathrm{cori}}_{jt}$ and $R^{\mathrm{env}}_{jt}/R^{\mathrm{cori}}_{jt}$, so the route shares may change over time (they move with $\psi_{jt}$ and season), which a single mixed kernel with fixed weights cannot represent.

### Route generation-interval kernels

Both kernels are **derived from the engine's own daily transitions**, not approximated by moment matching. A cohort infected on day $u$ progresses from $E$ with daily probability $p_\iota = 1-e^{-\iota}$, becomes symptomatic with probability $\sigma$, and leaves $I_1$ ($I_2$) with daily probability $p_1 = 1-e^{-\gamma_1}$ ($p_2 = 1-e^{-\gamma_2}$). Write $P^{s}_k$, $P^{a}_k$ for the probability of being in $I_1$, $I_2$ on day $u+k$.

**Human route.** Symptomatic and asymptomatic people enter the human force of infection (Eq. \@ref(eq:foi-human)) with equal weight, and people infectious on day $m$ drive infections recorded on day $m+1$, so
\begin{equation}
g^{\mathrm{hum}}(k+1) = \frac{P^{s}_k + P^{a}_k}{D_{\mathrm{hum}}},
\qquad D_{\mathrm{hum}} = \sum_k \bigl(P^{s}_k + P^{a}_k\bigr) = \frac{\sigma}{p_1} + \frac{1-\sigma}{p_2}.
(\#eq:gen-time-human)
\end{equation}
Its mean is the latent period plus the **transmission-weighted** mean infectious age,
\begin{equation}
\mathbb{E}[g^{\mathrm{hum}}] \approx \frac{1}{\iota} + \frac{\sigma/\gamma_1^{2} + (1-\sigma)/\gamma_2^{2}}{\sigma/\gamma_1 + (1-\sigma)/\gamma_2}
\quad(\text{continuous-time limit}),
(\#eq:generation-time-moments)
\end{equation}
which is longer than the latent period plus the mean infectious *duration* $1/\gamma_{\mathrm{eff}}$ (Eq. \@ref(eq:gamma-eff)): an infectious class contributes transmission in proportion to its duration, so long infections carry more of it. The mean duration is the right quantity for total infectious person-time (as in \(R_{0,j}\)) but **not** for the timing of transmission.

**Environmental route.** Infectious people shed into the reservoir in proportion to $\zeta_1 P^{s}_k + \zeta_2 P^{a}_k$ (the WASH factor $1-\theta_j$ and the absolute shedding scale cancel on normalisation), cells survive with the $\psi$-dependent daily decay $\delta_{jt}$ (Eq. \@ref(eq:delta)), and the reservoir on day $n$ drives infections recorded on day $n+1$. Because $\delta_{jt}$ varies in time, the instantaneous estimate needs care: the reservoir present at $t-1$ is built from the **actual past** decay path, while one infection's lifetime reservoir contribution is valued at **today's** decay rate, as Cori's "if conditions stayed as they are at $t$" requires:
\begin{equation}
\Lambda_{jt}^{\mathrm{env}} = \widehat{W}_{j,t-1}\,\frac{\delta_{jt}}{S_w},
\qquad
\widehat{W}_{j,t} = \widehat{W}_{j,t-1}\,(1-\delta_{jt}) + \sum_{u<t} I^{\ast}_{ju}\bigl(w_1 P^{s}_{t-1-u} + w_2 P^{a}_{t-1-u}\bigr),
\qquad
S_w = \sum_{k\ge1}\bigl(w_1 P^{s}_k + w_2 P^{a}_k\bigr),
\qquad w_i = \frac{\zeta_i}{\zeta_1+\zeta_2},
(\#eq:gen-time-env)
\end{equation}
where $\widehat{W}$ is the reservoir (in normalised shedding units) implied by past incidence, $S_w$ one infection's expected total shedding, and $S_w/\delta_{jt}$ its lifetime cell-days at today's decay. Nothing after $t$ enters, so truncating the series (e.g. at a forecast cut-off) does not change earlier values; at constant $\delta$ Eq. \@ref(eq:gen-time-env) reduces to the convolution in Eq. \@ref(eq:route-infectiousness). Decay rates above one (possible when `decay_days_short` $<1$ day) are capped at one, as the engine clamps decay to the reservoir. Because the lifetime is valued at today's decay, $R^{\mathrm{env}}_{jt}$ moves with the day's $\delta_{jt}$: when suitability jumps and survival lengthens sharply, $R^{\mathrm{env}}_{jt}$ jumps with it (it answers what one infection would cause if the new conditions held), and per-member peak statistics pick up these switches. At constant decay $\delta$ the mean environmental interval is approximately
\[
\mathbb{E}[g^{\mathrm{env}}] \approx \frac{1}{\iota} + \frac{w_1\sigma/\gamma_1^{2} + w_2(1-\sigma)/\gamma_2^{2}}{w_1\sigma/\gamma_1 + w_2(1-\sigma)/\gamma_2} + \frac{1}{\delta},
\]
so the survival term $1/\delta_{jt}$ (from `decay_days_short` $\approx 16$ d at low suitability to `decay_days_long` $\approx 200$ d at high suitability) dominates: environmental generation intervals are tens to hundreds of days, against about ten days for the human route (Figure \@ref(fig:generation-time)). A single human-timed kernel applied to waterborne transmission therefore compresses $R$ strongly toward 1: the same growth rate implies a much larger $R$ under a long generation interval. (`decay_days_long` is 200 days in the default configuration, the survival behind the $R_{0,j}$ section's \(\widehat{\delta}_j\); its prior median is about 197 days.)

\begin{figure}

{\centering \includegraphics[width=0.95\linewidth]{figures/generation_time_routes} 

}

\caption{Route generation-interval kernels at the default timing parameters. Orange: human-to-human route. Teal and blue: environmental route at fast decay (low suitability, 1/decay\_days\_short) and slow decay (high suitability, 1/decay\_days\_long). Vertical lines mark each kernel mean. The square-root probability axis keeps the long environmental tail visible.}(\#fig:generation-time)
\end{figure}

### Initial conditions and interpretation

People already latent or infectious when the simulation starts cause infections that no recorded incidence explains. They are real sources of transmission, so their stocks ($E$, $I_1$, $I_2$ on the first day) are propagated through the same kernels and included in $\Lambda^{\mathrm{hum}}_{jt}$ and $\Lambda^{\mathrm{env}}_{jt}$; the engine starts with an empty reservoir, so they reach it only by shedding (the reservoir on the first recorded day already holds one day of it), and the recursion in Eq. \@ref(eq:gen-time-env) carries these initial terms alongside the incidence terms. Values in roughly the first $1/\delta$ days nevertheless describe a start from no history: the reservoir fills from empty while the dose-response is still near-linear, so $R^{\mathrm{env}}_{jt}$ is high at first and falls as the reservoir builds up. They should be read after a burn-in (`add_reproductive_numbers()` masks one, by default the calibration's `burn_in_days` or 30 days).

Three caveats apply to the reported values:

* $R_{jt}^{\mathrm{cori}}$ is computed on **simulated** incidence, so it describes the model trajectory (and is comparable to a surveillance-derived Cori estimate computed the same way). It is not a first-principles invasion threshold.
* The renewal equation assumes transmission is linear in infectiousness. The human force of infection uses $I^{\alpha_1}$ with $\alpha_1\approx0.27$, so $R^{\mathrm{hum}}_{jt} \propto S_{jt}\,I_{jt}^{\alpha_1-1}/N_{jt}^{\alpha_2}$: it *rises* as prevalence falls (about fivefold for a tenfold drop in prevalence at $\alpha_1 = 0.27$, since $10^{0.73} \approx 5.4$) and peaks in inter-epidemic troughs, so it must not be compared across prevalence levels. The environmental dose saturates when $W/N$ approaches $\kappa$, which genuinely lowers $R^{\mathrm{env}}_{jt}$ during large outbreaks. Both route values are therefore trajectory descriptors, not per-contact constants.
* Infectiousness imported through mobility ($\tau_i\pi_{ij}$) is not in $\Lambda_{jt}$ (and residents' travel away is not removed from it); the estimate uses local incidence only, so in importation-driven patches $R^{\mathrm{hum}}_{jt}$ credits visitors' transmission to local infectiousness.

MOSAIC computes $R^{\mathrm{hum}}_{jt}$, $R^{\mathrm{env}}_{jt}$ and their sum post hoc: `add_reproductive_numbers()` applies `calc_Reff()` to the output directory of a finished calibration (`run_MOSAIC()` does not call it). It writes the values by location, day and estimand to `3_results/posterior/reproductive_numbers.csv` (and `.rds`), with figures in `3_results/figures/reproductive_number/`. By default it evaluates the renewal equations on the weighted-median route incidence of the posterior ensemble, which gives a central line; its credible-interval columns stay empty for the strided trajectories that a calibration saves by default. With `recompute_ci = TRUE` it computes $R$ for every posterior member and reports the medoid member's values with per-day weighted quantiles across members, and the distribution of each member's peak 7-day $R$. This needs a calibration run with `control$io$persist_ensemble_arrays = TRUE`, for which `run_MOSAIC()` captures each member's route incidence, decay rates and initial stocks; they are checked against the member's saved cases and used directly, and an ensemble saved without them is re-simulated from its members' seeds, with a check that the re-simulation reproduces the saved cases. Each route's value is reported only on days whose infectiousness ($\Lambda^{\mathrm{hum}}_{jt}$ or $\Lambda^{\mathrm{env}}_{jt}$) reaches `infectiousness_floor`, by default one effective past infection, which suppresses the spike of the first days and the ratios of near-empty troughs (a floor of 0 gives the unguarded estimator). A route below the floor contributes zero to $R^{\mathrm{cori}}_{jt}$ on a day without infections of its own, and leaves it unreported on a day with some.

The fixed $\mathrm{Gamma}(\text{shape}=0.5,\ \text{rate}=0.1)$ generation-time table (mean 5 days) that `get_generation_time_distribution()` writes for the model inputs is not derived from the model's parameters, and no reproductive-number calculation uses it.



## Initial conditions {#initial-conditions}

The default MOSAIC configuration (`config_default` v8.0, with the priors `priors_default` v19.0) runs from 1 January 2018 to 1 July 2027, with surveillance data up to 22 November 2026, so each compartment must be initialised at $t = 0$, on 1 January 2018. The start is the earliest date of the production environmental suitability series $\psi_{jt}$, and it adds five years before the WHO dashboard's weekly series, which is uniformly available across the AFRO region only from January 2023. Those five years come from the other sources of the [surveillance reconciliation](#surveillance-reconciliation): of the 2018--2022 country-weeks that carry a case count, 35% are weekly counts of the Johns Hopkins back-history, 34% AI-extracted weekly counts or documented zeros, 1% supplementary line lists and 30% imputed weeks of the AI pipeline, which either infer a zero (18%) or spread an annual or multi-week total over weeks along a seasonal template (13%). The likelihood scores each day at its confidence weight, which averages 0.82 over the 2018--2022 case cells (0.58 over the imputed ones) and 0.87 from 2023 onward. Two caveats apply to this part of the window. First, 30% of its case cells are imputed, against 17% from 2023 onward; seasonal-template reconstructions make up 13% of the earlier cells and 2% of the later ones, where most imputed cells are inferred zeros. Second, its deaths are under-captured: the surveillance deaths of 2018--2022 are 0.74 of the WHO annual totals (Cameroon 0.29, Kenya 0.16, Zimbabwe 0.49), against 1.0 over 2023--2025. A calibration scores deaths over the whole scored window unless `control$likelihood$deaths_score_start` sets a later start.

The initial-condition priors are estimated at the simulation start, so the seeding epoch $t_0$ is the start date itself (1 January 2018 for the default configuration). Rather than treating the initial counts as free fit parameters, we derive informative per-country priors on the *proportions* of the population in each compartment from independent data sources. Calibration samples $V_1$, $V_2$, $E$, $I$ and $R$ from these priors, takes $S$ as the residual and converts the proportions to counts (see the end of this section). The Monte Carlo draws behind the $E$, $I$, $R$ and $S$ priors use a seed derived from each country's code, so rebuilding the priors from the same inputs reproduces them exactly.

### Vaccinated initial conditions ($V_1, V_2$)

The proportions in $V_1$ and $V_2$ at $t = 0$ are derived from each country's OCV campaign history before $t_0$ as recorded in the campaign log of the [GTFCC OCV Dashboard](https://apps.epicentre-msf.org/public/app/gtfcc): the doses of each campaign round administered before $t_0$, while a request none of whose rounds reports its doses enters through its deliveries before $t_0$, counted as first-round doses. Campaigns are classified by vaccine product: single-dose Euvichol-S campaigns contribute only to $V_1$, while for all other products (and campaigns with no recorded product) the first and second rounds of each campaign are paired within the request that records them. As in the engine (Equation \@ref(eq:system)), only effective doses enter a vaccinated compartment: the fraction $\phi_1$ of first-round doses enters $V_1$. Second-round doses are capped at the number of effective first-dose recipients, $\phi_1$ times the first-round doses, and move the fraction $\phi_2$ of their recipients from $V_1$ to $V_2$, with $\phi_1$ and $\phi_2$ at their prior means. Each round then contributes a residual immune fraction at $t = 0$, its effective coverage multiplied by an exponential waning factor $e^{-\omega_k \Delta t}$ where $\omega_k$ is the per-dose waning rate (Equation \@ref(eq:effectiveness)) and $\Delta t$ is the time from the onset of protection, 14 days after the round, to $t_0$. The number of dose recipients is capped at 70% of the population, consistent with the highest coverage reported for mass campaigns (for example, 82% of the target population with at least one dose and 67% with two in Kalemie, Democratic Republic of the Congo; [Massing et al. 2018](https://doi.org/10.1371/journal.pntd.0006369)). The resulting means are then moment-matched to Beta priors with coefficient of variation 0.40 to honestly reflect campaign-record uncertainty:

$$
\text{prop}V_{1,j} \sim \text{Beta}(s_{1,j}^{V_1},\ s_{2,j}^{V_1}), \quad \text{prop}V_{2,j} \sim \text{Beta}(s_{1,j}^{V_2},\ s_{2,j}^{V_2}),
$$

with shape parameters $(s_1, s_2)$ derived per country (e.g. for Zambia the prior means are approximately 0.016 for $V_1$ and 0.015 for $V_2$). At the 2018 start, 13 countries have doses before $t_0$, and the prior mean of $\text{prop}V_{1,j}$ ranges from about 0.1% (Ethiopia) to 19% of the population (South Sudan); only Nigeria (0.3%) and Zambia (1.5%) have second-round doses before $t_0$, and so a data-based $\text{prop}V_{2,j}$. A country with no doses before $t_0$ keeps the weakly informative template priors $\text{Beta}(0.5, 49.5)$ for $\text{prop}V_{1,j}$ and $\text{Beta}(0.5, 99.5)$ for $\text{prop}V_{2,j}$ (means 1% and 0.5%, modes at zero), as does either compartment that receives no effective doses (e.g. $V_2$ in a country whose campaigns were all single-dose or report no second-round doses). At the 2018 start 27 countries carry the template for $V_1$ and 38 for $V_2$, which places about 8 million people in $V_1$ and $V_2$ where the campaign log has no doses for them: 4.1 million in $V_1$, in the countries without doses before $t_0$, and 4.05 million in $V_2$, in the countries without second-round doses before $t_0$.

The vaccinated initial conditions carry three further approximations. Each would disappear if $V_1$ and $V_2$ were derived from the same delivery-dated dose series as $\nu_{1,jt}$ and $\nu_{2,jt}$ (an expected-value replay of the engine's vaccination step):

- *Second-round effectiveness.* Capping second-round doses at the effective first-dose recipients applies vaccine effectiveness twice, whereas the engine moves about $\phi_2$ times the second doses from $V_1$ to $V_2$, up to the $V_1$ stock (see [Estimating vaccination rates](#estimating-vaccination-rates)). For campaigns whose second round reached 90--100% of the first, the initial $V_2$ is therefore about 12--21% below what the engine produces from the same doses; $V_1 + V_2$ is unchanged.
- *Rounds filed under different requests.* Rounds are paired only within one request, so a second round filed under a request of its own enters $V_2$ without leaving $V_1$. Relative to pairing them, this adds about 0.66 million people at the 2018 start for Nigeria's requests 2017-I11 and 2017-I14, and about 0.22 million for Zambia's 2016-I04 and 2016-I08.
- *Doses counted twice at $t_0$.* The initial conditions count every round administered before $t_0$ in full, while $\nu_{jt}$ releases each request's shipped doses from their delivery dates at 20,000 a day, so doses released after $t_0$ from deliveries made before it are counted in both. At the 2018 start this concerns Nigeria's request 2017-I14 (256,900 doses after $t_0$, all second doses, which move people from $V_1$ to $V_2$ but add no protected people) and South Sudan's 2017-G04 (37,800 doses, about 30,000 people, 0.3% of the population). The overlap depends on the start date and is larger for a start that follows a large campaign closely.

### Susceptible and recovered initial conditions ($S, R$)

The proportion in $R$ at $t = 0$ is derived from the cumulative reported cholera incidence in the WHO annual record over the years preceding $t_0$ (spread over each year with the location's seasonal pattern), converted to true infections through the same observation process the engine uses (Equation \@ref(eq:reported-cases)),

$$
\text{infections} \;=\; \text{reported cases} \times \frac{\chi^{\text{end}}}{\rho\,\sigma},
$$

then adjusted by the natural-immunity waning rate $\varepsilon$ (applied from the end of each infection) to give the surviving immune fraction at $t = 0$. Each Monte Carlo draw samples $\rho$, $\chi^{\text{end}}$, $\sigma$, $\varepsilon$, the recovery and incubation rates and the seasonal coefficients from their priors; the endemic PPV is used because annual totals are dominated by endemic-regime reporting. The Beta prior for each country keeps the Monte Carlo mean (a method-of-moments fit, with the first shape parameter floored at 1 so the density does not diverge at zero). Countries with extensive past outbreaks relative to their population (e.g. Somalia and Guinea-Bissau) carry a substantially larger $R$ at $t = 0$ than countries with sparse historical incidence: across the 40 countries the prior mean of $\text{prop}R_{,j}$ ranges from about $2 \times 10^{-5}$ (Botswana) to 0.057 (Somalia), with a median of about 0.003.

The proportion in $S$ is then derived as the residual once the other five proportions have been placed:

$$
\text{prop}S_{,j} = 1 - \text{prop}V_{1,j} - \text{prop}V_{2,j} - \text{prop}R_{,j} - \text{prop}E_{,j} - \text{prop}I_{,j},
$$

and the resulting per-country values are fit to a Beta prior. Across the 40 MOSAIC countries the prior mean for $\text{prop}S$ ranges from approximately 0.80 (South Sudan) to 0.99 with a standard deviation of 0.04, with the lowest values in countries with the highest combined vaccine-derived and natural immunity. This Beta prior summarises the residual and is not itself sampled: in calibration $\text{prop}S_{,j}$ is the residual of each draw (see below).

### Exposed and infected initial conditions ($E, I_1, I_2$)

The proportions in $E$ and the combined infectious pool $I = I_1 + I_2$ at $t = 0$ are derived from the reported cases in a 28-day window straddling $t_0$ (the 14 days before it and the 14 days from it onward) by inverting the observation pipeline (Equation \@ref(eq:reported-cases)): a case reported on day $d$ is a symptomatic onset on day $d - l_{\text{cases}}$, and all onsets, symptomatic and asymptomatic, number $\text{reported cases} \times \chi^{\text{end}} / (\rho\,\sigma)$. The window straddles $t_0$ because surveillance is reported weekly, so a country whose outbreak is under way at $t_0$ can report no cases in the days just before it. Only dated reports enter the window. Where the window holds any observed or reconstructed count, an observed zero included, its imputed rows are set aside: an imputed row either infers a zero or spreads an annual or multi-week total along a seasonal template, so its date is not a report date and its level is a modelled value rather than a count. A window without such a count is read from its imputed rows if they follow the country's own seasonal template; such countries are listed in `priors_default$metadata$imputed_window_fallback` (Ethiopia at the 2018 start), and imputed rows that borrow a regional seasonal shape never count. With $\lambda_j$ the resulting mean daily onset rate over the window days that carry a count (a day without one is unobserved, not a zero),

$$
E_{j} \;=\; \frac{\lambda_j}{1 - e^{-\iota}},
$$

the exposed stock in balance with that onset rate under the engine's daily progression probability $1 - e^{-\iota}$ (a reported case has already left $E$, so $E$ is not built from the reports themselves). $I_j$ is the sum of the onsets reported before $t_0$ that have not yet recovered by $t_0$, each surviving with daily probability $e^{-\gamma_1}$ for the symptomatic share $\sigma$ and $e^{-\gamma_2}$ for the rest. The onsets that the reports before $t_0$ cannot place are filled in at the same rate $\lambda_j$: those that join $I$ from $l_{\text{cases}}$ days before $t_0$ up to $t_0$ itself, which are reported on or after $t_0$ (the engine draws a day's recoveries before that day's onsets join $I$, so the onsets that join $I$ at $t_0$ are all still in it), those on window days before $t_0$ without a count, and those older than the window. Reports from $t_0$ onward therefore enter only through $\lambda_j$, and under constant incidence $I_j$ is the infectious stock that the engine holds in balance with the onsets,
$$
I_j \;=\; \lambda_j\left[\frac{\sigma}{1-e^{-\gamma_1}} + \frac{1-\sigma}{1-e^{-\gamma_2}}\right].
$$
Each of 1000 Monte Carlo draws samples $\sigma$, $\iota$, $\gamma_1$, $\gamma_2$, $\rho$, $\chi^{\text{end}}$ and $l_{\text{cases}}$ from their priors. The Beta prior for each country keeps the Monte Carlo mean $m$ and is given a 95% interval of approximately $[m/10,\ 10m]$ on the logit scale, reflecting the combined uncertainty of the reporting chain and the dwell times. Per-country prior medians vary by orders of magnitude across the AFRO region, in line with the surveillance signal. The combined $I$ is split into $I_1$ and $I_2$ at $t = 0$ by a binomial draw with the symptomatic proportion $\sigma$ as the probability (its mean in the engine's `expected` mode). The shipped priors (`priors_default` v19.0) were built before the onsets that join $I$ on the start date were counted, so their $I$ is about 1.23 times smaller at the prior centres than the estimator described here gives (about 0.81 of the balanced stock); their $E$ is unaffected.

A country whose window reports no cases, and which reports no observed or reconstructed cases later in the simulation window either, receives the near-zero template prior $\text{Beta}(0.01, 99999.99)$ for both $\text{prop}E_{,j}$ and $\text{prop}I_{,j}$. A *quiet-start* country is one that reports observed or reconstructed cases later in the simulation window (after the initial-condition window and up to the end date, however late; imputed rows do not count) but either reports none in the window or so few that its window-based priors imply fewer than one expected initial infection, $N_j\,(\mathbb{E}[\text{prop}E_{,j}] + \mathbb{E}[\text{prop}I_{,j}]) < 1$, with $N_j$ the population at $t_0$. A quiet-start country instead receives the weak seeding prior $\text{Beta}(1, 10^5)$ for both $\text{prop}E_{,j}$ and $\text{prop}I_{,j}$ (mean $10^{-5}$ of the population in each compartment, mode at zero). The seed stands in for undetected circulation or importation: a single-location fit has no importation mechanism, so without it a country that starts with no infections cannot reproduce its later outbreak. In the default configuration the 18 quiet-start countries are Benin, Burkina Faso, Burundi, Cameroon, the Central African Republic, Chad, Côte d'Ivoire, Eswatini, Ghana, Guinea, Mali, Namibia, Niger, South Africa, South Sudan, Togo, Uganda and Zimbabwe, listed in `priors_default$metadata$quiet_start_seeded`; all 18 qualify by the first criterion, Burundi because its window holds only imputed rows beside observed zeros. Eight countries keep the template, those that report no observed or reconstructed case in the window or later: Botswana, Equatorial Guinea, Eritrea, Gabon, the Gambia, Guinea-Bissau, Mauritania and Senegal (the positive weeks of Eritrea and the Gambia are all imputed). The seed must carry a quiet-start country to an outbreak that may come years after $t_0$ (Namibia's first reported cases come in the week of 24 February 2025, more than seven years after $t_0$). More generally, because a country fitted on its own receives no importations, it must bridge every silent stretch by transmission below detection: up to the end of the surveillance, 23 of the 40 countries go a year or more without a week of five or more observed or reconstructed cases before reporting such a week again, after gaps of up to 435 weeks (the Central African Republic, from $t_0$ to May 2026). In the engine's stochastic `rng` mode a small seed can die out before the outbreak it must carry, whereas the mean-field `expected` mode cannot go extinct (see [Engine modes](#engine-modes)).

As an alternative to the $E$ and $I$ priors, `sample_parameters(ic_moment_match = TRUE)` derives $E$ and $I$ in each draw from the location's first week of reported cases that starts within the first 28 days of the simulation, through that draw's own $\sigma$, $\rho$, $\chi^{\text{end}}$, $\iota$, $\gamma_1$ and $\gamma_2$. With $\lambda_j$ now the daily onsets implied by that week's mean daily reported count, $E_j = \lambda_j/(1-e^{-\iota})$ and $I_j$ is the balanced stock of the equation above, the stocks the engine holds in balance with that incidence; $E + I$ is capped at 10% of the population, and each is at least one person. A location with no reported case in its first 28 days keeps the $E$ and $I$ drawn from its priors. The option is off by default (`control$sampling$ic_moment_match = FALSE`).

After sampling, $\text{prop}S_{,j}$ is set to one minus the sum of the other five proportions (if they sum to one or more, it is set to zero and they are rescaled to sum to unity), and the six proportions are converted to integer compartment counts that sum exactly to the country's $t = 0$ population (largest-remainder rounding). The calibration itself is described on the [Model calibration](#model-calibration-1) page.

---


<div id="mosaic-table"></div>
## Table of MOSAIC framework countries


Table: (\#tab:mosaic-table)The 40 countries of the default MOSAIC configuration, by United Nations geographic region.

|ISO |Country                      |Region          |
|:---|:----------------------------|:---------------|
|BDI |Burundi                      |Eastern Africa  |
|ERI |Eritrea                      |Eastern Africa  |
|ETH |Ethiopia                     |Eastern Africa  |
|KEN |Kenya                        |Eastern Africa  |
|MWI |Malawi                       |Eastern Africa  |
|MOZ |Mozambique                   |Eastern Africa  |
|RWA |Rwanda                       |Eastern Africa  |
|SOM |Somalia                      |Eastern Africa  |
|SSD |South Sudan                  |Eastern Africa  |
|TZA |Tanzania                     |Eastern Africa  |
|UGA |Uganda                       |Eastern Africa  |
|ZMB |Zambia                       |Eastern Africa  |
|ZWE |Zimbabwe                     |Eastern Africa  |
|AGO |Angola                       |Middle Africa   |
|CMR |Cameroon                     |Middle Africa   |
|CAF |Central African Republic     |Middle Africa   |
|TCD |Chad                         |Middle Africa   |
|COG |Congo                        |Middle Africa   |
|COD |Democratic Republic of Congo |Middle Africa   |
|GNQ |Equatorial Guinea            |Middle Africa   |
|GAB |Gabon                        |Middle Africa   |
|BWA |Botswana                     |Southern Africa |
|SWZ |Eswatini                     |Southern Africa |
|NAM |Namibia                      |Southern Africa |
|ZAF |South Africa                 |Southern Africa |
|BEN |Benin                        |Western Africa  |
|BFA |Burkina Faso                 |Western Africa  |
|CIV |Côte d’Ivoire                |Western Africa  |
|GMB |Gambia                       |Western Africa  |
|GHA |Ghana                        |Western Africa  |
|GIN |Guinea                       |Western Africa  |
|GNB |Guinea-Bissau                |Western Africa  |
|LBR |Liberia                      |Western Africa  |
|MLI |Mali                         |Western Africa  |
|MRT |Mauritania                   |Western Africa  |
|NER |Niger                        |Western Africa  |
|NGA |Nigeria                      |Western Africa  |
|SEN |Senegal                      |Western Africa  |
|SLE |Sierra Leone                 |Western Africa  |
|TGO |Togo                         |Western Africa  |



<div id="parameters-table"></div>
## Table of model parameters {#table-of-model-parameters}

Table \@ref(tab:params) lists the state variables, parameters and data inputs of the model, grouped by model component. The *Status* column gives the role of each in calibration. *Sampled* quantities are drawn from their priors (`priors_default`) for every parameter set by `sample_parameters()`, and the value given as their default is the one used when the default configuration (`config_default`) is simulated directly. *Pinned* ones are fixed at their value in the default configuration; some of them carry a prior for sensitivity runs, which is used only when their sampling flag is turned on. *Derived* quantities are computed from others, and *Data* are inputs estimated from data before calibration and held fixed during it.

```{=latex}
\begingroup\footnotesize\renewcommand{\_}{\textunderscore\allowbreak}
```



Table: (\#tab:params)Parameters of the MOSAIC model by model component, with their status in calibration and their priors or values in the default configuration.

|Parameter                           |Description                                                                                                                                                                                                                                                                                                   |Status  |Prior or value                                                                                                                                                                                                                                                                                                                                                            |Source                                                                                                                                                                                                                                                                               |
|:---------------|:-----------------------|:----------|:--------------------------------|:--------------------|
|**Indices and time**                |                                                                                                                                                                                                                                                                                                              |        |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$i$                                 |Origin location.                                                                                                                                                                                                                                                                                              |        |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$j$                                 |Destination location: one of the 40 locations of the default configuration, one per country (Table \@ref(tab:mosaic-table)).                                                                                                                                                                                  |        |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$t$                                 |Time step of one day.                                                                                                                                                                                                                                                                                         |        |Model window of the default configuration: 1 January 2018 to 1 July 2027, 3,469 days (`date_start`, `date_stop`).                                                                                                                                                                                                                                                         |                                                                                                                                                                                                                                                                                     |
|**Compartments and demography**     |                                                                                                                                                                                                                                                                                                              |        |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$N_{jt}$                            |Population of location $j$ on day $t$: the sum of its seven compartments.                                                                                                                                                                                                                                     |Derived |1.03 billion over the 40 locations at $t = 0$.                                                                                                                                                                                                                                                                                                                            |                                                                                                                                                                                                                                                                                     |
|$S_{jt}$                            |Susceptible individuals.                                                                                                                                                                                                                                                                                      |Derived |Simulated (Eq. \@ref(eq:system)) from `S_j_initial`, which calibration sets from the initial-condition priors below.                                                                                                                                                                                                                                                      |                                                                                                                                                                                                                                                                                     |
|$V_{1,jt}$                          |Individuals protected by one OCV dose.                                                                                                                                                                                                                                                                        |Derived |Simulated from `V1_j_initial`.                                                                                                                                                                                                                                                                                                                                            |                                                                                                                                                                                                                                                                                     |
|$V_{2,jt}$                          |Individuals protected by two OCV doses.                                                                                                                                                                                                                                                                       |Derived |Simulated from `V2_j_initial`.                                                                                                                                                                                                                                                                                                                                            |                                                                                                                                                                                                                                                                                     |
|$E_{jt}$                            |Exposed individuals: infected, not yet infectious.                                                                                                                                                                                                                                                            |Derived |Simulated from `E_j_initial`.                                                                                                                                                                                                                                                                                                                                             |                                                                                                                                                                                                                                                                                     |
|$I_{1,jt}$                          |Symptomatic infectious individuals.                                                                                                                                                                                                                                                                           |Derived |Simulated; at $t = 0$, a binomial draw from `I_j_initial` with probability $\sigma$.                                                                                                                                                                                                                                                                                      |                                                                                                                                                                                                                                                                                     |
|$I_{2,jt}$                          |Asymptomatic infectious individuals.                                                                                                                                                                                                                                                                          |Derived |Simulated; at $t = 0$, the rest of `I_j_initial`.                                                                                                                                                                                                                                                                                                                         |                                                                                                                                                                                                                                                                                     |
|$R_{jt}$                            |Recovered (immune) individuals.                                                                                                                                                                                                                                                                               |Derived |Simulated from `R_j_initial`.                                                                                                                                                                                                                                                                                                                                             |                                                                                                                                                                                                                                                                                     |
|$W_{jt}$                            |*V. cholerae* cells in the environmental reservoir of location $j$, a continuous quantity.                                                                                                                                                                                                                    |Derived |Simulated; starts at 0.                                                                                                                                                                                                                                                                                                                                                   |                                                                                                                                                                                                                                                                                     |
|$b_{jt}$                            |Birth rate, per person per day.                                                                                                                                                                                                                                                                               |Data    |Constant within each calendar year; $4.8 \times 10^{-5}$ to $1.27 \times 10^{-4}$ $\text{day}^{-1}$.                                                                                                                                                                                                                                                                      |[UN World Population Prospects](https://population.un.org/wpp/)                                                                                                                                                                                                                      |
|$d_{jt}$                            |Background (non-cholera) death rate, per person per day.                                                                                                                                                                                                                                                      |Data    |Constant within each calendar year; $1.26 \times 10^{-5}$ to $1.51 \times 10^{-4}$ $\text{day}^{-1}$.                                                                                                                                                                                                                                                                     |[UN World Population Prospects](https://population.un.org/wpp/)                                                                                                                                                                                                                      |
|**Initial conditions**              |                                                                                                                                                                                                                                                                                                              |        |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|`prop_V1_initial`                   |Proportion of the population in $V_1$ at $t = 0$.                                                                                                                                                                                                                                                             |Sampled |Beta per location: from the OCV campaigns before the start date in the 13 countries that had them (means from 0.09% in Ethiopia to 18.8% in South Sudan); $\text{Beta}(0.5, 49.5)$, mean 1%, in the other 27.                                                                                                                                                             |GTFCC OCV request log (`est_initial_V1_V2()`; see [Initial conditions](#initial-conditions))                                                                                                                                                                                         |
|`prop_V2_initial`                   |Proportion in $V_2$ at $t = 0$.                                                                                                                                                                                                                                                                               |Sampled |Beta per location: from the second-round doses before the start date in Nigeria (mean 0.34%) and Zambia (1.55%); $\text{Beta}(0.5, 99.5)$, mean 0.5%, in the other 38.                                                                                                                                                                                                    |GTFCC OCV request log (`est_initial_V1_V2()`)                                                                                                                                                                                                                                        |
|`prop_E_initial`                    |Proportion in $E$ at $t = 0$.                                                                                                                                                                                                                                                                                 |Sampled |Beta per location: back-calculated from the cases reported in the 14 days either side of the start date in 14 countries; the seeding prior $\text{Beta}(1, 10^5)$ in the 18 countries with no cases then but cases later (quiet starts); and $\text{Beta}(0.01, 99999.99)$, near zero, in the 8 countries with no observed case in the model window.                      |Reported cases (`est_initial_E_I()`)                                                                                                                                                                                                                                                 |
|`prop_I_initial`                    |Proportion infected, $I_1$ and $I_2$ together, at $t = 0$.                                                                                                                                                                                                                                                    |Sampled |As for `prop_E_initial`.                                                                                                                                                                                                                                                                                                                                                  |Reported cases (`est_initial_E_I()`)                                                                                                                                                                                                                                                 |
|`prop_R_initial`                    |Proportion in $R$ at $t = 0$.                                                                                                                                                                                                                                                                                 |Sampled |Beta per location, with first shape parameter at least 1; means from $1.6 \times 10^{-5}$ (Botswana) to 0.057 (Somalia).                                                                                                                                                                                                                                                  |WHO annual cases before the start date (`est_initial_R()`)                                                                                                                                                                                                                           |
|`prop_S_initial`                    |Proportion in $S$ at $t = 0$.                                                                                                                                                                                                                                                                                 |Derived |One minus the other five; if they reach 1, it is 0 and they are rescaled to sum to 1. Its Beta prior in `priors_default` is not used. The six proportions become whole numbers of people that sum to the population (largest-remainder rounding).                                                                                                                         |`sample_parameters()`                                                                                                                                                                                                                                                                |
|**Human-to-human transmission**     |                                                                                                                                                                                                                                                                                                              |        |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$\Lambda_{j,t+1}$                   |Human-to-human force of infection: the new infections from human contact in location $j$ on day $t+1$ (Eq. \@ref(eq:foi-human)).                                                                                                                                                                              |Derived |A binomial draw (Table \@ref(tab:transitions)).                                                                                                                                                                                                                                                                                                                           |                                                                                                                                                                                                                                                                                     |
|$\beta_{j0}^{\text{tot}}$           |Total baseline transmission rate of location $j$.                                                                                                                                                                                                                                                             |Sampled |Lognormal per location with sdlog 1.17 and median at the default value: $2 \times 10^{-5}$ (97.5% quantile $2 \times 10^{-4}$) in 21 countries, and $1.2 \times 10^{-6}$ to $2.5 \times 10^{-4}$ in the other 19.                                                                                                                                                         |Weakly informative; the 19 recentred medians come from fits to each country's own surveillance record                                                                                                                                                                                |
|$p_\beta$                           |Human-to-human share of $\beta_{j0}^{\text{tot}}$.                                                                                                                                                                                                                                                            |Sampled |$\text{Beta}(5.48, 10.10)$ per location (mode 0.33, 95% interval 0.14--0.60); default 0.33.                                                                                                                                                                                                                                                                               |Weakly informative, with mode one third                                                                                                                                                                                                                                              |
|$\beta_{j0}^{\text{hum}}$           |Baseline human-to-human transmission rate.                                                                                                                                                                                                                                                                    |Derived |$p_\beta\,\beta_{j0}^{\text{tot}}$.                                                                                                                                                                                                                                                                                                                                       |                                                                                                                                                                                                                                                                                     |
|$\beta_{jt}^{\text{hum}}$           |Seasonal human-to-human transmission rate (Eq. \@ref(eq:beta1)), evaluated on the calendar day of the year and multiplied by `beta_jt_multiplier` when the configuration carries one.                                                                                                                         |Derived |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$\max(0,\ \beta_{jt}^{\text{hum}})$ |Human transmission rate in effect. A draw of the seasonal coefficients can take the envelope of Eq. \@ref(eq:beta1) below zero on some days; the engine then floors the human force of infection at zero, so there is no human-to-human transmission on those days.                                           |Derived |The output series `beta_jt_human` and the spatial hazard (Eq. \@ref(eq:spatial-hazard)) carry the floored rate.                                                                                                                                                                                                                                                           |                                                                                                                                                                                                                                                                                     |
|$a_1, b_1, a_2, b_2$                |Fourier coefficients of the seasonal envelope (Eq. \@ref(eq:beta1)): cosine ($a$) and sine ($b$) terms of the annual (1) and semi-annual (2) harmonics, per location.                                                                                                                                         |Sampled |Normal, centred on the fitted coefficient, with standard deviation $\sqrt{2}$ times its standard error; the defaults are the fitted values. Table \@ref(tab:seasonal-table) gives the fits with their 95% confidence intervals ($\pm 1.96$ standard errors), not the priors, for the 31 countries with their own fit; the other 9 take the fit of a neighbouring country. |Fourier fit to weekly reported cases; form after [Altizer et al. 2006](https://doi.org/10.1111/j.1461-0248.2005.00879.x)                                                                                                                                                             |
|$p$                                 |Period of the seasonal cycle, in days.                                                                                                                                                                                                                                                                        |Pinned  |365.                                                                                                                                                                                                                                                                                                                                                                      |                                                                                                                                                                                                                                                                                     |
|$\alpha_1$                          |Exponent on the infectious in the human force of infection (Eq. \@ref(eq:foi-human)); one value for all locations or one per location.                                                                                                                                                                        |Pinned  |0.27 in every location; prior $\text{Beta}(28.4, 71.6)$ per location when sampled.                                                                                                                                                                                                                                                                                        |[Glass et al. 2003](https://doi.org/10.1016/S0022-5193(03)00031-6)                                                                                                                                                                                                                   |
|$\alpha_2$                          |Exponent on population size in the denominator of the human force of infection: 0 gives density and 1 frequency dependence.                                                                                                                                                                                   |Pinned  |0.5; prior $\text{Beta}(6.92, 6.92)$ when sampled.                                                                                                                                                                                                                                                                                                                        |[McCallum et al. 2001](https://doi.org/10.1016/S0169-5347(01)02144-9)                                                                                                                                                                                                                |
|`beta_jt_multiplier`                |Optional location-by-day multiplier, of the same shape as $\psi_{jt}$, applied to both $\beta_{jt}^{\text{hum}}$ and $\beta_{jt}^{\text{env}}$ after they are built, in every engine mode (for example, to impose a spatial risk map on locations that share parameters). It must be finite and non-negative. |Pinned  |Absent in the default configuration, which means no change.                                                                                                                                                                                                                                                                                                               |                                                                                                                                                                                                                                                                                     |
|**Environmental transmission**      |                                                                                                                                                                                                                                                                                                              |        |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$\Psi_{j,t+1}$                      |Environment-to-human force of infection: the new infections from the environment in location $j$ on day $t+1$ (Eq. \@ref(eq:foi-environment)).                                                                                                                                                                |Derived |A binomial draw (Table \@ref(tab:transitions)).                                                                                                                                                                                                                                                                                                                           |                                                                                                                                                                                                                                                                                     |
|$\beta_{j0}^{\text{env}}$           |Baseline environment-to-human transmission rate.                                                                                                                                                                                                                                                              |Derived |$(1-p_\beta)\,\beta_{j0}^{\text{tot}}$.                                                                                                                                                                                                                                                                                                                                   |                                                                                                                                                                                                                                                                                     |
|$\beta_{jt}^{\text{env}}$           |Environment-to-human transmission rate on day $t$ (Eq. \@ref(eq:beta2)), multiplied by `beta_jt_multiplier` when the configuration carries one.                                                                                                                                                               |Derived |$\beta_{j0}^{\text{env}}\,\psi_{jt}/\bar\psi_j$.                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$\psi_{jt}$                         |Environmental suitability for *V. cholerae*, between 0 and 1.                                                                                                                                                                                                                                                 |Data    |Daily series predicted by the suitability model (the `psi_jt` field of a configuration); calibration uses $\psi^{\ast}_{jt}$ in its place.                                                                                                                                                                                                                                |LSTM suitability model (Eq. \@ref(eq:psi); see [Modeling environmental suitability](#modeling-environmental-suitability))                                                                                                                                                            |
|$\bar\psi_j$                        |Mean suitability of location $j$ over the model window, which normalises $\beta_{jt}^{\text{env}}$ (Eq. \@ref(eq:beta2)).                                                                                                                                                                                     |Derived |$\frac{1}{T}\sum_{t=1}^{T}\psi_{jt}$ of the series the engine receives; it must be positive.                                                                                                                                                                                                                                                                              |                                                                                                                                                                                                                                                                                     |
|$\psi^{\ast}_{jt}$                  |Calibrated suitability: the logit-affine, time-shifted and smoothed transform of $\psi_{jt}$ (Eq. \@ref(eq:psi-star)), used in place of $\psi_{jt}$ in Eqs. \@ref(eq:beta2) and \@ref(eq:delta).                                                                                                              |Derived |Applied to every calibration draw by `sample_parameters()`; a configuration passed directly to the engine is run on the series it carries.                                                                                                                                                                                                                                |                                                                                                                                                                                                                                                                                     |
|$a_{\psi^{\ast},j}$                 |Shape (gain) of the logit-affine map.                                                                                                                                                                                                                                                                         |Sampled |$\text{Truncnorm}(1, 1, 0, \infty)$ in every location; default 1.                                                                                                                                                                                                                                                                                                         |Shared prior (Eq. \@ref(eq:psi-star-priors))                                                                                                                                                                                                                                         |
|$b_{\psi^{\ast},j}$                 |Offset of the logit-affine map.                                                                                                                                                                                                                                                                               |Sampled |$\mathcal{N}(1,\ 2.5)$, standard deviation 2.5, in every location; default 1.                                                                                                                                                                                                                                                                                             |Shared prior (Eq. \@ref(eq:psi-star-priors))                                                                                                                                                                                                                                         |
|$z_{\psi^{\ast},j}$                 |Weight of the exponential moving average ($z = 1$: no smoothing).                                                                                                                                                                                                                                             |Sampled |$\text{Beta}(2, 1)$, mode 1, in every location; default 1.                                                                                                                                                                                                                                                                                                                |Shared prior (Eq. \@ref(eq:psi-star-priors))                                                                                                                                                                                                                                         |
|$k_{\psi^{\ast},j}$                 |Time offset of the map, in days.                                                                                                                                                                                                                                                                              |Sampled |$\text{Truncnorm}(0, 25, -90, 90)$; Mozambique $\text{Truncnorm}(-5, 20, -90, 90)$; default 0.                                                                                                                                                                                                                                                                            |Shared prior (Eq. \@ref(eq:psi-star-priors)); Mozambique's carried over from an earlier calibration                                                                                                                                                                                  |
|$\theta_j$                          |Proportion of the population with adequate WASH: it scales both environmental exposure and shedding into $W_{jt}$ by $1-\theta_j$.                                                                                                                                                                            |Sampled |Beta per location, with its mode at the location's WASH index, the default value (0.47 to 0.91), and a 95% interval of about $\pm 0.05$ (Figure \@ref(fig:wash-country)).                                                                                                                                                                                                 |WASH index from [Sikder et al. 2023](https://doi.org/10.1021/acs.est.3c01317)                                                                                                                                                                                                        |
|$\kappa$                            |Half-saturation constant of the environmental dose-response, applied to the per-capita load $W_{jt}/N_{jt}$ (cells per resident).                                                                                                                                                                             |Pinned  |$10^6$; prior $\text{Lognormal}(11.77, 1.82)$, median $1.3 \times 10^5$, for sensitivity runs.                                                                                                                                                                                                                                                                            |Meta-analysis of 13 infectious-dose estimates (see [Infectious dose](#infectious-dose-kappa))                                                                                                                                                                                        |
|$\zeta_1$                           |*V. cholerae* cells shed into the environment per symptomatic person per day.                                                                                                                                                                                                                                 |Sampled |$\text{Lognormal}(25.65, 2.46)$, median $1.4 \times 10^{11}$; default $3.29 \times 10^{8}$.                                                                                                                                                                                                                                                                               |Meta-analysis of stool concentrations from 14 sources, e.g. [Nelson et al. 2009](https://doi.org/10.1038/nrmicro2204) (see [Shedding](#sec:shedding))                                                                                                                                |
|$\zeta_{\text{ratio}}$              |Ratio of symptomatic to asymptomatic shedding, $\zeta_1/\zeta_2$.                                                                                                                                                                                                                                             |Sampled |$\text{Lognormal}(4.31, 4.39)$ truncated to $[1, \infty)$, median about 185; default 184.6.                                                                                                                                                                                                                                                                               |Published ratios: [Smith et al. 2026](https://doi.org/10.64898/2026.01.09.26343785), [Nelson et al. 2009](https://doi.org/10.1038/nrmicro2204), [Chao et al. 2011](https://doi.org/10.1073/pnas.1102149108), [Finger et al. 2018](https://doi.org/10.1371/journal.pmed.1002509) (see [Shedding](#sec:shedding))|
|$\zeta_2$                           |*V. cholerae* cells shed per asymptomatic person per day.                                                                                                                                                                                                                                                     |Derived |$\zeta_1/\zeta_{\text{ratio}}$; default $1.78 \times 10^{6}$.                                                                                                                                                                                                                                                                                                             |                                                                                                                                                                                                                                                                                     |
|$\delta_{jt}$                       |Decay rate of *V. cholerae* in the environment (Eq. \@ref(eq:delta)).                                                                                                                                                                                                                                         |Derived |$1/[\text{days}_{\text{short}} + f(\psi_{jt})(\text{days}_{\text{long}} - \text{days}_{\text{short}})]$, between $\delta_{\text{min}}$ and $\delta_{\text{max}}$.                                                                                                                                                                                                         |                                                                                                                                                                                                                                                                                     |
|$\delta_{\text{min}}$               |Slowest decay (longest survival), reached at $\psi_{jt} = 1$: $1/\text{days}_{\text{long}}$.                                                                                                                                                                                                                  |Derived |$0.005$ $\text{day}^{-1}$ (200 days) in the default configuration.                                                                                                                                                                                                                                                                                                        |                                                                                                                                                                                                                                                                                     |
|$\delta_{\text{max}}$               |Fastest decay (shortest survival), reached at $\psi_{jt} = 0$: $1/\text{days}_{\text{short}}$.                                                                                                                                                                                                                |Derived |$0.0625$ $\text{day}^{-1}$ (16 days) in the default configuration.                                                                                                                                                                                                                                                                                                        |                                                                                                                                                                                                                                                                                     |
|$\text{days}_{\text{short}}$        |Survival time of *V. cholerae* at low suitability ($\psi_{jt} \to 0$), in days.                                                                                                                                                                                                                               |Sampled |$\text{Truncnorm}(16, 7, 0.01, 60)$; default 16.                                                                                                                                                                                                                                                                                                                          |Centred on single-country calibrations for Mozambique (Eq. \@ref(eq:decay-priors))                                                                                                                                                                                                   |
|$\text{days}_{\text{spread}}$       |Long minus short survival time, in days.                                                                                                                                                                                                                                                                      |Sampled |$\text{Truncnorm}(180, 95, 1, 365)$; default 184.                                                                                                                                                                                                                                                                                                                         |Centred on single-country calibrations for Mozambique (Eq. \@ref(eq:decay-priors))                                                                                                                                                                                                   |
|$\text{days}_{\text{long}}$         |Survival time at high suitability ($\psi_{jt} \to 1$), in days.                                                                                                                                                                                                                                               |Derived |$\text{days}_{\text{short}} + \text{days}_{\text{spread}}$; default 200.                                                                                                                                                                                                                                                                                                  |                                                                                                                                                                                                                                                                                     |
|$s_1, s_2$                          |Shape parameters of the Beta CDF $f(\psi_{jt}) = \text{pbeta}(\psi_{jt} \mid s_1, s_2)$ that maps suitability to survival time.                                                                                                                                                                               |Sampled |$\text{Truncnorm}(3, 5, 0.1, 10)$ each; defaults 5 and 2.5.                                                                                                                                                                                                                                                                                                               |Weakly informative, nearly flat on $[0.1, 10]$ (Eq. \@ref(eq:decay-priors))                                                                                                                                                                                                          |
|**Natural history and immunity**    |                                                                                                                                                                                                                                                                                                              |        |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$\iota$                             |Incubation rate, the reciprocal of the mean incubation period: each day an exposed individual becomes infectious with probability $1 - e^{-\iota}$.                                                                                                                                                           |Sampled |$\text{Lognormal}(-0.337, 0.4)$ $\text{day}^{-1}$: median 0.71, an incubation period of 1.4 days (95% interval 0.64--3.1 days); default 0.714.                                                                                                                                                                                                                            |[Azman et al. 2013](https://doi.org/10.1016/j.jinf.2012.11.013)                                                                                                                                                                                                                      |
|$\sigma$                            |Proportion of infections that are symptomatic.                                                                                                                                                                                                                                                                |Sampled |$\text{Beta}(3.75, 7.12)$, mean 0.345; default 0.345.                                                                                                                                                                                                                                                                                                                     |Studies in Table \@ref(tab:symptomatic-table)                                                                                                                                                                                                                                        |
|$\gamma_1$                          |Recovery rate of symptomatic infections, the reciprocal of their shedding duration.                                                                                                                                                                                                                           |Sampled |$\text{Lognormal}(-2.303, 0.5)$ $\text{day}^{-1}$: median duration 10 days (95% interval 3.8--26.6 days); default 0.1.                                                                                                                                                                                                                                                    |[Nelson et al. 2009](https://doi.org/10.1038/nrmicro2204); [Harris et al. 2012](https://doi.org/10.1016/S0140-6736(12)60436-X); [Kaper et al. 1995](https://doi.org/10.1128/cmr.8.1.48)                                                                                              |
|$\gamma_2$                          |Recovery rate of asymptomatic infections.                                                                                                                                                                                                                                                                     |Sampled |$\text{Lognormal}(-0.693, 0.4)$ $\text{day}^{-1}$: median duration 2 days (95% interval 0.9--4.4 days); default 0.5.                                                                                                                                                                                                                                                      |[Nelson et al. 2009](https://doi.org/10.1038/nrmicro2204); [Kaper et al. 1995](https://doi.org/10.1128/cmr.8.1.48)                                                                                                                                                                   |
|$\varepsilon$                       |Waning rate of immunity after natural infection ($R$ to $S$).                                                                                                                                                                                                                                                 |Sampled |$\text{Lognormal}(-7.97, 0.48)$ $\text{day}^{-1}$: mean $3.9 \times 10^{-4}$, sd $2.0 \times 10^{-4}$; default $3 \times 10^{-4}$.                                                                                                                                                                                                                                        |[Ali et al. 2011](https://doi.org/10.1093/infdis/jir416); [Clemens et al. 1991](https://www.sciencedirect.com/science/article/pii/0140673691902076)                                                                                                                                  |
|**Vaccination**                     |                                                                                                                                                                                                                                                                                                              |        |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$\nu_{jt}$                          |OCV doses given per day in location $j$: each request's shipped doses are given from their delivery dates at up to 20,000 a day, and the doses of overlapping requests add up.                                                                                                                                |Data    |$\nu_{1,jt} + \nu_{2,jt}$; 207.00 million doses in the model window, in 20 countries.                                                                                                                                                                                                                                                                                     |[GTFCC OCV Dashboard](https://apps.epicentre-msf.org/public/app/gtfcc) campaign log and [WHO ICG](https://www.who.int/groups/icg) shipments; `est_vaccination_rate()` (see [Estimating vaccination rates](#estimating-vaccination-rates))                                            |
|$\nu_{1,jt}$                        |First doses per day: first-round doses, and doses without round information.                                                                                                                                                                                                                                  |Data    |170.09 million in the model window.                                                                                                                                                                                                                                                                                                                                       |GTFCC campaign rounds and WHO ICG shipments                                                                                                                                                                                                                                          |
|$\nu_{2,jt}$                        |Second doses per day, given only to $V_1$ and capped at the $V_1$ left after the day's deaths and waning (Table \@ref(tab:vaccination-terms)).                                                                                                                                                                |Data    |36.91 million in the model window: 32.08 million in 2018--2022 and 4.83 million later (Zambia 2024; Mozambique and the Democratic Republic of the Congo 2026).                                                                                                                                                                                                            |GTFCC campaign rounds                                                                                                                                                                                                                                                                |
|$\mathcal{V}^{\text{src}}$          |Compartments eligible for first doses (`nu_jt_sources`).                                                                                                                                                                                                                                                      |Pinned  |$\{S, E, I_1, I_2, R\}$.                                                                                                                                                                                                                                                                                                                                                  |                                                                                                                                                                                                                                                                                     |
|$N^{\text{src}}_{jt}$               |Population eligible for first doses, $\sum_{X \in \mathcal{V}^{\text{src}}} X_{jt}$; the engine counts it after the day's births, deaths, waning, recoveries and onsets.                                                                                                                                      |Derived |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$\phi_1$                            |Effectiveness of one dose: the fraction of first doses that moves its recipient to $V_1$.                                                                                                                                                                                                                     |Sampled |$\text{Beta}(84.37, 23.48)$, mode 0.788; default 0.788.                                                                                                                                                                                                                                                                                                                   |Meta-regression of [Xu et al. 2025](https://doi.org/10.1016/S2214-109X(25)00107-X) (Eq. \@ref(eq:effectiveness))                                                                                                                                                                     |
|$\phi_2$                            |Effectiveness of two doses: the fraction of second doses that moves its recipient from $V_1$ to $V_2$.                                                                                                                                                                                                        |Sampled |$\text{Beta}(196.47, 53.70)$, mode 0.788; default 0.788.                                                                                                                                                                                                                                                                                                                  |Meta-regression of [Xu et al. 2025](https://doi.org/10.1016/S2214-109X(25)00107-X)                                                                                                                                                                                                   |
|$\omega_1$                          |Waning rate of one-dose protection ($V_1$ to $S$).                                                                                                                                                                                                                                                            |Sampled |$\text{Gamma}(23.33, 31{,}693.83)$ $\text{day}^{-1}$, mode $7.05 \times 10^{-4}$; default $7.05 \times 10^{-4}$.                                                                                                                                                                                                                                                          |Meta-regression of [Xu et al. 2025](https://doi.org/10.1016/S2214-109X(25)00107-X)                                                                                                                                                                                                   |
|$\omega_2$                          |Waning rate of two-dose protection ($V_2$ to $S$).                                                                                                                                                                                                                                                            |Sampled |$\text{Gamma}(2.69, 4{,}720.84)$ $\text{day}^{-1}$, mode $3.58 \times 10^{-4}$; default $3.58 \times 10^{-4}$.                                                                                                                                                                                                                                                            |Meta-regression of [Xu et al. 2025](https://doi.org/10.1016/S2214-109X(25)00107-X)                                                                                                                                                                                                   |
|**Spatial coupling**                |                                                                                                                                                                                                                                                                                                              |        |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$\tau_i$                            |Daily probability that a resident of $i$ travels outside it.                                                                                                                                                                                                                                                  |Sampled |$\text{Lognormal}(\log \tau^{0}_i,\ \text{sd}_{\tau})$ per location, with median $\tau^{0}_i$, the default value ($5.0 \times 10^{-5}$ to $7.1 \times 10^{-4}$); $\text{sd}_{\tau} = 0.587$ in the 26 countries with direct evidence and 0.868 in the other 14.                                                                                                           |Overland cross-border travel evidence (`est_overland_tau_prior()`)                                                                                                                                                                                                                   |
|$\pi_{ij}$                          |Probability of travelling to $j$ given a departure from $i$; zero for $i = j$, and each row sums to 1.                                                                                                                                                                                                        |Derived |Gravity model of Eq. \@ref(eq:gravity), built from $d_{ij}$ and the populations at $t = 0$.                                                                                                                                                                                                                                                                               |                                                                                                                                                                                                                                                                                     |
|$d_{ij}$                            |Great-circle (haversine) distance between locations $i$ and $j$, in km.                                                                                                                                                                                                                                       |Derived |141 to 6,887 km between the 40 locations.                                                                                                                                                                                                                                                                                                                                 |Location coordinates (`latitude`, `longitude`)                                                                                                                                                                                                                                       |
|$\omega^{\text{mob}}$               |Gravity-model exponent on destination population (Eq. \@ref(eq:gravity)).                                                                                                                                                                                                                                     |Sampled |$\text{Gamma}(2.25, 2)$, mode 0.627; default 0.627.                                                                                                                                                                                                                                                                                                                       |Gravity fit to the fused origin-destination matrix                                                                                                                                                                                                                                   |
|$\gamma^{\text{mob}}$               |Gravity-model distance-decay exponent (Eq. \@ref(eq:gravity)).                                                                                                                                                                                                                                                |Sampled |$\text{Gamma}(4.80, 2)$, mode 1.900; default 1.900.                                                                                                                                                                                                                                                                                                                       |Gravity fit to the fused origin-destination matrix                                                                                                                                                                                                                                   |
|**Observation**                     |                                                                                                                                                                                                                                                                                                              |        |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$\rho$                              |Care-seeking probability: the chance that a symptomatic infection is reported as a suspected case.                                                                                                                                                                                                            |Sampled |$\text{Beta}(5.38, 7.10)$, mean 0.43; default 0.423.                                                                                                                                                                                                                                                                                                                      |[Wiens et al. 2025](https://doi.org/10.1371/journal.pgph.0004483) (Eq. \@ref(eq:rho))                                                                                                                                                                                                |
|$\chi^{\text{end}}$                 |Positive predictive value (PPV) of a suspected case in the endemic regime.                                                                                                                                                                                                                                    |Sampled |$\text{Beta}(5.56, 5.10)$, mean 0.52; default 0.5.                                                                                                                                                                                                                                                                                                                        |[Wiens et al. 2023](https://doi.org/10.1371/journal.pmed.1004286) (Eq. \@ref(eq:chi-priors))                                                                                                                                                                                         |
|$\chi^{\text{epi}}$                 |PPV of a suspected case in the epidemic regime.                                                                                                                                                                                                                                                               |Sampled |$\text{Beta}(4.97, 1.58)$, mean 0.76; default 0.75.                                                                                                                                                                                                                                                                                                                       |[Wiens et al. 2023](https://doi.org/10.1371/journal.pmed.1004286) (Eq. \@ref(eq:chi-priors))                                                                                                                                                                                         |
|$\chi^{\text{eff}}_{jt}$            |PPV in effect: $\chi^{\text{end}}$ while the symptomatic prevalence $I_1/N$ is below $\eta_j$, and $\chi^{\text{epi}}$ otherwise (Eq. \@ref(eq:chi-eff)).                                                                                                                                                     |Derived |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$\eta_j$                            |Symptomatic prevalence $I_1/N$ at which location $j$ switches from the endemic to the epidemic PPV.                                                                                                                                                                                                           |Sampled |$\text{Truncnorm}$ per location, with mean at the default value ($6.7 \times 10^{-8}$ to $3.2 \times 10^{-5}$), standard deviation 0.65 times the mean, lower bound one tenth of the mean and upper bound ten times the mean; the nominal cap of 0.01 is never reached.                                                                                                   |Median weekly reported incidence in each country's weeks with reported cases, converted to symptomatic prevalence through the default $\rho$, $\chi^{\text{end}}$ and $\gamma_1$; 0.7 cases per 100,000 a week ([Zheng et al. 2022](https://doi.org/10.1016/j.ijid.2022.05.039)) in the 11 countries with fewer than 10 such weeks|
|$l_{\text{cases}}$                  |Delay from symptom onset to report, in days; deaths are reported on the same delay.                                                                                                                                                                                                                           |Sampled |$\text{Truncnorm}(1, 1.5, 0, 7)$, each draw rounded to whole days; default 0.                                                                                                                                                                                                                                                                                             |Surveillance reporting practice (Eq. \@ref(eq:reporting-lag-cases))                                                                                                                                                                                                                  |
|$\rho_{\text{deaths}}$              |Probability that a true cholera death is reported.                                                                                                                                                                                                                                                            |Pinned  |0.42; prior $\text{Beta}(36.95, 51.02)$ for sensitivity runs. It cancels from the expected reported deaths (Eq. \@ref(eq:rho-deaths)).                                                                                                                                                                                                                                    |Random-effects meta-analysis of [Routh et al. 2017](https://doi.org/10.3201/eid2313.170529), [Shikanga et al. 2009](https://doi.org/10.4269/ajtmh.2009.09-0400) and [Bwire et al. 2013](https://doi.org/10.1371/journal.pntd.0002545)                                                |
|$\mu_{jt}$                          |Reported case fatality ratio: expected reported deaths per reported suspected case.                                                                                                                                                                                                                           |Derived |Equal to $\mu^{0}_{jt}$ in a simulation; in calibration, $\mu^{0}_{jt}$ shifted on the logit scale by $\xi_j$ and $e_{j,\text{yr}}$ (Eq. \@ref(eq:mu-jt)).                                                                                                                                                                                                                |See [Case fatality rate](#case-fatality-rate)                                                                                                                                                                                                                                        |
|$\mu^{0}_{jt}$                      |Prior centre of $\mu_{jt}$: the annual centres of the hierarchical GAM (Eq. \@ref(eq:cfr-gam)), interpolated daily on the logit scale between 1 July anchors (the `mu_jt` field of a configuration).                                                                                                          |Data    |0.13% to 7.5% in the default configuration.                                                                                                                                                                                                                                                                                                                               |WHO annual cholera record 1970 onward ([Our World in Data](https://ourworldindata.org/grapher/number-reported-cases-of-cholera), [WHO Weekly Epidemiological Record](https://www.who.int/publications/journals/weekly-epidemiological-record), [WHO Global Cholera and AWD Dashboard](https://who-global-cholera-and-awd-dashboard-1-who.hub.arcgis.com/)); `est_CFR_hierarchical()`, `make_mu_jt()`|
|$p^{\text{fatal}}_{jt}$             |Probability that a symptomatic onset is fatal, decided at onset; fatal onsets never enter $I_1$.                                                                                                                                                                                                              |Derived |$\mu_{jt}\,\rho / (\rho_{\text{deaths}}\,\chi^{\text{epi}})$ (Eq. \@ref(eq:p-fatal)); a configuration in which it reaches 1 is refused. Median 2.8% (0.2% to 10%) in the default configuration.                                                                                                                                                                           |                                                                                                                                                                                                                                                                                     |
|$\xi_j$                             |Location offset of $\text{logit}\,\mu_{jt}$.                                                                                                                                                                                                                                                                  |Derived |Prior $\mathcal{N}(0,\ \text{sd}_{\text{product}}^2 + \overline{\text{se}^2_{j}})$ with $\text{sd}_{\text{product}} = 0.3$; integrated out of the deaths likelihood for each simulated path, not sampled (Eq. \@ref(eq:mu-jt)).                                                                                                                                           |GAM standard errors and the residual error of its centre                                                                                                                                                                                                                             |
|$e_{j,\text{yr}}$                   |Calendar-year deviation of $\text{logit}\,\mu_{jt}$, blended across each 1 January.                                                                                                                                                                                                                           |Derived |Prior $\mathcal{N}(0,\ 0.70^2)$, and $\mathcal{N}(\bar{e}_j,\ 0.70^2)$ in forecast years; integrated out with $\xi_j$.                                                                                                                                                                                                                                                    |GAM country-year SD, $\text{sd}_{\text{year}}$ (Eq. \@ref(eq:cfr-gam))                                                                                                                                                                                                               |
|$\bar{e}_j$                         |Forecast shift: the posterior ensemble's weighted mean deviation for the latest observed year, which centres every forecast year.                                                                                                                                                                             |Derived |Computed after calibration; zero during calibration.                                                                                                                                                                                                                                                                                                                      |Posterior ensemble                                                                                                                                                                                                                                                                   |
|$\varphi_j$                         |Quasi-Poisson dispersion of weekly observed deaths in location $j$.                                                                                                                                                                                                                                           |Data    |At least 1; estimated from observed weekly deaths and cases, from the observed weeks only when the configuration carries `reported_tier` (Eq. \@ref(eq:deaths-quasipoisson)).                                                                                                                                                                                             |Observed surveillance                                                                                                                                                                                                                                                                |
|`reported_cases`, `reported_deaths` |Observed daily suspected cases and deaths by location, the targets of calibration, with their confidence weights (`reported_cases_weight`, `reported_deaths_weight`; 0.09 to 1) and surveillance tiers (`reported_tier`: 1 observed, 2 reconstructed, 3 imputed).                                             |Data    |Over the model window, with data up to 22 November 2026; days without data are missing, not zero.                                                                                                                                                                                                                                                                         |See [Surveillance reconciliation](#surveillance-reconciliation) on the Data page                                                                                                                                                                                                     |
|**Calibration**                     |                                                                                                                                                                                                                                                                                                              |        |                                                                                                                                                                                                                                                                                                                                                                          |                                                                                                                                                                                                                                                                                     |
|$\eta$                              |Coarsening exponent of the calibration posterior, $\eta = \alpha / n_{\text{obs}}$ (code name `eta`); not the epidemic threshold $\eta_j$.                                                                                                                                                                    |Derived |Set by the coarsening strength $\alpha$ (default 10) and the number of scored observations $n_{\text{obs}}$ (see [The coarsened posterior](#the-coarsened-posterior)).                                                                                                                                                                                                    |[Bissiri et al. 2016](https://doi.org/10.1111/rssb.12158); [Miller & Dunson 2019](https://doi.org/10.1080/01621459.2018.1469995)                                                                                                                                                     |



```{=latex}
\endgroup
```


<div id="transitions-table"></div>
## Table of stochastic transitions

Table \@ref(tab:transitions) lists the random draws of one day of the engine by compartment, in the order in which the engine makes them within each block, for the production mode, `rng`. Compartments hold whole numbers of people, and the reservoir $W_{jt}$ holds a continuous number of cells. The engine updates the compartments in a fixed sequence (susceptible, exposed, recovered, infectious and vaccinated, then the two infection draws and the environment), and each binomial draw is made on what the day's earlier draws have left. Background deaths come first in every human compartment: *surviving* $X$ is $X_{jt}$ less the day's background deaths in $X$, and the *progressing* exposed are drawn from the surviving $E$. Vaccination follows the day's births, deaths, waning, recoveries and onsets, and in its rows $S$, $E$, $I_1$, $I_2$, $R$ and $N^{\text{src}}_{jt}$ are the counts at that point ($N^{\text{src}}_{jt}$ is floored at 1 in the division). The day's first doses $\text{doses}^{(1)}_{j,t}$ are $\text{round}(\nu_{1,jt})$, capped at $N^{\text{src}}_{jt}$; each eligible compartment's share of them is rounded separately, and the shares are not rescaled to sum to $\text{doses}^{(1)}_{j,t}$. The two infection draws act on the susceptibles left after vaccination, the environmental draw on those left after the human-to-human one, while births, both forces of infection and the environment use the counts at the start of the day ($N_{jt}$, $I_{1,jt}$, $I_{2,jt}$ and $W_{jt}$). At $t = 0$ the initial infected are split between $I_1$ and $I_2$ by a binomial draw with probability $\sigma$.

```{=latex}
\begingroup\footnotesize\renewcommand{\_}{\textunderscore\allowbreak}
```



Table: (\#tab:transitions)Stochastic transitions of one day of the engine by compartment, followed by the observation draws.

|Term                                                 |Description                                                                                                                                                                                                                                                                    |Stochastic transition                                                                                                                                                                                                                                   |
|:----------------------|:----------------------------|:--------------------------------------------------|
|**Susceptible, $S$**                                 |                                                                                                                                                                                                                                                                               |                                                                                                                                                                                                                                                        |
|$- d_{jt} S_{jt}$                                    |Background deaths, drawn first.                                                                                                                                                                                                                                                |$\text{Binom}\big(S_{jt},\ 1 - e^{-d_{jt}}\big)$                                                                                                                                                                                                        |
|$+ b_{jt} N_{jt}$                                    |Births.                                                                                                                                                                                                                                                                        |$\text{Pois}\big(b_{jt} N_{jt}\big)$                                                                                                                                                                                                                    |
|$+ \varepsilon R_{jt}$                               |Waning of natural immunity, from $R$.                                                                                                                                                                                                                                          |$\text{Binom}\big(\text{surviving } R,\ 1 - e^{-\varepsilon}\big)$                                                                                                                                                                                      |
|$+ \omega_1 V_{1,jt}$                                |Waning of one-dose protection, from $V_1$.                                                                                                                                                                                                                                     |$\text{Binom}\big(\text{surviving } V_1,\ 1 - e^{-\omega_1}\big)$                                                                                                                                                                                       |
|$+ \omega_2 V_{2,jt}$                                |Waning of two-dose protection, from $V_2$.                                                                                                                                                                                                                                     |$\text{Binom}\big(\text{surviving } V_2,\ 1 - e^{-\omega_2}\big)$                                                                                                                                                                                       |
|$- \phi_1 \nu_{1,jt} S_{jt} / N^{\text{src}}_{jt}$   |Effective first doses, to $V_1$.                                                                                                                                                                                                                                               |$\text{round}\big(\phi_1\, \text{round}(\text{doses}^{(1)}_{j,t}\, S / N^{\text{src}}_{jt})\big)$                                                                                                                                                       |
|$- \Lambda_{j,t+1}$                                  |Human-to-human infections, to $E$, among the susceptibles who stay in $j$, after births, deaths, waning and vaccination. A negative rate (a seasonal envelope below zero) counts as zero.                                                                                      |$\text{Binom}\Big(\text{round}\big[(1-\tau_j) S\big],\ 1 - \exp\big(-\max(0, \beta_{jt}^{\text{hum}})\, \big[(1-\tau_j)(I_{1,jt}+I_{2,jt}) + \sum_{\forall i \neq j} \pi_{ij} \tau_i (I_{1,it}+I_{2,it})\big]^{\alpha_1} / N_{jt}^{\alpha_2}\big)\Big)$ |
|$- \Psi_{j,t+1}$                                     |Environment-to-human infections, to $E$, among the susceptibles left after the human-to-human infections. In the per-capita load $W_{jt}/N_{jt}$, $N_{jt}$ is floored at 1.                                                                                                    |$\text{Binom}\Big(\text{round}\big[(1-\tau_j) S\big],\ 1 - \exp\big(-\beta_{jt}^{\text{env}} (1-\theta_j)\, \frac{W_{jt}/N_{jt}}{\kappa + W_{jt}/N_{jt}}\big)\Big)$                                                                                     |
|**One-dose vaccinated, $V_1$**                       |                                                                                                                                                                                                                                                                               |                                                                                                                                                                                                                                                        |
|$- d_{jt} V_{1,jt}$                                  |Background deaths.                                                                                                                                                                                                                                                             |$\text{Binom}\big(V_{1,jt},\ 1 - e^{-d_{jt}}\big)$                                                                                                                                                                                                      |
|$- \omega_1 V_{1,jt}$                                |Waning, to $S$.                                                                                                                                                                                                                                                                |$\text{Binom}\big(\text{surviving } V_1,\ 1 - e^{-\omega_1}\big)$                                                                                                                                                                                       |
|$- \phi_2 \nu_{2,jt}$                                |Effective second doses, to $V_2$, given before the day's first doses. The day's second doses $\text{doses}^{(2)}_{j,t}$ are $\text{round}(\nu_{2,jt})$, capped at the $V_1$ left after deaths and waning; the recipients of ineffective doses stay in $V_1$.                   |$\text{round}\big(\phi_2\, \text{doses}^{(2)}_{j,t}\big)$                                                                                                                                                                                               |
|$+ \phi_1 \nu_{1,jt}$                                |Effective first doses from the eligible compartments $\mathcal{V}^{\text{src}}$: the sum of the first-dose rows of the $S$, $E$, $I_1$, $I_2$ and $R$ blocks.                                                                                                                  |$\sum_{X \in \mathcal{V}^{\text{src}}} \text{round}\big(\phi_1\, \text{round}(\text{doses}^{(1)}_{j,t}\, X / N^{\text{src}}_{jt})\big)$                                                                                                                 |
|**Two-dose vaccinated, $V_2$**                       |                                                                                                                                                                                                                                                                               |                                                                                                                                                                                                                                                        |
|$- d_{jt} V_{2,jt}$                                  |Background deaths.                                                                                                                                                                                                                                                             |$\text{Binom}\big(V_{2,jt},\ 1 - e^{-d_{jt}}\big)$                                                                                                                                                                                                      |
|$- \omega_2 V_{2,jt}$                                |Waning, to $S$.                                                                                                                                                                                                                                                                |$\text{Binom}\big(\text{surviving } V_2,\ 1 - e^{-\omega_2}\big)$                                                                                                                                                                                       |
|$+ \phi_2 \nu_{2,jt}$                                |Effective second doses, from $V_1$.                                                                                                                                                                                                                                            |$\text{round}\big(\phi_2\, \text{doses}^{(2)}_{j,t}\big)$                                                                                                                                                                                               |
|**Exposed, $E$**                                     |                                                                                                                                                                                                                                                                               |                                                                                                                                                                                                                                                        |
|$- d_{jt} E_{jt}$                                    |Background deaths.                                                                                                                                                                                                                                                             |$\text{Binom}\big(E_{jt},\ 1 - e^{-d_{jt}}\big)$                                                                                                                                                                                                        |
|$- \iota E_{jt}$                                     |Progression to infectiousness: the progressing exposed, split between $I_1$ and $I_2$ below.                                                                                                                                                                                   |$\text{Binom}\big(\text{surviving } E,\ 1 - e^{-\iota}\big)$                                                                                                                                                                                            |
|$- \phi_1 \nu_{1,jt} E_{jt} / N^{\text{src}}_{jt}$   |Effective first doses, to $V_1$.                                                                                                                                                                                                                                               |$\text{round}\big(\phi_1\, \text{round}(\text{doses}^{(1)}_{j,t}\, E / N^{\text{src}}_{jt})\big)$                                                                                                                                                       |
|$+ \Lambda_{j,t+1} + \Psi_{j,t+1}$                   |New infections, from the two infection draws of the $S$ block.                                                                                                                                                                                                                 |$\Lambda_{j,t+1} + \Psi_{j,t+1}$                                                                                                                                                                                                                        |
|**Symptomatic, $I_1$**                               |                                                                                                                                                                                                                                                                               |                                                                                                                                                                                                                                                        |
|$- d_{jt} I_{1,jt}$                                  |Background deaths.                                                                                                                                                                                                                                                             |$\text{Binom}\big(I_{1,jt},\ 1 - e^{-d_{jt}}\big)$                                                                                                                                                                                                      |
|$- \gamma_1 I_{1,jt}$                                |Recovery, to $R$.                                                                                                                                                                                                                                                              |$\text{Binom}\big(\text{surviving } I_1,\ 1 - e^{-\gamma_1}\big)$                                                                                                                                                                                       |
|$+ \sigma\,\iota\,E_{jt}$                            |Symptomatic onsets: each progressing individual is symptomatic with probability $\sigma$.                                                                                                                                                                                      |$\text{Binom}\big(\text{progressing } E,\ \sigma\big)$                                                                                                                                                                                                  |
|$- p^{\text{fatal}}_{jt}\,\sigma\,\iota\,E_{jt}$     |Fatal onsets: true cholera deaths, decided at onset, which never enter $I_1$ (see [Case fatality rate](#case-fatality-rate)).                                                                                                                                                  |$\text{Binom}\big(\text{symptomatic onsets},\ p^{\text{fatal}}_{jt}\big)$                                                                                                                                                                               |
|$- \phi_1 \nu_{1,jt} I_{1,jt} / N^{\text{src}}_{jt}$ |Effective first doses, to $V_1$.                                                                                                                                                                                                                                               |$\text{round}\big(\phi_1\, \text{round}(\text{doses}^{(1)}_{j,t}\, I_1 / N^{\text{src}}_{jt})\big)$                                                                                                                                                     |
|**Asymptomatic, $I_2$**                              |                                                                                                                                                                                                                                                                               |                                                                                                                                                                                                                                                        |
|$- d_{jt} I_{2,jt}$                                  |Background deaths.                                                                                                                                                                                                                                                             |$\text{Binom}\big(I_{2,jt},\ 1 - e^{-d_{jt}}\big)$                                                                                                                                                                                                      |
|$- \gamma_2 I_{2,jt}$                                |Recovery, to $R$.                                                                                                                                                                                                                                                              |$\text{Binom}\big(\text{surviving } I_2,\ 1 - e^{-\gamma_2}\big)$                                                                                                                                                                                       |
|$+ (1-\sigma)\,\iota\,E_{jt}$                        |Asymptomatic onsets: the progressing individuals who are not symptomatic.                                                                                                                                                                                                      |$\text{progressing } E - \text{symptomatic onsets}$                                                                                                                                                                                                     |
|$- \phi_1 \nu_{1,jt} I_{2,jt} / N^{\text{src}}_{jt}$ |Effective first doses, to $V_1$.                                                                                                                                                                                                                                               |$\text{round}\big(\phi_1\, \text{round}(\text{doses}^{(1)}_{j,t}\, I_2 / N^{\text{src}}_{jt})\big)$                                                                                                                                                     |
|**Recovered, $R$**                                   |                                                                                                                                                                                                                                                                               |                                                                                                                                                                                                                                                        |
|$- d_{jt} R_{jt}$                                    |Background deaths.                                                                                                                                                                                                                                                             |$\text{Binom}\big(R_{jt},\ 1 - e^{-d_{jt}}\big)$                                                                                                                                                                                                        |
|$- \varepsilon R_{jt}$                               |Waning of natural immunity, to $S$.                                                                                                                                                                                                                                            |$\text{Binom}\big(\text{surviving } R,\ 1 - e^{-\varepsilon}\big)$                                                                                                                                                                                      |
|$+ \gamma_1 I_{1,jt}$                                |Recoveries from $I_1$.                                                                                                                                                                                                                                                         |$\text{Binom}\big(\text{surviving } I_1,\ 1 - e^{-\gamma_1}\big)$                                                                                                                                                                                       |
|$+ \gamma_2 I_{2,jt}$                                |Recoveries from $I_2$.                                                                                                                                                                                                                                                         |$\text{Binom}\big(\text{surviving } I_2,\ 1 - e^{-\gamma_2}\big)$                                                                                                                                                                                       |
|$- \phi_1 \nu_{1,jt} R_{jt} / N^{\text{src}}_{jt}$   |Effective first doses, to $V_1$.                                                                                                                                                                                                                                               |$\text{round}\big(\phi_1\, \text{round}(\text{doses}^{(1)}_{j,t}\, R / N^{\text{src}}_{jt})\big)$                                                                                                                                                       |
|**Environment, $W$**                                 |                                                                                                                                                                                                                                                                               |                                                                                                                                                                                                                                                        |
|$- \delta_{jt} W_{jt}$                               |Decay of *V. cholerae*, drawn first and capped at the reservoir.                                                                                                                                                                                                               |$\min\big(\text{Pois}(\delta_{jt} W_{jt}),\ W_{jt}\big)$                                                                                                                                                                                                |
|$+ (1-\theta_j)\,\zeta_1 I_{1,jt}$                   |Cells shed by symptomatic infections, reduced by WASH.                                                                                                                                                                                                                         |$(1-\theta_j)\,\text{Pois}\big(\zeta_1 I_{1,jt}\big)$                                                                                                                                                                                                   |
|$+ (1-\theta_j)\,\zeta_2 I_{2,jt}$                   |Cells shed by asymptomatic infections, reduced by WASH.                                                                                                                                                                                                                        |$(1-\theta_j)\,\text{Pois}\big(\zeta_2 I_{2,jt}\big)$                                                                                                                                                                                                   |
|**Observation**                                      |                                                                                                                                                                                                                                                                               |                                                                                                                                                                                                                                                        |
|$\text{reported cases}_{j,t+1}$                      |Reported suspected cases (Eq. \@ref(eq:reported-cases)): the symptomatic onsets drawn from $E_{j,t-l_{\text{cases}}}$, fatal ones included, each reported with probability $\rho$ and grossed up by the PPV $\chi^{\text{eff}}$ in effect on the day those onsets enter $I_1$. |$\text{round}\big[\text{Binom}($symptomatic onsets from $E_{j,t-l_{\text{cases}}},\ \rho) / \chi^{\text{eff}}\big]$                                                                                                                                     |
|$\text{reported deaths}_{j,t+1}$                     |Reported cholera deaths (Eq. \@ref(eq:reported-deaths)): the fatal onsets among the same onsets, each reported with probability $\rho_{\text{deaths}}$.                                                                                                                        |$\text{Binom}\big($fatal onsets from $E_{j,t-l_{\text{cases}}},\ \rho_{\text{deaths}}\big)$                                                                                                                                                             |



```{=latex}
\endgroup
```

In the `expected` mode (see [Engine modes](#engine-modes)), every binomial and Poisson draw of Table \@ref(tab:transitions) is replaced by its mean (the number of trials times the probability, or the Poisson rate), and the roundings are skipped: those of births, of $(1-\tau_j)S$ in the two infection draws, of the dose counts and their shares, and of the reported cases. This gives the deterministic mean-field version of the model, on which the seed has no effect; at low counts it is biased upward relative to the mean of the stochastic model. The `replay` mode, which exists only to verify the engine against laser-cholera draw for draw, keeps that engine's deterministic symptomatic splits, its daily death hazard on $I_1$ and its raw-$W_{jt}$ dose-response.

<div id="vaccination-table"></div>
## Table of vaccination model terms

```{=latex}
\begingroup\footnotesize\renewcommand{\_}{\textunderscore\allowbreak}
```



Table: (\#tab:vaccination-terms)Vaccination terms of the engine: the two vaccinated compartments and the daily dose counts.

|Term                       |Population                    |Dynamics                                                                                            |Notes                                                                                                                                                                                                   |
|:------------|:----------------|:----------------------------------|:--------------------------------------|
|$V_{1,jt}$                 |People protected by one dose  |$V_{1,j,t+1} = V_{1,jt} + \phi_1\nu_{1,jt} - \phi_2\nu_{2,jt} - \omega_1 V_{1,jt} - d_{jt}V_{1,jt}$ |Within a day: background deaths, then waning to $S$, then effective second doses out to $V_2$, then effective first doses in from $\mathcal{V}^{\text{src}}$. Not exposed to either force of infection. |
|$V_{2,jt}$                 |People protected by two doses |$V_{2,j,t+1} = V_{2,jt} + \phi_2\nu_{2,jt} - \omega_2 V_{2,jt} - d_{jt}V_{2,jt}$                    |Within a day: background deaths, then waning to $S$, then effective second doses in from $V_1$. Not exposed to either force of infection.                                                               |
|$\text{doses}^{(1)}_{j,t}$ |First doses given on day $t$  |$\text{round}(\nu_{1,jt})$, capped at the eligible population $N^{\text{src}}_{jt}$                 |Shared across $\mathcal{V}^{\text{src}}$ in proportion to each compartment; the fraction $\phi_1$ of each share, rounded, moves to $V_1$. Recorded each day in the engine output (`dose_one_doses`).    |
|$\text{doses}^{(2)}_{j,t}$ |Second doses given on day $t$ |$\text{round}(\nu_{2,jt})$, capped at the $V_1$ left after the day's deaths and waning              |Given before the first doses; the fraction $\phi_2$, rounded, moves from $V_1$ to $V_2$, and the rest stay in $V_1$. Recorded each day in the engine output (`dose_two_doses`).                         |



```{=latex}
\endgroup
```

Only the effective fraction of each day's doses changes anyone's compartment: $\phi_1$ of the first doses given to each eligible compartment moves to $V_1$, and $\phi_2$ of the second doses moves from $V_1$ to $V_2$, each rounded to whole people, while ineffective doses leave their recipients where they were. The counts $\text{doses}^{(1)}_{j,t}$ and $\text{doses}^{(2)}_{j,t}$ include every dose given, effective or not, and fall below the scheduled $\nu_{1,jt}$ and $\nu_{2,jt}$ only where a cap binds. Over the model window the default configuration schedules 170.09 million first doses and 36.91 million second doses in 20 countries. Most second doses fall in 2018--2022 (32.08 million); the other 4.83 million are given in Zambia in July 2024, in Mozambique from March to June 2026 and in the Democratic Republic of the Congo from May to October 2026.
