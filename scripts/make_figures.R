# Regenerate the figures of the MOSAIC-docs final edition from MOSAIC 2.0.0.
#
# Run from the MOSAIC-docs root, with MOSAIC 2.0.0 installed and the MOSAIC-pkg,
# MOSAIC-data and open-meteo-pipeline repos next to this one under a single root folder:
#
#     Rscript scripts/make_figures.R [section ...]
#
# Sections: map, seasonal, climate, suitability, vaccination, cfr, symptomatic,
# mobility, observation_priors, rho_deaths, immune_decay, generation_time, likelihood,
# forecast_cv. With no argument every section runs.
#
# Reads the model inputs in MOSAIC-pkg/model/input and the processed data in
# MOSAIC-data/processed (through get_paths()), the ENSO series of the shipped
# suitability fit (MOSAIC-data/processed/psi_provenance/v1.9.0_E), and the packaged
# config_default (v8.0) and priors_default (v19.0). Writes figures/ in this repo and
# nothing else: the
# MOSAIC-pkg plot_*() functions run into a temporary folder and only the figures a
# chapter uses are copied here. The one estimator it runs, est_symptomatic_prop()
# (which draws proportion_symptomatic.png), is pointed at temporary copies of its
# input and output folders, so the shipped model inputs are never rewritten.
#
# Not regenerated here: the model diagram (diagrams/v_2_0.drawio, edited in draw.io);
# vibrio_decay_rate, kappa_prior, zeta_1_prior, zeta_ratio_prior and recovery_rates
# (drawn by the estimators behind priors_default; those priors are unchanged in v19.0);
# the two WASH figures (est_WASH_coverage(), last run by the 2026-12-03 data refresh);
# mobility_flight_data_config and mobility_network_config (the observed fused
# origin-destination matrix, unchanged since 2026-09-29); vaccination_example_ZMB
# (plot_vaccination_data() cannot draw the example from the combined GTFCC + WHO
# record, which has no shipment column; the committed figure was checked against that
# record).
#
# The two figures of the calibration chapter (sections likelihood and forecast_cv) read
# calibration outputs that are not part of the public release, from an output/ folder
# next to the repos: the stored draws of the national calibration of Mozambique of
# 30 November 2026 (output/production/v2026-11.30/national/MOZ) and the predictions of
# the national forecast cross-validation (output/validation/forecast_cv/fcv_prod6).
# Each section is skipped, with a message, when its folder is absent.

suppressPackageStartupMessages({
     library(MOSAIC)
     library(ggplot2)
})

stopifnot(packageVersion("MOSAIC") == "2.0.0")
if (basename(getwd()) != "MOSAIC-docs" ||
    !dir.exists(file.path("..", "MOSAIC-pkg")) || !dir.exists(file.path("..", "MOSAIC-data"))) {
     stop("Run from the MOSAIC-docs root, next to MOSAIC-pkg and MOSAIC-data.")
}
MOSAIC::set_root_directory(normalizePath(".."))
PATHS <- MOSAIC::get_paths()
FIG <- normalizePath("figures")
stopifnot(normalizePath(PATHS$DOCS_FIGURES) == FIG)

config <- MOSAIC::config_default
priors <- MOSAIC::priors_default
stopifnot(config$metadata$version == "8.0", priors$metadata$version == "19.0")

args <- commandArgs(trailingOnly = TRUE)
run <- function(section) length(args) == 0 || section %in% args
fig <- function(name) file.path(FIG, name)
written <- character(0)
save_plot <- function(p, name, width, height, dpi = 300) {
     ggplot2::ggsave(fig(name), p, width = width, height = height, dpi = dpi, bg = "white")
     written <<- c(written, name)
}

# The producers run into a temporary folder; keep() copies the figures a chapter uses.
TMP <- file.path(tempdir(), "mosaic_docs_figures")
dir.create(TMP, showWarnings = FALSE)
P_TMP <- PATHS
P_TMP$DOCS_FIGURES <- TMP
P_TMP$DOCS_TABLES <- TMP
keep <- function(...) {
     for (f in c(...)) {
          stopifnot(file.exists(file.path(TMP, f)))
          file.copy(file.path(TMP, f), fig(f), overwrite = TRUE)
          written <<- c(written, f)
     }
}

# Several producers mark the present with lubridate::today() or Sys.Date(). Each
# figure is pinned instead to the end of the observed data it shows, so that it does
# not depend on the day the script is run.
pin_today <- function(date, code) {
     testthat::with_mocked_bindings(code, today = function(tzone = "") date, .package = "lubridate")
}
pin_sys_date <- function(fn, date) {
     env <- new.env(parent = environment(fn))
     env$Sys.Date <- function() date
     environment(fn) <- env
     fn
}

