paper_quantile <- function(x, probs, paper) {
  ok <- !is.na(x)
  x <- x[ok]
  paper <- paper[ok]
  w <- 1 / stats::ave(rep(1, length(x)), paper, FUN = sum)
  unname(ggdist::weighted_quantile(x, probs, weights = w))
}

round_step <- function(x, step) round(round(x / step) * step, 10)

design_values <- function(
  networks,
  spec,
  benchmark = list(),
  a_priori = list()
) {
  empirical <- list()
  levels <- list()
  for (v in names(spec)) {
    s <- spec[[v]]
    values <- paper_quantile(networks[[v]], s$probs, networks$id_paper)
    rounded <- if (is.null(s$step)) values else round_step(values, s$step)
    empirical[[v]] <- c(
      list(probs = I(s$probs), values = I(values)),
      if (!is.null(s$step)) list(step = s$step)
    )
    levels[[v]] <- I(sort(unique(c(rounded, benchmark[[v]]))))
  }
  list(
    levels = c(levels, lapply(a_priori, I)),
    empirical = empirical,
    benchmark = lapply(benchmark, I),
    a_priori = lapply(a_priori, I)
  )
}

summarise_fit <- function(fit, level = 0.95) {
  ci <- confint(fit, method = "profile", level = level, signames = FALSE)
  coefs <- summary(fit)$coefficients
  est <- c(
    coefs[, "Estimate"],
    "sd_(Intercept)|id_paper" = attr(lme4::VarCorr(fit)$id_paper, "stddev")[[
      1
    ]],
    sigma = sigma(fit)
  )
  stopifnot(setequal(names(est), rownames(ci)))
  entry <- function(term, se = NULL) {
    c(
      list(estimate = unname(est[[term]])),
      se = se,
      list(ci_lower = ci[term, 1], ci_upper = ci[term, 2])
    )
  }
  list(
    ci = list(level = level, method = "profile"),
    fixed = lapply(
      c(
        b_0 = "(Intercept)",
        b_p = "log(p)",
        b_delta = "log(delta)",
        b_n = "log(n)"
      ),
      function(term) entry(term, se = coefs[term, "Std. Error"])
    ),
    random = lapply(
      c(sigma_paper = "sd_(Intercept)|id_paper", sigma_edge = "sigma"),
      entry
    ),
    n_edges = nobs(fit),
    n_papers = lme4::ngrps(fit)[["id_paper"]]
  )
}

write_json_file <- function(x, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  jsonlite::write_json(
    x,
    path,
    auto_unbox = TRUE,
    digits = NA,
    pretty = TRUE
  )
  path
}

dgm_defaults <- function(weight_model, design) {
  positive_rate <- as.numeric(design$levels$positive_rate)
  data.frame(
    name = c(
      "b0",
      "b_p",
      "b_delta",
      "b_n",
      "sd",
      "n_ref",
      "tau_max",
      "positive_rate"
    ),
    value = c(
      weight_model$fixed$b_0$estimate,
      weight_model$fixed$b_p$estimate,
      weight_model$fixed$b_delta$estimate,
      weight_model$fixed$b_n$estimate,
      weight_model$random$sigma_edge$estimate,
      weight_model$n_ref,
      weight_model$bound$quantile,
      positive_rate
    )
  )
}

write_csv_file <- function(x, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  utils::write.csv(x, path, row.names = FALSE)
  path
}