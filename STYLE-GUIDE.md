# MOSAIC-docs Style Guide

**Audience:** anyone (human or AI) editing the MOSAIC-docs bookdown site.
**Authority:** this document is binding. All `.Rmd` edits must conform.
**Maintained by:** John Giles.
**Status:** final edition. The site describes MOSAIC 2.0.0 (December 2026), the last release; cholera is no longer an actively developed MOSAIC disease system. Chapters are written in timeless present tense. The release history lives only in the Model versions chapter (`06-model-versions.Rmd`), a table of the major versions; the evidence for a design choice, and its caveats, are stated briefly where the choice is described.

The corpus has been written by one author with a strong, consistent voice and a meticulous math system. **Do not improvise on math or notation.** When in doubt, match the surrounding section verbatim and ask before introducing a new symbol.

---

## 1. Math conventions

### 1.1 Variable assignments — fixed and not to be reused

These are the canonical assignments used throughout the model description. Do not repurpose any of these symbols for a new quantity without explicit approval.

**State variables (Latin italic):**

| Symbol | Meaning |
|---|---|
| $S$ | Susceptible |
| $E$ | Exposed |
| $I_1$ | Symptomatic infectious |
| $I_2$ | Asymptomatic infectious |
| $R$ | Recovered |
| $V_1, V_2$ | One-/two-dose vaccinated |
| $W$ | Environmental reservoir |
| $N$ | Total population |
| $C, D, y$ | Observed cases, deaths, generic counts |
| $\hat{y}_{jt}$ | Model-predicted mean of a count in the calibration likelihood (never $\mu_{jt}$, which is the reported CFR) |

**Demographic rates:**

| Symbol | Meaning |
|---|---|
| $b_{jt}$ | Birth rate (lowercase) |
| $d_{jt}$ | Background mortality (lowercase) |
| $\mu_{jt}$ | Reported case fatality ratio: expected reported deaths per reported suspected case, by location and day (code-name `mu_jt`). Replaces the static $\mu_j$ and the retired IFR decomposition below |

**Parameters (Greek, fixed assignment):**