# Ends of the observed data, read from the inputs themselves.
era5_files <- sort(list.files(file.path(PATHS$OPEN_METEO_REPO, "data", "historical", "MOZ"),
                              pattern = "[.]parquet$", full.names = TRUE))
era5_last <- arrow::read_parquet(utils::tail(era5_files, 1), col_select = c("year", "doy"))
# The ENSO series the shipped suitability fit (psi E) used: the published
# processed/enso/enso_weekly.csv with the Nino anchors of 1 November 2026, which
# came from the Bureau of Meteorology's relative indices (about 1 degC below NOAA's),
# replaced by NMME anchors. It differs from the published file in 28 weekly values,
# 2026-09-28 to 2026-11-30.
ENSO_E <- file.path(dirname(PATHS$DATA_ENSO), "psi_provenance", "v1.9.0_E", "enso_E")
stopifnot(file.exists(file.path(ENSO_E, "enso_weekly.csv")))
enso <- utils::read.csv(file.path(ENSO_E, "enso_weekly.csv"))
psi_cfg <- jsonlite::fromJSON(file.path(PATHS$MODEL_INPUT, "psi_suitability_config.json"))
vax <- utils::read.csv(file.path(PATHS$MODEL_INPUT, "data_vaccinations_GTFCC_WHO_redistributed.csv"))
DATA_END <- list(
     # the weekly climate series is ERA5 reanalysis to this date, MRI-AGCM3 projections after it
     era5  = max(as.Date(paste(era5_last$year, era5_last$doy), "%Y %j")),
     # last observed (not forecast) Nino 3.4 week
     enso  = max(as.Date(enso$date_start[enso$variable == "ENSO34" & enso$data_source != "forecast"])),
     # end of the suitability model's fitting window
     psi   = as.Date(psi_cfg$fit_date_stop),
     # end of the redistributed dose record
     doses = max(as.Date(vax$date))
)
str(DATA_END)


# --- MOSAIC-pkg plot_*() functions -------------------------------------------------
if (run("map")) {
     plot_africa_map(P_TMP)
     keep("africa_map.png")
}
if (run("seasonal")) {
     set.seed(1); plot_seasonal_transmission_example(P_TMP, "MOZ")
     set.seed(1); plot_seasonal_clustering(P_TMP, use_cases = FALSE, clustering_method = "ward.D2", k = 4)
     set.seed(1); plot_seasonal_transmission(P_TMP)
     keep("seasonal_transmission_example_MOZ.png", "seasonal_precip_ward.D2_cluster.png",
          "seasonal_transmission_all.png")
}
if (run("climate")) {
     pin_today(DATA_END$era5, plot_climate_data(P_TMP, "MOZ"))
     P_ENSO <- P_TMP
     P_ENSO$DATA_ENSO <- ENSO_E
     pin_today(DATA_END$enso, plot_ENSO_data(P_ENSO, "weekly"))
     keep("climate_data_MOZ_weekly.png", "climate_data_ENSO_weekly.png")
}
if (run("suitability")) {
     plot_suitability_and_cases(P_TMP, "MOZ")
     pin_sys_date(plot_suitability_by_country, DATA_END$psi)(P_TMP)
     keep("suitability_cases_MOZ.png", "suitability_by_country.png")
}
if (run("vaccination")) {
     # The shipped nu_1_jt and nu_2_jt come from the combined GTFCC + WHO record.
     plot_vaccination_data(P_TMP, data_source = "BOTH")
     pin_sys_date(plot_vaccination_maps, DATA_END$doses)(P_TMP, data_source = "BOTH")
     plot_vaccine_effectiveness(P_TMP)
     pdftools::pdf_convert(file.path(TMP, "vaccine_all_combined.pdf"), format = "png", dpi = 200,
                           filenames = file.path(TMP, "vaccine_all_combined.png"), verbose = FALSE)
     keep("vaccination_by_country.png", "vaccination_maps.png", "vaccine_all_combined.png")
}
if (run("cfr")) {
     plot_CFR_by_country(P_TMP)
     keep("case_fatality_ratio_and_cases_total_by_country.png", "case_fatality_ratio_beta_distributions.png")
}


