library(targets)
library(tarchetypes)

tar_option_set(
  packages = c("ggdist", "dplyr", "tibble", "osfr"),
  format = "qs"
)

tar_source()

list(
  tar_file(
    name = huth_file,
    command = download_osf(
      id = "ybqvr",
      path = "data/raw/AggStudyResults.rds",
      md5 = "4427be1845b4d95756bd95a36416daa8"
    )
  ),
  tar_target(data_raw, readRDS(huth_file)),
  tar_target(data_edges, bind_rows(lapply(data_raw, edge_info))),
  tar_target(
    model_loglogreg,
    formula(log(abs_pcor) ~ log(p) + log(delta) + log(n) + (1 | id_paper))
  ),
  tar_target(
    fit,
    lme4::lmer(model_loglogreg, data_edges)
  ),
  tar_target(fit_summary, summarise_fit(fit)),
  tar_target(data_networks, bind_rows(lapply(data_raw, network_info))),
  tar_target(
    design_spec,
    list(
      n = list(probs = c(0.3, 0.5, 0.7, 0.9), step = 100),
      p = list(probs = c(0.25, 0.5, 0.75)),
      delta = list(probs = c(0.25, 0.5, 0.75), step = 0.05),
      positive_rate = list(probs = 0.5, step = 0.01)
    )
  ),
  tar_target(
    design,
    design_values(
      data_networks,
      design_spec,
      benchmark = list(n = c(5000, 10000)),
      a_priori = list(pi0 = c(0.25, 0.5, 0.75))
    )
  ),
  tar_file(design_json, write_json_file(design, "data/out/design.json")),
  tar_target(
    n_ref,
    with(data_networks, paper_quantile(n, 0.5, id_paper))
  ),
  tar_target(
    tau_max,
    with(data_edges, paper_quantile(abs_pcor, 0.999, id_paper))
  ),
  tar_target(
    weight_model,
    c(
      fit_summary,
      list(
        n_networks = length(unique(data_edges$id_network)),
        n_ref = n_ref,
        bound = list(prob = 0.999, quantile = tau_max)
      )
    )
  ),
  tar_file(
    weight_model_json,
    write_json_file(weight_model, "data/out/weight-model.json")
  ),
  tar_file(
    dgm_defaults_csv,
    write_csv_file(dgm_defaults(weight_model, design), "data/out/dgm-defaults.csv")
  )
)
