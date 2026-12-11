# Empirically Informed Simulation Conditions

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25091055.svg)](https://doi.org/10.5281/zenodo.25091055)

## Goal

Derive the simulation conditions (sample size $N$, number of nodes $p$, network density $\delta$, proportion of positive edges $\pi^+$) and the edge weight model of the data-generating mechanism from the psychological networks reanalysed by Huth et al. (2025).

## Data

The aggregated data by Huth et al. (2025) are available from the Open Science Framework via https://osf.io/n8r9g/files/ybqvr. The targets in this repo downloads the file with [osfr](https://docs.ropensci.org/osfr/) to `data/raw/AggStudyResults.rds` unless the file is already there.

## Reproducibility

The repository uses [rv](https://a2-ai.github.io/rv-docs/) for R package management. Follow the [installation instructions](https://a2-ai.github.io/rv-docs/intro/installation/) if you have not already installed _rv_. After installation run in the terminal

```bash
rv sync
```

to locally download and synchronize the package dependencies. The pipeline is written using the [targets framework](https://books.ropensci.org/targets/). To reproduce the pipeline, run

```bash

R -e "targets::tar_make()"

```

## Outputs

The pipeline writes its results to `data/out/`:

- `design.json`: the simulation design (levels of $N$, $p$, $\delta$, $\pi^+$, $\pi_0$) and the empirical quantiles they are based on
- `weight-model.json`: the fitted edge weight model
- `dgm-defaults.csv`: the default parameters of the data-generating mechanism

## Citation

To cite this repository, use the Zenodo record ([doi:10.5281/zenodo.25091055](https://doi.org/10.5281/zenodo.25091055)) or the metadata in [`CITATION.cff`](CITATION.cff).

## Literature

Huth, K. B. S., Haslbeck, J. M. B., Keetelaar, S., van Holst, R. J., & Marsman, M. (2025). Statistical evidence in psychological networks. _Nature Human Behaviour_, 1–14. https://doi.org/10.1038/s41562-025-02314-2