# --- symptomatic: est_symptomatic_prop() on temporary copies of its folders --------
if (run("symptomatic")) {
     sym <- file.path(tempdir(), "symptomatic")
     dir.create(sym, showWarnings = FALSE)
     d <- utils::read.csv(file.path(PATHS$DATA_SYMPTOMATIC, "summary_symptomatic_cases.csv"))
     d$source <- sub("Lueng & Matrajt", "Leung & Matrajt", d$source, fixed = TRUE)  # misspelt in the data
     utils::write.csv(d, file.path(sym, "summary_symptomatic_cases.csv"), row.names = FALSE)
     P_SYM <- P_TMP
     P_SYM$DATA_SYMPTOMATIC <- sym
     P_SYM$MODEL_INPUT <- sym
     set.seed(1)
     est_symptomatic_prop(P_SYM)
     refit <- utils::read.csv(file.path(sym, "param_sigma_prop_symptomatic.csv"))
     shipped <- utils::read.csv(file.path(PATHS$MODEL_INPUT, "param_sigma_prop_symptomatic.csv"))
     stopifnot(isTRUE(all.equal(refit, shipped)))  # the figure shows the shipped prior
     keep("proportion_symptomatic.png")
}


# --- mobility: departure and diffusion as configured in config_default -------------
if (run("mobility")) {
     mf <- calc_mobility_flux(config)
     tau_prior <- priors$parameters_location$tau_i$location
     q <- function(p) vapply(mf$location_name, function(l)
          stats::qlnorm(p, tau_prior[[l]]$parameters$meanlog, tau_prior[[l]]$parameters$sdlog), 0)
     stopifnot(isTRUE(all.equal(unname(q(0.5)), unname(mf$tau), tolerance = 1e-6)))  # tau_i = prior median
     # The panels of plot_departure_tau(), redrawn here because its travellers axis has
     # fixed breaks (0 to 5,000) that collide for national populations.
     tau_df <- data.frame(iso3 = mf$location_name, tau = unname(mf$tau), N = unname(mf$N),
                          lo = unname(q(0.025)), hi = unname(q(0.975)))
     stopifnot(max(tau_df$tau * tau_df$N) < 1.5e5)
     th <- theme_minimal() +
          theme(axis.text = element_text(size = 10),
                axis.title.x = element_text(size = 12, margin = margin(t = 15)),
                plot.margin = margin(20, 5, 5, 5))
     pA <- ggplot(tau_df, aes(tau, stats::reorder(iso3, tau))) +
          geom_vline(xintercept = mean(tau_df$tau), linetype = 2, colour = "red") +
          geom_errorbar(aes(xmin = lo, xmax = hi), width = 0, orientation = "y", linewidth = 0.75) +
          geom_point(size = 2.5, shape = 21, fill = "black") +
          labs(x = expression("Daily probability of departure" ~ tau[i]), y = NULL) +
          th
     pB <- ggplot(tau_df, aes(tau * N, stats::reorder(iso3, tau))) +
          geom_col(fill = "dodgerblue") +
          scale_x_sqrt(breaks = c(0, 1e4, 5e4, 1e5), labels = c("0", "10K", "50K", "100K")) +
          labs(x = expression(atop("Expected daily departures", N[i] * tau[i])), y = NULL) +
          th +
          theme(axis.text.y = element_blank(), panel.grid.minor.x = element_blank())
     save_plot(cowplot::plot_grid(pA, pB, rel_widths = c(2, 1), align = "h", axis = "tb", labels = c("A", "B")),
               "mobility_travel_prob_tau_config.png", width = 7, height = 9)
     save_plot(plot_diffusion_pi(mf$pi, mf$location_name, latitude = mf$coords[, "latitude"]),
               "mobility_diffusion_pi_config.png", width = 9, height = 9)
}


theme_doc <- function(base_size = 13) {
     ggplot2::theme_minimal(base_size = base_size) +
          ggplot2::theme(panel.grid.minor = ggplot2::element_blank(),
                         plot.title = ggplot2::element_text(face = "bold", size = base_size + 2),
                         legend.position = "bottom")
}
beta_prior <- function(name) {
     p <- priors$parameters_global[[name]]
     stopifnot(p$distribution == "beta")
     c(a = p$parameters$shape1, b = p$parameters$shape2)
}
beta_curve <- function(name, label) {
     ab <- beta_prior(name)
     x <- seq(0.0005, 0.9995, length.out = 1000)
     data.frame(x = x, y = stats::dbeta(x, ab[["a"]], ab[["b"]]), prior = label)
}


