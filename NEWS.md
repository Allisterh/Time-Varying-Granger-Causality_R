# tvgc 1.1.0

## Changes that affect results

* Bootstrap critical values are now independent of `cores`: each bootstrap replication of each tested variable uses its own seed derived from `seed`. For the same `seed`, critical values are numerically different from version 1.0.0. The Wald statistics are unchanged.
* The random number generator state of the caller is restored on exit.

## New

* Input validation with explicit error messages (non-numeric or date columns, missing values, fewer than two columns, constant or collinear series, invalid `p`, `d`, `window`, `sizecontrol`, `boot`, `cores`, `hc_type`).
* The result has class `"tvgc"` with `print()` and `summary()` methods; printing no longer happens inside `tvgc()`.
* New argument `verbose`.
* `tvgc_plot()`: the x axis is labelled "Observation" when no dates are given; smaller title.

## Documentation

* References corrected: the Stata implementation is Baum, Hurn, Lindsay and Otero (2022). The earlier citation of Otero and Smith (2021) is removed.
* Documented `Nt = T - window - p - d + 1`, the limits of `sizecontrol`, and that `exogen` and `season` are not supported.
* `citation.cff` and README use DOI 10.5281/zenodo.20517146.
* Example script reads `money-income-data.rds` from the working directory.
