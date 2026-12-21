# tvgc 1.1.1

## Changes that affect results

* Bootstrap critical values are now independent of `cores`: each bootstrap replication of each tested variable uses its own seed derived from `seed`. For the same `seed`, critical values are numerically different from version 1.0.0. The Wald statistics are unchanged.
* The random number generator state of the caller is restored on exit.
* Every bootstrap window now has `6 * sizecontrol` regression observations, the same convention as the main stage. The critical values increase, most for small `sizecontrol` and large `p + d`; the Wald statistics are unchanged.
* The bootstrap series are generated recursively from the null VAR(`p`) with the first `p` observations as initial values, as in the original paper. Critical values change.
* Residuals are drawn separately for each equation by default, as in the paper. The new argument `resample = "joint"` draws whole rows jointly.

## New

* New argument `boot_window`: width of the bootstrap windows (default `NULL`, equivalent to `6 * sizecontrol`).
* The default of `hc_type` is `"HC0"` (White sandwich without degrees-of-freedom correction), as in Shi, Phillips and Hurn (2018). Statistics match `sandwich::vcovHC` to eight digits; use `hc_type = "HC3"` for the previous behaviour.
* Faster bootstrap when `robust = FALSE`.
* Input validation with explicit error messages.
* The result has class `"tvgc"` with `print()` and `summary()` methods; printing no longer happens inside `tvgc()`.
* New argument `verbose`.
* `tvgc_plot()`: the x axis is labelled "Observation" when no dates are given.
* New vignette with a simulated example.

## Documentation

* References: the Stata implementation is Baum, Hurn, Lindsay and Otero (2022).
* Documented `Nt = T - window - p - d + 1`, the limits of `sizecontrol`, that `sizecontrol` sets the period over which the size of the test is controlled, that `window` counts regression observations, and that `exogen` and `season` are not supported.
* The software DOI is 10.5281/zenodo.20517146.