# --- observation_priors: rho, chi_endemic, chi_epidemic ----------------------------
if (run("observation_priors")) {
     rho <- beta_prior("rho")
     ce <- beta_prior("chi_endemic")
     cp <- beta_prior("chi_epidemic")
     pal_chi <- c("Endemic PPV" = "#E08214", "Epidemic PPV" = "#B2182B")
     # Wiens et al. 2025: the two case-definition strata pooled for rho.
     strata <- data.frame(label = c("General diarrhoea", "Severe diarrhoea + cholera"),
                          est = c(0.299, 0.586), lo = c(0.253, 0.399), hi = c(0.351, 0.752))
     # Wiens et al. 2023: suspected-case PPV (median, 95% interval) in all settings and in outbreaks.
     ppv <- data.frame(label = c("All settings", "Outbreaks"), prior = c("Endemic PPV", "Epidemic PPV"),
                       est = c(0.52, 0.78), lo = c(0.24, 0.40), hi = c(0.80, 0.99))

     d_rho <- beta_curve("rho", "rho")
     top <- max(d_rho$y)
     strata$y <- top * c(1.22, 1.42)
     pA <- ggplot(d_rho, aes(x, y)) +
          geom_area(fill = "#2166AC", alpha = 0.2) +
          geom_line(colour = "#2166AC", linewidth = 1.2) +
          geom_segment(data = strata, aes(x = lo, xend = hi, y = y, yend = y), linewidth = 0.8) +
          geom_point(data = strata, aes(x = est, y = y), size = 2.5) +
          geom_text(data = strata, aes(x = lo, y = y, label = label), hjust = 1.06, size = 3.6) +
          annotate("text", x = 0.99, y = top * 0.6, hjust = 1, parse = TRUE, size = 4.6, colour = "#2166AC",
                   label = sprintf("rho %%~%% 'Beta(%.2f, %.2f)'", rho[["a"]], rho[["b"]])) +
          scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.1), expand = c(0.01, 0)) +
          scale_y_continuous(expand = c(0, 0), limits = c(0, top * 1.6)) +
          labs(title = "A", x = "Care-seeking: probability a symptomatic infection is reported as a suspected case",
               y = "Prior density") +
          theme_doc()

     d_chi <- rbind(beta_curve("chi_endemic", "Endemic PPV"), beta_curve("chi_epidemic", "Epidemic PPV"))
     top <- max(d_chi$y)
     ppv$y <- top * c(1.2, 1.4)
     pB <- ggplot(d_chi, aes(x, y, colour = prior)) +
          geom_area(aes(fill = prior), alpha = 0.15, position = "identity", colour = NA) +
          geom_line(linewidth = 1.2) +
          geom_segment(data = ppv, aes(x = lo, xend = hi, y = y, yend = y, colour = prior), linewidth = 0.8) +
          geom_point(data = ppv, aes(x = est, y = y, colour = prior), size = 2.5) +
          geom_text(data = ppv, aes(x = lo, y = y, label = label), hjust = 1.06, size = 3.6, colour = "black") +
          annotate("text", x = 0.01, y = top * 0.95, hjust = 0, parse = TRUE, size = 4.6, colour = pal_chi[[1]],
                   label = sprintf("chi^{end} %%~%% 'Beta(%.2f, %.2f)'", ce[["a"]], ce[["b"]])) +
          annotate("text", x = 0.01, y = top * 0.77, hjust = 0, parse = TRUE, size = 4.6, colour = pal_chi[[2]],
                   label = sprintf("chi^{epi} %%~%% 'Beta(%.2f, %.2f)'", cp[["a"]], cp[["b"]])) +
          scale_colour_manual(values = pal_chi, guide = "none") +
          scale_fill_manual(values = pal_chi, guide = "none") +
          scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.1), expand = c(0.01, 0)) +
          scale_y_continuous(expand = c(0, 0), limits = c(0, top * 1.55)) +
          labs(title = "B", x = "Positive predictive value: probability a suspected case is cholera",
               y = "Prior density") +
          theme_doc()
     save_plot(cowplot::plot_grid(pA, pB, ncol = 1), "case_reporting_priors.png", width = 9, height = 8.5)
}