| Symbol | Role |
|---|---|
| $\beta_{jt}^{\text{hum}}, \beta_{jt}^{\text{env}}$ | Transmission rates (baseline $\beta_{j0}^{\text{hum}}, \beta_{j0}^{\text{env}}$) |
| $\gamma_1, \gamma_2$ | Recovery rates; $\gamma_{\mathrm{eff}}$ is the effective removal rate |
| $\sigma$ | Proportion symptomatic |
| $\iota$ | Incubation rate |
| $\omega_1, \omega_2$ | Vaccine waning rates |
| $\varepsilon$ | Natural-immunity waning rate — **always `\varepsilon`, never `\epsilon`** |
| $\phi_1, \phi_2$ | Vaccine effectiveness |
| $\nu_{1,jt}, \nu_{2,jt}$ | Vaccination delivery rates |
| $\zeta_1, \zeta_2$ | Shedding rates |
| $\delta_{jt}$ | Environmental decay rate |
| $\theta_j$ | WASH-mediated contact (subscript $j$ only) |
| $\tau_i$ | Departure probability (subscript $i$ = origin) |
| $\pi_{ij}$ | Diffusion $i\!\to\!j$ |
| $\rho$ | Care-seeking probability: proportion of true symptomatic infections presenting as suspected cases |
| $\psi_{jt}$ | Environmental suitability |
| $\kappa$ | Half-saturation constant of the environmental dose-response: the per-capita reservoir load $W_{jt}/N_{jt}$ (cells per resident) at which the environmental hazard is half its maximum |
| $\alpha_1, \alpha_2$ | Force-of-infection exponents |
| $\Lambda_{j,t+1}, \Psi_{j,t+1}$ | Human / environmental force of infection (uppercase) |
| $\boldsymbol{\Theta}$ | Parameter vector (bold italic uppercase theta) |
| $\mathcal{L}, \mathcal{B}, \mathcal{H}_{jt}, \mathcal{C}_{ij}, \mathcal{G}^{\mathrm{hum}}, \mathcal{G}^{\mathrm{env}}, \mathcal{z}$ | Calligraphic: likelihood, best subset, hazard, coupling, route generation-interval kernels (human, environmental), shedding ratio |
| $\mathcal{V}^{\text{src}}$ | Set of compartments eligible for first-dose vaccination (subset of $\{S, E, I_1, I_2, R\}$); code-name `nu_jt_sources` |
| $\zeta_{\text{ratio}}$ | Symptomatic-to-asymptomatic shedding ratio, $\zeta_1 / \zeta_2$ |
| $\chi^{\text{end}}, \chi^{\text{epi}}$ | Diagnostic / reporting rate in endemic vs. epidemic periods |
| $\rho_{\text{deaths}}$ | Death detection rate (analogous to $\rho$ for cases) |
| $\eta_j$ | Per-location epidemic prevalence threshold (epidemic-trigger Isym/N) |
| $l_{\text{cases}}$ | Reporting lag in days from symptom onset to report; deaths are reported on the same lag. ($l_{\text{deaths}}$ is retired; use it only in the Model versions chapter) |
| $\mu_{j,0}, \mu_{j,1}, \mu_{j,\text{epi}}$ | **Retired** (the decomposed daily mortality hazard of early versions: baseline, linear-trend factor, epidemic-period multiplier). Model versions chapter only; do not reuse |
| $p^{\text{fatal}}_{jt}$ | Probability that a symptomatic onset is fatal, $\mu_{jt}\,\rho/(\rho_{\text{deaths}}\,\chi^{\text{epi}})$ (code-name `p_fatal_jt`) |
| $\mu^{0}_{jt}$ | Prior centre of the reported CFR: the WHO-annual GAM centres expanded daily by `make_mu_jt()` (the `config$mu_jt` a configuration carries) |
| $\xi_j$ | Location offset of the reported CFR on the logit scale, integrated out of the deaths likelihood (code-name `a` / `a_j`) |
| $e_{j,\text{yr}}$ | Country-year effect of the reported CFR on the logit scale: the GAM's country-year random effect, and the calendar-year deviation integrated out of the deaths likelihood (code-name `delta_{j,y}`) |
| $\bar{e}_j$ | Forecast shift: ensemble-weighted mean deviation for the latest observed year, centring every forecast year (code-name `forecast_shift`) |
| $\text{yr}^{\ast}_j$ | Latest calendar year observed past its New Year blend (the anchor year for $\bar{e}_j$) |
| $\varphi_j$ | Quasi-Poisson dispersion of weekly observed deaths (`\varphi`, distinct from vaccine effectiveness $\phi_1, \phi_2$) |
| $\text{sd}_{\text{year}}, \text{sd}_{\text{product}}, \text{sd}_{\text{country}}$ | Logit-scale SDs of the reported-CFR prior: GAM country-year SD (0.70), residual error of the GAM centre against observed reported CFR (0.3), GAM between-country SD (code-names `sd_year`, `sd_product`, `tau`) |
| $u_j, f, g_j$ | GAM country random intercept, global smooth trend, country factor-smooth trend (`est_CFR_hierarchical()`; local to the CFR subsection) |
| $B_{\text{yr}}(t)$ | Calendar-year basis of the CFR deviations: 1 inside the year, linear 60-day blend across each 1 January |
| $m_{jw}, D_{jw}, \bar{w}_{jw}$ | Expected reported deaths, observed deaths and mean scoring weight in reporting week $w$ (deaths likelihood; $\bar{w}_{jw}$ is also the weight of week $w$ under the optional weekly cases rule, `cases_scoring = "weekly"`) |
| $C_{j,t}^{\text{obs}}, C_{j,t}^{\text{est}}$ | Observed and model-estimated cases at location $j$ on day $t$: the cells of the default (daily) cases likelihood (`05-model-calibration.Rmd`, `cases_scoring = "daily"`). The comma between $j$ and $t$ is that chapter's original form, kept as a section-local exception to §1.2 |
| $C_{jw}^{\text{obs}}, C_{jw}^{\text{est}}$ | Observed and model-estimated cases summed over reporting week $w$ (a Monday-to-Sunday block): the cells of the optional weekly cases rule (`05-model-calibration.Rmd`, `cases_scoring = "weekly"`). $\hat{y}_{jw}$ is the generic predicted weekly total |
| $K_j$ | Number of integrated CFR quantities at location $j$ (the offset plus one deviation per calendar year) |
| $\tau^{0}_i, \text{sd}_{\tau}$ | Median and log-scale SD of the overland departure-probability prior |
| $\text{days}_{\text{short}}, \text{days}_{\text{long}}, \text{days}_{\text{spread}}$ | Environmental survival times; $\text{days}_{\text{long}} = \text{days}_{\text{short}} + \text{days}_{\text{spread}}$ |
| $\delta_{\text{min}}$ | Slowest environmental decay rate, $1/\text{days}_{\text{long}}$, reached at $\psi_{jt} = 1$; it bounds the environmental part of $R_{0,j}$ from above |
| $\text{days}_{\text{inf}}$ | Expected number of days one infection spends infectious: the normaliser of the human generation-interval kernel $\mathcal{G}^{\mathrm{hum}}$ |
| $\text{shed}_{\text{tot}}$ | Expected total shedding of one infection, in normalised shedding units: the normaliser of the environmental route infectiousness |
| $\text{prop}S_j, \text{prop}E_j, \text{prop}I_j, \text{prop}R_j, \text{prop}V_{1,j}, \text{prop}V_{2,j}$ | Initial-condition proportions of location $j$; a comma only where a dose index precedes $j$ |
| $\psi^{\ast}_{jt}$ | EWMA-smoothed environmental suitability (raw output is $\psi_{jt}$) |
| $a_{\psi^{\ast}}, b_{\psi^{\ast}}, z_{\psi^{\ast}}, k_{\psi^{\ast}}$ | Shape parameters for the $\psi \to \psi^{\ast}$ transformation |
| $\beta_{j0}^{\text{tot}}$ | Total baseline transmission rate, sampled in calibration; $\beta_{j0}^{\text{hum}} = p_\beta\,\beta_{j0}^{\text{tot}}$ and $\beta_{j0}^{\text{env}} = (1-p_\beta)\,\beta_{j0}^{\text{tot}}$ are derived (code-name `beta_j0_tot`) |
| $p_\beta$ | Human-to-human share of the total baseline transmission rate (code-name `p_beta`) |
| $\omega^{\text{mob}}, \gamma^{\text{mob}}$ | Gravity-model population and distance-decay exponents of $\pi_{ij}$ (code-names `mobility_omega`, `mobility_gamma`). Distinct from the vaccine waning rates $\omega_{1,2}$ and recovery rates $\gamma_{1,2}$ |
| $\theta^{\text{mob}}$ | Proportionality constant of the expected trips $M_{ij}$ (Equation `eq:M`): the overall number of trips per person in an origin population. Distinct from the WASH-mediated contact $\theta_j$ |
| $t_0$ | Initial-condition seeding epoch (code-name `ic_t0`; `04-model-description.Rmd` Initial conditions only) |
| $\lambda_j$ | Mean daily onset rate back-calculated from reported cases in the initial-condition window (local to the E/I initial-conditions subsection) |
| $f(t)$ | Sum of the four harmonic terms of the seasonal envelope $1 + f(t)$ (local to the Seasonality section; distinct from $f(\psi_{jt})$ in the decay-rate section) |

