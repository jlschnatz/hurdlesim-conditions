download_osf <- function(id, path, md5) {
  if (!file.exists(path)) {
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
    file <- osfr::osf_retrieve_file(id)
    osfr::osf_download(file, path = dirname(path), conflicts = "skip")
  }
  stopifnot(unname(tools::md5sum(path)) == md5)
  path
}

ltri <- function(x) x[lower.tri(x)]

selected_edges <- function(x, type = c("ggm_modselect", "bggm_p50")) {
  type <- match.arg(type)
  lt <- x[lower.tri(x)]
  switch(type, "ggm_modselect" = lt != 0, "bggm_p50" = lt > 0.5)
}

selection <- function(x) {
  if (!is.null(x$modSelect_parameters)) {
    selected_edges(x$modSelect_parameters, "ggm_modselect")
  } else {
    selected_edges(x$BGGM_inc_probs, "bggm_p50")
  }
}

network_info <- function(x) {
  selected <- selection(x)
  pcor <- ltri(x$meta$partialcorrelation_matrix)
  tibble::tibble(
    id_network = x$meta$NetworkID,
    id_paper = x$meta$paperID,
    n = x$meta$sample_size,
    p = x$p,
    delta = mean(selected),
    positive_rate = if (any(selected)) mean(pcor[selected] > 0) else NA_real_
  )
}

edge_info <- function(x) {
  selected <- selection(x)
  if (!any(selected)) {
    return(NULL)
  }
  pcor <- x$meta$partialcorrelation_matrix
  abs_pcor <- abs(ltri(pcor)[selected])
  tibble::tibble(
    id_network = x$meta$NetworkID,
    id_paper = x$meta$paperID,
    n = x$meta$sample_size,
    p = x$p,
    delta = mean(selected),
    abs_pcor = abs_pcor,
  )
}