# --- rho_deaths: the death-detection prior and the meta-analysis behind it ---------
if (run("rho_deaths")) {
     # Study estimates as recorded in MOSAIC-pkg/data-raw/make_priors_default.R.
     st <- data.frame(study = c("Routh et al. 2017 (Tanzania)", "Shikanga et al. 2009 (Kenya)",
                                "Bwire et al. 2013 (Uganda)"),
                      est = c(0.475, 0.342, 0.500), lo = c(0.376, 0.231, 0.330), hi = c(0.576, 0.452, 0.950))
     # DerSimonian-Laird random effects on the logit scale; standard errors from the
     # logit-scale width of each 95% interval; prediction interval on t with k - 1 df.
     k <- nrow(st)
     y <- stats::qlogis(st$est)
     se <- (stats::qlogis(st$hi) - stats::qlogis(st$lo)) / (2 * stats::qnorm(0.975))
     w <- 1 / se^2
     Q <- sum(w * (y - sum(w * y) / sum(w))^2)
     tau2 <- max(0, (Q - (k - 1)) / (sum(w) - sum(w^2) / sum(w)))
     I2 <- max(0, (Q - (k - 1)) / Q)
     wr <- 1 / (se^2 + tau2)
     mu <- sum(wr * y) / sum(wr)
     se_mu <- sqrt(1 / sum(wr))
     pooled <- stats::plogis(mu + c(0, -1, 1) * stats::qnorm(0.975) * se_mu)
     pi95 <- stats::plogis(mu + c(-1, 1) * stats::qt(0.975, k - 1) * sqrt(tau2 + se_mu^2))
     # The values the prior records: mean 0.419, CI [0.320, 0.525], PI [0.162, 0.728], tau2 0.046, I2 32%.
     stopifnot(abs(pooled - c(0.419, 0.320, 0.525)) < 6e-4, abs(pi95 - c(0.162, 0.728)) < 1e-3,
               abs(tau2 - 0.046) < 6e-4, round(100 * I2) == 32)

     inf <- beta_prior("rho_deaths")
     stopifnot(isTRUE(all.equal(unname(inf), c(36.95, 51.02))), abs(config$rho_deaths - 0.42) < 1e-9)
     x <- seq(0.001, 0.999, length.out = 1000)
     dens <- rbind(data.frame(x = x, y = stats::dbeta(x, inf[["a"]], inf[["b"]]), variant = "Informative"),
                   data.frame(x = x, y = stats::dbeta(x, 6.30, 8.52), variant = "Wider"))
     pal <- c(Informative = "#762A83", Wider = "#2166AC")
     top <- max(dens$y)
     pA <- ggplot(dens, aes(x, y, colour = variant, linetype = variant)) +
          geom_area(data = dens[dens$variant == "Informative", ], fill = pal[["Informative"]], alpha = 0.15,
                    colour = NA) +
          geom_line(linewidth = 1.3) +
          annotate("text", x = 0.6, y = top * 0.9, hjust = 0, size = 4, colour = pal[["Informative"]],
                   label = sprintf("Informative: Beta(%.2f, %.2f)\nmean %.2f, the value it is pinned at",
                                   inf[["a"]], inf[["b"]], config$rho_deaths)) +
          annotate("text", x = 0.6, y = top * 0.55, hjust = 0, size = 4, colour = pal[["Wider"]],
                   label = "Wider variant: Beta(6.30, 8.52)\nbetween-study heterogeneity") +
          scale_colour_manual(values = pal, guide = "none") +
          scale_linetype_manual(values = c(Informative = "solid", Wider = "dashed"), guide = "none") +
          scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.1), expand = c(0.01, 0)) +
          scale_y_continuous(expand = c(0, 0)) +
          labs(title = "A", x = NULL, y = "Prior density") +
          theme_doc()

     fp <- rbind(data.frame(label = st$study, est = st$est, lo = st$lo, hi = st$hi, row = 5:3, kind = "study"),
                 data.frame(label = "Pooled (random effects)", est = pooled[1], lo = pooled[2], hi = pooled[3],
                            row = 2, kind = "pooled"),
                 data.frame(label = "95% prediction interval", est = NA, lo = pi95[1], hi = pi95[2],
                            row = 1, kind = "pi"))
     fp$text <- ifelse(is.na(fp$est), sprintf("[%.3f, %.3f]", fp$lo, fp$hi),
                       sprintf("%.3f [%.3f, %.3f]", fp$est, fp$lo, fp$hi))
     kind_col <- c(study = "black", pooled = "black", pi = pal[["Wider"]])
     pB <- ggplot(fp, aes(y = row, colour = kind)) +
          geom_segment(aes(x = lo, xend = hi, yend = row, linetype = kind), linewidth = 1.1) +
          geom_point(data = fp[!is.na(fp$est), ], aes(x = est, shape = kind), size = 3.2) +
          geom_text(aes(x = 0, label = label), hjust = 0, vjust = -1.0, size = 3.7) +
          geom_text(aes(x = 1, label = text), hjust = 1, vjust = -1.0, size = 3.5) +
          scale_colour_manual(values = kind_col, guide = "none") +
          scale_linetype_manual(values = c(study = "solid", pooled = "solid", pi = "dashed"), guide = "none") +
          scale_shape_manual(values = c(study = 16, pooled = 18), guide = "none") +
          scale_x_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.1), expand = c(0.01, 0)) +
          scale_y_continuous(limits = c(0.6, 5.6), breaks = NULL) +
          labs(title = "B", x = expression("Death-detection probability" ~ rho[deaths]), y = NULL,
               caption = sprintf("DerSimonian-Laird random effects on the logit scale, k = %d: τ² = %.3f, I² = %.0f%%",
                                 k, tau2, 100 * I2)) +
          theme_doc() +
          theme(panel.grid.major.y = element_blank())
     save_plot(cowplot::plot_grid(pA, pB, ncol = 1, rel_heights = c(1, 1), align = "v", axis = "lr"),
               "rho_deaths_prior.png", width = 8, height = 8.5)
}