**Calibration symbols (local to `05-model-calibration.Rmd`):**

| Symbol | Meaning |
|---|---|
| $\eta$ | Coarsening exponent (learning rate) of the calibration posterior, $\eta = \alpha / n_{\text{obs}}$ (code-name `eta`). Always bare: the location-indexed $\eta_j$ is the epidemic threshold |
| $\alpha$ | Coarsening strength: the number of effective independent observations the likelihood is trusted with (code-name `coarsening_alpha`, default 10). Always bare: $\alpha_1, \alpha_2$ are the force-of-infection exponents |
| $n_{\text{obs}}, n_{\text{sim}}$ | Number of scored observation cells (code-name `n_obs_scored`); number of draws |
| $\pi_\eta$ | The coarsened posterior, $\pi_\eta(\boldsymbol{\Theta}) \propto P(\boldsymbol{\Theta})\,\mathcal{L}(\boldsymbol{\Theta})^{\eta}$ |
| $\tilde w_i$, $\tilde w(\eta)$ | Normalised coarsened weight of draw $i$ (`weight_all`); the weight vector at exponent $\eta$ |
| $u_i$ | Unnormalised tempered weight of draw $i$, $u_i = \mathcal{L}(\boldsymbol{\Theta}^{(i)})^{\eta}$ (distinct from the CFR subsection's $u_j$) |
| $\mathcal{L}_{\max}$ | Largest likelihood among the draws |
| $q$ | Ensemble size: the number of best-fitting draws kept as members |
| $r$ | Required ratio of the ensemble ESS to the posterior ESS (code-name `best_subset_ratio`, default 0.2) |
| $\pi_{\mathcal{B}}$ | The ensemble: the members $\mathcal{B}$ at their renormalised weights |
| $p_{\mathcal{B}}$ | Posterior probability that a draw is a member, $\sum_{i \in \mathcal{B}} \tilde w_i$ (code-name `best_subset_mass`); $D_{\text{KL}}(\pi_{\mathcal{B}} \,\|\, \pi_\eta) = -\log p_{\mathcal{B}}$. Not $m$, which is taken by $m_{jw}$ |
| $\text{ESS}_{\text{all}}, \text{ESS}_{\text{best}}$ | Kish ESS of the coarsened weights over all valid draws, and over the members; $\text{ESS}_{\text{all}}^{\text{target}}$ is the ensemble ESS target divided by $r$ |
| $\eta^{\ast}$ | Supported resolution: the largest $\eta \in (0, 1]$ whose weights reach $\text{ESS}_{\text{all}}^{\text{target}}$ (a diagnostic only) |
| $f_1$ | Kish ESS fraction of the untempered ($\eta = 1$) weights (code-name `ess_untempered_frac`); the likelihood is flat when $f_1 \ge$ `flat_ess_frac` (0.01) |
| $s_\theta, \mathrm{MCE}_\theta$ | Posterior SD of a generic parameter $\theta$, and the Monte Carlo error of its posterior mean |
| $B, B'$ | Number of seed batches; the number of batches holding at least 1% of the members' weight |
| $\hat k$ | Pareto tail shape of the importance weights (PSIS) |
| $A$ | Agreement index of the legacy weighting schemes: weight entropy divided by $\log\lvert\mathcal{B}\rvert$ |
| $n_{\text{bins}}$ | Histogram bins of the data-informativeness check |

**Report names.** The calibration report (`metric_glossary.yml`) writes $\mathcal{B}$, $q$ and $\text{ESS}_{\text{best}}$ as $E$, $|E|$ and $\text{ESS}_E$. The docs keep $\mathcal{B}$, $q$ and $\text{ESS}_{\text{best}}$ because $E$ is the Exposed compartment; `05-model-calibration.Rmd` states the mapping once.

**Retired symbols (do not reuse):** $w_{\text{gibbs}}$ (now the bare $\eta$); $V^{\text{imm}}, V^{\text{sus}}, V^{\text{inf}}$ (vaccinated sub-compartments of early diagrams; the model has single $V_1$ and $V_2$ compartments); the AIC parameter count $k$ (every draw has the same parameters, so it cancels); $\widehat{\delta}_j$ (now $\delta_{\text{min}}$); $S_w$, $D_{\mathrm{hum}}$, $g^{\mathrm{hum}}$ and $g^{\mathrm{env}}$ of the generation-interval kernels (now $\text{shed}_{\text{tot}}$, $\text{days}_{\text{inf}}$, $\mathcal{G}^{\mathrm{hum}}$ and $\mathcal{G}^{\mathrm{env}}$); $\text{prop}S_{,j}$ and the other comma-led proportions (now $\text{prop}S_j$ and so on).

**Decided without a symbol.** `beta_jt_multiplier`, the optional location-by-day multiplier of both transmission rates, is named by its config field in prose. The dose caps of the engine (first doses at the donor pool; second doses at $V_1$, applied before first doses) are stated in prose beside the equation system, not written as $\min(\cdot)$ terms.

**Rule on introducing new symbols.** When MOSAIC-pkg adds a parameter without an existing math symbol (e.g., `rho_deaths`, `nu_jt_sources`), **propose** a candidate in the editing thread and **pause for approval** before writing it into a `.Rmd`. Do not silently invent notation.

**Rule on apparent symbol collisions.** When MOSAIC-pkg introduces a new prior for a parameter that already has a documented symbol (e.g., the new `kappa` literature-derived prior shares the role of the existing $\kappa$ for ID₅₀ concentration), treat it as the **same symbol** with an updated prior — do not introduce a parallel notation.

### 1.2 Subscript / superscript order — strict

- **Adjacent location + time**: no comma. $S_{jt}$, $N_{jt}$, $\beta_{jt}$.
- **Next-step time index**: comma inserted before $t+1$. $S_{j,t+1}$, $\Lambda_{j,t+1}$.
- **Multi-index parameters**: comma between the discrete index and the spatiotemporal index. $V_{1,jt}$, $I_{1,jt}$, $\nu_{1,jt}$.
- **Origin–destination pairs**: no comma, no space. $\pi_{ij}$, $d_{ij}$.
- $J, T$ uppercase = total counts. Sums run $\sum_{j=1}^{J}$, $\sum_{t=1}^{T}$.

### 1.3 `\text{}` vs `\mathrm{}` — preserve section-local convention

The corpus is not uniform on this. Match the local section rather than retroactively standardize.

- **`\text{}`** dominates in older / system equations for compartment and transmission-rate superscripts (`\text{hum}`, `\text{env}`, `\text{obs}`, `\text{est}`, `\text{end}`, `\text{epi}`) and for units (`\text{days}`, `\text{cells}`).
- **`\mathrm{}`** dominates in newer sections (R-effective, spatial hazard, generation-time) for derived-quantity tags (`\gamma_{\mathrm{eff}}`, $R_{jt}^{\mathrm{intr}}$, $R_{jt}^{\mathrm{extr}}$) and for statistics ($\mathrm{VMR}$, $\mathrm{CV}$, $\mathrm{Var}$, $\mathrm{Mean}$). It also appears for distribution names in newer prose ($\mathrm{Exp}$, $\mathrm{Gamma}$).

**Rule:** when adding to an existing section, copy that section's choice. When writing an entirely new section, prefer `\text{}` for compartment/transmission-rate superscripts and units, and `\mathrm{}` for derived-quantity tags and statistical operators.

### 1.4 Hats / bars / tildes / stars

| Decoration | Meaning | Example |
|---|---|---|
| $\hat{x}$ / $\widehat{x}$ | Best-fit / estimated | $\hat{\boldsymbol{\Theta}}$, $\widehat{\text{ESS}}$, $\widehat{W}_{jt}$ |
| $\bar{x}$ | Mean | $\bar y_{jt}, \bar\psi_j, \bar w, \bar\varepsilon$ |
| $\tilde{x}$ | Truncated / normalized weight | $\tilde{w}_i$, $\mathbf{\tilde{w}}$ |
| $x^{*}$ or $x^{\ast}$ | Pooled / effective compound quantity | $S^{*}_{jt}$, $I_{jt}^{\ast}$ |

Use `\widehat` for multi-letter hats; `\hat` for single letters.

### 1.5 Distribution notation

- $X \sim \text{Beta}(a, b)$ — **positional args, no $\alpha,\beta$ labels**
- $\sim \text{Uniform}(a, b)$
- $\sim \text{Gamma}(s, r)$ — Gamma is (shape, rate)
- $\sim \text{Lognormal}(\mu, \sigma)$
- $\sim \text{Binom}(n, p)$, $\sim \text{Pois}(\lambda)$
- $\sim \mathrm{Exp}(\lambda)$ in newer prose
- $\sim \text{Truncnorm}(\mu, \sigma, a, b)$ when adding truncated-normal priors (mean, sd, lower, upper)
- Density notation: $f(y \mid \hat{y})$, $P(\cdot \mid \cdot)$, $\log P(\cdot)$

### 1.6 Functions and operators

- $\log\mathcal{L}$, $\log\Gamma$, $\arg\max_{\boldsymbol{\Theta}}$, $\arg\min$
- $\mathbb{E}[\cdot]$ expectation, $\mathbb{V}[\cdot]$ variance, $\Pr(\cdot)$ probability
- $Q^{(\tilde w)}_p$ weighted quantile
- $\text{pbeta}(\psi_{jt}\mid s_1, s_2)$ Beta CDF
- $\text{Sigmoid}(\cdot)$, $\text{LSTM}(\cdot)$
- The shedding ratio is $\mathcal{z}$ (calligraphic z) — preserve, do not "fix" to italic $z$.

### 1.7 Units

- Full form, in math: `\text{cells}~\text{mL}^{-1}~\text{person}^{-1}~\text{day}^{-1}` (tildes for spaces, negative-exponent form, **never slashes**).
- Short form after a numeric: `0.2 \ \text{day}^{-1}`.
- Days inside fractions/composite expressions: `\text{days}_{\text{short}}`, `\text{days}_{\max}`.
- Confidence intervals in prose: `value (lo–hi 95% CI)` — e.g., `$0.64$ ($0.32$–$0.96$ 95% CI)`.

### 1.8 Equation environments

| Pattern | When to use |
|---|---|
| `\begin{equation} ... (\#eq:label) \end{equation}` | Labeled, cross-referenced equation |
| `\begin{equation}\begin{aligned} ... \end{aligned}\end{equation}` | Multi-line aligned system (e.g., the SVEIRWS difference equations, FOI partitions) |
| `\begin{cases} ... \end{cases}` | Piecewise definitions (gravity-model diagonal, AIC weight truncation) |
| `$$ ... $$` | Unlabeled inline display math (commonly prior specifications) |
| `\[ ... \]` | Used in newer sections (R-effective, generation time) for unlabeled displays — both forms are accepted |
| `\@ref(eq:name)` | In-text cross-reference to a labeled equation |

Section labels inside aligned systems use `\mathbf{\text{Label:}}` followed by spacing such as `\\[3mm]`.

---

## 2. Voice and prose

### 2.1 First-person plural — non-negotiable

Methodology is narrated in first-person plural: *"we describe", "we used", "we estimated", "we modeled", "we calculated", "our model", "our approach"*. The corpus is academic-paper voice with active verbs. Passive voice appears only where natural English requires it; never as a stylistic default.

### 2.2 Standard sentence frames

- After an equation: **"Where, $X$ is..."** or **"Where $X$ is..."** (the comma is optional — preserve whichever appears in the surrounding section)
- Caveats: **"Note that..."**
- Detail: **"Specifically..."**
- Conclusion: **"Therefore..."** / **"Thus..."**
- Construction: **"In this formulation..."** / **"This formulation..."**
- Hedging vocabulary: *approximately*, *likely*, *may*, *potentially*, *generally*, *typically*

### 2.3 Italics

- Scientific names always italicized: *V. cholerae*, *Vibrio cholerae*
- Defined-term emphasis: *brute-force random sampling*, *likelihood function*, *equi-dispersion*, *over-dispersed*
- Method names: *Markov-Chain Monte Carlo*, *Latin-hypercube*, *importance sampling*
- Run-in paragraph heads, ending in a full stop, with the paragraph continuing on the same line: `*Symptomatic individuals ($\gamma_1$).* Individuals in the $I_1$ compartment...`; likewise the labels of numbered steps: `1. *Sampling.* We draw...`

### 2.4 Bold

Bold is for structure only:

- Equation system labels: `\mathbf{\text{Susceptible population:}}` (the bold section divider inside a multi-line aligned system).
- Group rows of the parameter and stochastic-transitions tables.
- The labels of a list of data sources or repositories: `- **GTFCC OCV Dashboard**: ...`.
- The model's full name at its first mention on the front page.

**No bold in running prose**: not for emphasis, not for a caveat, not for a run-in head. Emphasise a word with italics, sparingly, and state a caveat as a *Note that...* sentence (§3.6).

**Do NOT bold the parenthetical annotation that labels a distribution.** Use plain `\text{}` (italic-on-roman-style math text), not `\mathbf{\text{}}`:

```latex
\chi^{\text{epi}} \sim \text{Beta}(4.79, 1.53) \quad \text{(epidemic PPV, mean} \approx 0.76\text{)}.
```

Not:

```latex
\chi^{\text{epi}} \sim \text{Beta}(4.79, 1.53) \quad \mathbf{\text{(epidemic PPV, mean} \approx 0.76)}.
```

### 2.5 Citations

**The corpus uses inline Markdown hyperlinks, not bookdown `[@key]` BibTeX citations.** There is no bibliography file and no References page. New citations must follow this pattern.

| Form | Example |
|---|---|
| `[Author Year](URL)` | `[Codeço 2001](https://doi.org/10.1186/1471-2334-1-1)` |
| `[Author (Year)](URL)` | `[Fung (2014)](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC3926264/)` |
| `[Author et al. Year](URL)` | `[Azman et al 2013](http://...)` |
| `[Author *et al.* Year](URL)` | `[Elvira *et al.* 2022](https://...)` — italicized in calibration section |
| `[Author & Coauthor Year](URL)` | `[Kahn & Marshall 1953](...)` |

Both `Author Year` and `Author (Year)` appear in the corpus. **Match the prevailing form in each surrounding paragraph** rather than impose one globally.

URL preference order: DOI > PMC > publisher landing > journal abstract > preprint.

### 2.6 Paragraph rhythm

- 2–5 sentences typical; split a paragraph that runs past about eight sentences at its natural break
- Long compound sentences with semicolons and em-dashes are normal
- Pattern: one idea → display equation or figure → defining/interpreting paragraph
- After an equation: a paragraph identifying its symbols and (often) a follow-up paragraph interpreting it

### 2.7 Code in the chapters

The chapters read as an academic paper about the model, not as a manual for the package. Do not write control-list entries, configuration fields, file names, engine modes or other implementation detail into them: name the quantity in words or by its symbol. Where a reader needs the implementation, link the function to its page on the MOSAIC-pkg reference site, once, as in [`run_MOSAIC()`](https://docs.idmod.org/MOSAIC-pkg/reference/run_MOSAIC.html). The exceptions are a configuration field that is the only name of a quantity (`beta_jt_multiplier`, the initial-condition priors `prop_V1_initial` and so on, the observed series `reported_cases`), covariate names defined in their own table, and software citations (`keras3`, `minpack.lm`). Implementation detail, such as the engine modes, belongs in the Code chapter.

---

## 3. Document structure

### 3.1 Headings hierarchy

```
# Chapter title (one per .Rmd)
## Major section
### Subsection
#### Sub-subsection (rare)
```

### 3.2 Cross-references

- Equations: `Equation \@ref(eq:label)` or `Equations \@ref(eq:a) and \@ref(eq:b)`
- Figures: `Figure \@ref(fig:label)`
- Tables: `Table \@ref(tab:label)`
- Sections: `[text](#id)`, where `{#id}` is an explicit heading ID. Bookdown resolves it to `page.html#id` in the HTML and to an internal link in the PDF. Never link to the site by absolute URL. Keep the existing IDs, which other sites link to (`model-calibration-1`, `negative-binomial-density`, `posterior-predictive-intervals`)
- A code-chunk's label is also the figure/table label

### 3.3 Manual anchors for non-chapter links

```html
<div id="parameters-table"></div>
## Table of model parameters
```

Linked from prose as `[Table of model parameters](#parameters-table)`.

### 3.4 Figure chunks

```r
(ref:label-cap) Caption. Reference equations with \@ref(eq:name) and use inline math such as $\psi_{jt}$. Italicize *V. cholerae*.

{r label, echo=FALSE, message=FALSE, warning=FALSE, fig.align='center', out.width="100%", fig.cap="(ref:label-cap)"}
knitr::include_graphics("figures/filename.png")
```

- A caption that cross-references anything (`\@ref()`) goes in a bookdown text reference: one paragraph on one line, `(ref:label-cap) ...`, just before the chunk, and the chunk sets `fig.cap="(ref:label-cap)"`. With `out.width` or `fig.align`, knitr writes the PDF caption as raw LaTeX, where a `\\@ref()` inside the R string prints as literal text (the HTML hides the fault). A caption without references can stay in `fig.cap`.
- Captions: 1–3 sentences.
- Re-reference relevant equation.
- Italicize *V. cholerae* and use math symbols inline.
- `out.width` typically `"100%"`; occasionally `"95%"`, `"102%"`, `"103%"` for specific figures.

### 3.5 Tables

- Built with `knitr::kable(format = "pipe")`, which renders as a pandoc pipe table in both the HTML and the PDF. Do not use `kableExtra`: its LaTeX tables reach the PDF as raw LaTeX, where a `\@ref()` or a `%` in the caption breaks.
- Math inside cells uses `$...$`; a hand-written markdown table (with a `Table: (\#tab:label) Caption.` line) is used where the column widths need setting.
- No grouped column headers; say what the columns group in the caption.
- Captions match figure-caption tone; keep `_` and `$` out of them.

### 3.6 Cautions and notes

- An italicized standalone paragraph is used for important model caveats:
  *"Note that this initial version of the model is fitted to a rather small amount of data..."*

---

## 4. Hard rules — do NOT do these without asking

1. **Do not invent a math symbol** for a parameter that has only a code-name in MOSAIC-pkg. Propose a candidate and pause for approval.
2. **Do not re-derive an equation** beyond what the source code dictates. If MOSAIC-pkg or laser-cholera implements a formula, the docs version must match the implementation (modulo notation).
3. **Do not change an existing symbol** that's already documented. No retroactive rewrites of established notation.
4. **Do not switch citation style** to BibTeX (`[@key]`). The corpus is 100% inline Markdown links.
5. **Do not standardize the `\text{}` vs `\mathrm{}` choice retroactively.** Match the surrounding section.
6. **Do not use citation forms without a URL.** Every citation in the corpus is hyperlinked.
7. **Do not skip the "Where, $X$ is..." pattern** after introducing a new equation. Symbols must be defined immediately.
8. **Do not put version history in the chapters.** They describe MOSAIC 2.0.0 in present tense; the release history belongs in the Model versions chapter. State the evidence for a design choice, and its caveats, briefly where the choice is described.

---

## 5. Pre-flight checklist for every doc edit

Before committing a change to any `.Rmd`:

- [ ] All new symbols appear in the parameter table or are explicitly defined in prose with a "Where, $X$ is..." sentence.
- [ ] No existing symbol has been silently re-purposed.
- [ ] Equations match the implementation in MOSAIC-pkg or laser-cholera (verify by reading the relevant source file).
- [ ] Citations are inline Markdown hyperlinks with a DOI/PMC/publisher URL.
- [ ] Scientific names are italicized: *V. cholerae*, *Vibrio cholerae*.
- [ ] Figure/table cross-references use `\@ref(fig:name)` / `\@ref(tab:name)` / `\@ref(eq:name)`.
- [ ] First-person plural ("we") is used for methodology choices.
- [ ] `\varepsilon` is used (not `\epsilon`) for natural-immunity waning.
- [ ] Units are in negative-exponent form (`\text{day}^{-1}`), never slash form.
- [ ] No version tags or development history outside `06-model-versions.Rmd`.
- [ ] No code names in the prose beyond the exceptions of §2.7, and no bold in running prose (§2.4).
- [ ] Bookdown builds without errors: `Rscript -e "bookdown::render_book('index.Rmd')"`.

---

## 6. Reference exemplars

When unsure about voice or rigor, model new prose on these sections of `04-model-description.Rmd`:

- **Transmission dynamics** — canonical equation introduction, "Where, $X$ is..." pattern
- **Shedding of *V. cholerae*** — prior specification with literature table and uncertainty rationale
- **Spatial dynamics** — multi-equation derivation with interpretation
- **The spatial hazard** — newer `\mathrm{}` convention and `\[ \]` displays

For calibration-style writing, model on `05-model-calibration.Rmd` in full.

---

**End of style guide.** When in doubt, ask the maintainer before editing.