# --- immune_decay: waning of natural immunity, epsilon ------------------------------
if (run("immune_decay")) {
     ep <- priors$parameters_global$epsilon
     stopifnot(ep$distribution == "lognormal")
     m <- ep$parameters$mean
     s <- ep$parameters$sd
     sdlog <- sqrt(log(1 + (s / m)^2))
     meanlog <- log(m) - sdlog^2 / 2
     eps <- c(lo = stats::qlnorm(0.025, meanlog, sdlog), mean = m, hi = stats::qlnorm(0.975, meanlog, sdlog))
     col <- c(lo = "#6A51A3", mean = "black", hi = "#C8900A")
     yrs <- seq(0, 15, length.out = 600)
     immune <- function(e) data.frame(t = yrs, y = 0.99 * (1 - e)^(yrs * 365))  # 0.99 (1 - epsilon)^t, t in days
     band <- data.frame(t = yrs, ymin = immune(eps[["hi"]])$y, ymax = immune(eps[["lo"]])$y)
     # Table immunity-sources of the model description: day, estimate, 95% interval.
     src <- c("Assumption", "Ali et al. (2011)", "Clemens et al. (1991)")
     pts <- data.frame(t = c(90, 30 * 36, 30 * 42) / 365, est = c(0.95, 0.65, 0.61),
                       lo = c(NA, 0.37, 0.21), hi = c(NA, 0.81, 0.81), source = factor(src, levels = src))
     src_col <- stats::setNames(c("black", "#E4572E", "#17877C"), src)
     src_fill <- stats::setNames(c("white", "#E4572E", "#17877C"), src)
     sci <- function(e) sub("e-0?", " %*% 10^-", formatC(e, format = "e", digits = 1))
     pA <- ggplot() +
          geom_ribbon(data = band, aes(t, ymin = ymin, ymax = ymax), fill = "grey92") +
          geom_line(data = immune(eps[["lo"]]), aes(t, y), colour = col[["lo"]], linetype = "dashed", linewidth = 0.8) +
          geom_line(data = immune(eps[["hi"]]), aes(t, y), colour = col[["hi"]], linetype = "dashed", linewidth = 0.8) +
          geom_line(data = immune(eps[["mean"]]), aes(t, y), colour = col[["mean"]], linewidth = 1.3) +
          geom_segment(data = pts[!is.na(pts$lo), ], aes(x = t, xend = t, y = lo, yend = hi, colour = source),
                       linewidth = 1.2) +
          geom_point(data = pts, aes(t, est, fill = source), shape = 21, colour = "black", size = 3.5) +
          scale_colour_manual(values = src_col, guide = "none") +
          scale_fill_manual(values = src_fill, name = NULL) +
          annotate("text", x = 10.3, y = c(0.44, 0.38, 0.32), hjust = 0, size = 4.3, parse = TRUE,
                   colour = col[c("lo", "mean", "hi")],
                   label = sprintf("epsilon == %s", sci(eps[c("lo", "mean", "hi")]))) +
          scale_x_continuous(breaks = 0:15, limits = c(0, 15), expand = c(0.01, 0)) +
          scale_y_continuous(limits = c(0, 1), expand = c(0.01, 0)) +
          labs(title = "A", x = "Years after infection", y = "Proportion immune") +
          theme_doc() +
          theme(legend.position = "inside", legend.position.inside = c(0.66, 0.99),
                legend.justification = c(0, 1))
     xe <- seq(1e-6, 1.2e-3, length.out = 800)
     pB <- ggplot(data.frame(x = xe * 1e4, y = stats::dlnorm(xe, meanlog, sdlog)), aes(x, y)) +
          geom_area(fill = "grey92") +
          geom_line(colour = "grey35", linewidth = 1) +
          geom_vline(xintercept = eps[["mean"]] * 1e4, colour = col[["mean"]], linewidth = 1) +
          geom_vline(xintercept = eps[c("lo", "hi")] * 1e4, colour = col[c("lo", "hi")], linetype = "dashed") +
          scale_x_continuous(breaks = seq(0, 12, 2)) +
          scale_y_continuous(expand = c(0, 0)) +
          labs(title = "B", x = expression(epsilon ~ (10^-4 ~ day^-1)), y = "Prior density") +
          theme_doc()
     save_plot(cowplot::plot_grid(pA, pB, nrow = 1, rel_widths = c(2.1, 1), align = "h", axis = "bt"),
               "immune_decay.png", width = 11, height = 5.5)
}


# --- generation_time: route generation-interval kernels at the default parameters ---
if (run("generation_time")) {
     # The engine's route kernels (the internals behind calc_Reff()) at config_default.
     kern <- MOSAIC:::.mosaic_reff_config_kernel(config)
     fast <- MOSAIC:::.mosaic_reff_kernel_pmf(kern, 1 / config$decay_days_short)
     slow <- MOSAIC:::.mosaic_reff_kernel_pmf(kern, 1 / config$decay_days_long)
     lab <- c(sprintf("Human-to-human (mean %.1f d)", fast$mean_hum),
              sprintf("Environmental, fast decay 1/%g d (mean %.0f d)", config$decay_days_short, fast$mean_env),
              sprintf("Environmental, slow decay 1/%g d (mean %.0f d)", config$decay_days_long, slow$mean_env))
     pmf <- function(v) data.frame(lag = seq_along(v), p = v / sum(v))  # lag k = day k, as in the package
     k <- rbind(cbind(pmf(fast$hum), route = lab[1]), cbind(pmf(fast$env), route = lab[2]),
                cbind(pmf(slow$env), route = lab[3]))
     k <- k[k$lag <= 400, ]
     k$route <- factor(k$route, levels = lab)
     means <- data.frame(route = factor(lab, levels = lab), m = c(fast$mean_hum, fast$mean_env, slow$mean_env))
     pal <- stats::setNames(c("#E8743B", "#0F9D8A", "#2F6FD0"), lab)
     p <- ggplot(k, aes(lag, p, colour = route)) +
          geom_vline(data = means, aes(xintercept = m, colour = route), linetype = "dashed", show.legend = FALSE) +
          geom_line(linewidth = 1) +
          scale_colour_manual(values = pal, name = NULL) +
          scale_y_sqrt() +
          labs(x = "Generation interval (days from infector's infection to infectee's infection)",
               y = "Daily probability (square-root scale)") +
          theme_doc() +
          theme(legend.position = "top", legend.direction = "vertical")
     save_plot(p, "generation_time_routes.png", width = 9, height = 5.5, dpi = 200)
     message(sprintf("generation time means: human %.2f d, environmental %.1f d (fast), %.1f d (slow)",
                     fast$mean_hum, fast$mean_env, slow$mean_env))
}


# --- likelihood: sorted log-likelihood of a national calibration (Mozambique) --------
OUT <- file.path("..", "output")
if (run("likelihood")) {
     dir_run <- file.path(OUT, "production", "v2026-11.30", "national", "MOZ")
     if (!dir.exists(dir_run)) {
          message("likelihood: ", dir_run, " not found; skipped")
     } else {
          sm <- jsonlite::fromJSON(file.path(dir_run, "3_results", "summary.json"))
          s <- arrow::read_parquet(file.path(dir_run, "2_calibration", "samples.parquet"),
                                   col_select = c("sim", "likelihood", "is_best_subset"))
          s <- s[is.finite(s$likelihood), ]
          s <- s[order(-s$likelihood, s$sim), ]          # best first, ties by simulation id
          s$rank <- seq_len(nrow(s))
          ll_max <- s$likelihood[1]
          q <- sum(s$is_best_subset)
          stopifnot(q == sm$ensemble_members, all(s$is_best_subset[seq_len(q)]))
          n_zoom <- 1500
          col_member <- unname(MOSAIC::mosaic_colors("cases"))
          col_other <- "#7D8288"
          ink <- "#1F2328"
          pA <- ggplot(s, aes(rank, likelihood)) +
               geom_line(colour = col_other, linewidth = 0.7) +
               scale_x_continuous(labels = scales::label_comma(), expand = expansion(mult = 0.01)) +
               scale_y_continuous(labels = scales::label_comma()) +
               labs(x = "Valid draws, ranked from best to worst", y = "Log-likelihood") +
               theme_doc(11)
          z <- s[s$rank <= n_zoom, ]
          z$d <- z$likelihood - ll_max
          z$member <- z$rank <= q
          pB <- ggplot(z, aes(rank, d)) +
               geom_hline(yintercept = -1 / sm$eta, linetype = "dashed", colour = ink, linewidth = 0.4) +
               geom_vline(xintercept = q + 0.5, linetype = "dotted", colour = ink, linewidth = 0.4) +
               geom_point(aes(colour = member), size = 0.8, show.legend = FALSE) +
               scale_colour_manual(values = c(`TRUE` = col_member, `FALSE` = col_other)) +
               annotate("text", x = q - 12, y = min(z$d), hjust = 1, vjust = 0, size = 3.4, colour = ink,
                        label = sprintf("best-fit ensemble:\nthe best %d draws", q)) +
               annotate("text", x = n_zoom, y = -1 / sm$eta, hjust = 1, vjust = -0.5, size = 3.4,
                        colour = ink, parse = TRUE,
                        label = sprintf("1/eta == %.0f*': coarsened weight '*e^-1*' of the best draw'",
                                        1 / sm$eta)) +
               scale_x_continuous(labels = scales::label_comma(), expand = expansion(mult = 0.01)) +
               scale_y_continuous(labels = scales::label_comma()) +
               labs(x = "Valid draws, ranked from best to worst",
                    y = "Log-likelihood relative to the best draw") +
               theme_doc(11)
          save_plot(cowplot::plot_grid(pA, pB, ncol = 1, labels = c("A", "B"), align = "v"),
                    "calibration_likelihood_MOZ.png", width = 8, height = 8, dpi = 200)
          message(sprintf("likelihood: %d valid draws, best %.2f, %d members (cut %.1f below the best), 1/eta = %.0f",
                          nrow(s), ll_max, q, ll_max - s$likelihood[q], 1 / sm$eta))
     }
}


# --- forecast_cv: rolling-origin forecasts of reported cases in Mozambique ----------
if (run("forecast_cv")) {
     dir_cv <- file.path(OUT, "validation", "forecast_cv", "fcv_prod6", "per_unit")
     if (!dir.exists(dir_cv)) {
          message("forecast_cv: ", dir_cv, " not found; skipped")
     } else {
          x_range <- as.Date(c("2023-09-01", "2026-10-01"))
          g <- MOSAIC::plot_forecast_cv_grid(predictions = dir_cv, metric = "cases",
                                             model = "ensemble", isos = "MOZ", x_range = x_range,
                                             dir_output = NULL, verbose = FALSE)
          g <- g + patchwork::plot_annotation(title = NULL, subtitle = NULL, caption = NULL)
          g <- g & labs(title = NULL, y = "Reported cases per day") &
               scale_x_date(limits = x_range, date_breaks = "6 months", date_labels = "%b %Y",
                            expand = expansion(mult = 0.01)) &
               scale_shape_manual(values = c("IS (train)" = 16, "gap" = 4, "OOS (validation)" = 21),
                                  labels = c("Calibration data", "Embargo", "Held out"),
                                  drop = FALSE, name = NULL) &
               theme(legend.position = "bottom", axis.text = element_text(size = 7),
                     axis.title.y = element_text(size = 9))
          save_plot(g, "forecast_cv_MOZ.png", width = 6.5, height = 10, dpi = 200)
     }
}


# --- tidy: the site shows figures at page width; cap very wide PNGs at 3000 px ------
if (length(written) && nzchar(Sys.which("sips"))) {
     for (f in unique(written)) {
          out <- system2("sips", c("-g", "pixelWidth", shQuote(fig(f))), stdout = TRUE)
          w <- as.integer(sub(".*pixelWidth: *", "", grep("pixelWidth", out, value = TRUE)))
          if (length(w) == 1 && w > 3000) system2("sips", c("--resampleWidth", "3000", shQuote(fig(f))), stdout = FALSE)
     }
}
cat("Wrote:", sort(unique(written)), sep = "\n  ")
