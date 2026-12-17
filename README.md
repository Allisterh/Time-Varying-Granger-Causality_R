# tvgc: Time-Varying Granger Causality Test in R

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.20517146.svg)](https://doi.org/10.5281/zenodo.20517146)

`tvgc()` tests whether one or more variables Granger-cause a dependent variable and whether that causal relationship changes over time. It implements the time-varying Granger causality test of Shi, Hurn & Phillips (2020) with a lag-augmented VAR (Toda & Yamamoto, 1995; Dolado & Lütkepohl, 1996), so it is valid whether the series are stationary, integrated or cointegrated, as long as the maximum order of integration `d` is correctly specified.

The function follows the structure of the Stata command `tvgc` described in Baum, Hurn, Lindsay & Otero (2022). Bootstrap critical values are generated in R, so they are not numerically identical to those of Stata or Matlab; the Wald statistics, which are deterministic, can be compared directly.

## References

- Shi, S., Hurn, S. & Phillips, P. C. B. (2020). Causal change detection in possibly integrated systems: revisiting the money-income relationship. *Journal of Financial Econometrics*, 18(1), 158–180. <https://doi.org/10.1093/jjfinec/nbz004>
- Baum, C. F., Hurn, S., Lindsay, K. & Otero, J. (2022). Testing for time-varying Granger causality. *The Stata Journal*, 22(2), 355–378. <https://doi.org/10.1177/1536867X221106403>
- Toda, H. Y. & Yamamoto, T. (1995). Statistical inference in vector autoregressions with possibly integrated processes. *Journal of Econometrics*, 66(1–2), 225–250. <https://doi.org/10.1016/0304-4076(94)01616-8>
- Dolado, J. J. & Lütkepohl, H. (1996). Making Wald tests work for cointegrated VAR systems. *Econometric Reviews*, 15(4), 369–386. <https://doi.org/10.1080/07474939608800362>

## What the function does

For each tested variable, `tvgc()` computes a Wald statistic for the joint exclusion of the first `p` lags of that variable from the equation of the dependent variable, in a VAR with `p + d` lags (the `d` extra lags are unrestricted). The statistic is computed over sub-samples and summarised under three window schemes:

| Scheme | Name in results | Description |
|---|---|---|
| Forward expanding | `FE` | Fixed start, end grows from the minimum window to the sample end. |
| Rolling | `RO` (plots: `RW`) | Fixed window of width `window` moves through the sample. |
| Recursive evolving | `RE` | For each end point, the maximum statistic over all admissible start points. |

For each scheme the maximum Wald statistic is compared with bootstrap critical values (90%, 95% and 99%). The bootstrap imposes the null on a restricted VAR, resamples residuals jointly across equations (rows), and computes the maximum Wald statistic over a sub-sample of `sizecontrol + 6 * sizecontrol − 1` regression observations, using rolling windows of `6 * sizecontrol` observations.

`window` counts regression observations, that is, the observations that remain after the first `p + d`, which serve only as lags. With `T` observations, the first-stage matrix of Wald statistics has `Nt = T − window − p − d + 1` rows and columns.

## Interpreting the critical values

The critical values control the size of the test over a period of `sizecontrol` observations (for example, 12 for one year of monthly data, and 60 for five years), as in Shi, Hurn & Phillips (2020) and in the Stata command. They are not critical values for the whole sample: over a long sample, the probability that the rolling (`RO`) or recursive (`RE`) statistic exceeds the critical value at least once is larger than the nominal level, even when the null holds. A rejection by `RO` or `RE` is therefore best read as evidence of an episode of Granger causality, and the dates at which the statistic exceeds the critical value locate that episode.

The bootstrap window, `6 * sizecontrol`, equals `window` only when `window = 6 * sizecontrol`.

## Differences from the Stata command

From a reading of the source code of the Stata command (not from running it), these are the differences that can move results:

- `window` in Stata includes the `p + d` initial observations; `window = w` in `tvgc()` corresponds to `window(w + p + d)` in Stata.
- Stata resamples the residuals of each equation with independent indices; `tvgc()` resamples whole rows.
- Stata fixes `p = 2` and `d = 1` in the bootstrap statistics and omits the trend from the bootstrap; `tvgc()` uses the values requested.
- Stata's `robust` option is equivalent to `hc_type = "HC0"`; the default here is `"HC3"`.
- Bootstrap critical values differ numerically because the random number generators differ.

## Installation

The function is a single script. Source it directly:

```r
source("tvgc.R")
```

Required: base R. Suggested: `ggplot2` (for `tvgc_plot()`); `parallel` is used when `cores > 1`. Parallel computation uses forking (`parallel::mclapply`) and is not available on Windows, where `cores` must be 1.

## Input data

`data` is a numeric matrix or data frame with at least two columns:

- Column 1 is the dependent variable.
- Columns 2 to K are the variables whose Granger-causal role is tested.
- No date column is allowed, and no missing or non-finite values. Dates are passed separately to `tvgc_plot()`.

The function stops with an informative error if the data contain non-numeric columns, missing values, constant or perfectly collinear series, or if the arguments are inconsistent (see Arguments).

## Usage

```r
source("tvgc.R")

dat <- readRDS("money-income-data.rds")
dates <- dat$date
x <- as.matrix(dat[, c("li", "lm1", "lp", "r")])   # column 1 = dependent variable

res <- tvgc(x, p = 2, d = 1, trend = TRUE, window = 72,
            sizecontrol = 60, boot = 499, seed = 123, robust = TRUE)

res            # prints statistics and critical values
summary(res)   # data frame: statistic, cv90, cv95, cv99 and rejection level
```

`example_money_income.R` reproduces this example with the monthly money–income data set included in the repository.

## Plotting

```r
plots <- tvgc_plot(res, dates = dates, pct = 95)
plots$lm1_RE      # recursive evolving window for lm1
```

`tvgc_plot()` returns a list of `ggplot2` objects named `<variable>_FE`, `<variable>_RW` and `<variable>_RE`. Here `RW` is the rolling scheme, stored as `RO` in `res$mats`. Arguments: `pct` (90, 95 or 99), `dates` (vector with one date per observation; if `NULL` the x axis is the observation index), `vars` (subset of tested variables).

## Arguments of `tvgc()`

| Argument | Default | Meaning |
|---|---|---|
| `data` | | Numeric matrix or data frame (see above). |
| `p` | `2` | VAR lag order; only these lags are tested. |
| `d` | `1` | Maximum order of integration (extra unrestricted lags). `d = 0` for stationary systems. |
| `window` | `floor(0.2 * nrow(data))` | Minimum window width in regression observations. Must exceed the number of regressors per equation, `K * (p + d) + 1 + trend`. |
| `boot` | `199` | Bootstrap replications. Values below 20 are raised to 20 with a warning. Use 499 or more for reporting. |
| `seed` | `123` | Integer seed, or `NULL` to use the current random number generator state. |
| `sizecontrol` | `12` | Period, in observations, over which the critical values control the size of the test; the bootstrap window width is `6 * sizecontrol`. Must satisfy `7 * sizecontrol <= T − 2 * (p + d) + 1` and be at least `ceiling((K * (p + d) + 1 + trend + p + d) / 6)`. |
| `trend` | `FALSE` | Include a linear trend. |
| `robust` | `FALSE` | Heteroskedasticity-consistent Wald statistics. |
| `hc_type` | `"HC3"` | One of `"HC0"`, `"HC1"`, `"HC2"`, `"HC3"` (used when `robust = TRUE`). |
| `cores` | `1` | Number of cores for the bootstrap (not available on Windows). |
| `verbose` | `TRUE` | Show progress messages and bars. |

The model does not include exogenous regressors (`exogen`) or seasonal dummies (`season`); the only deterministic terms are the constant and, optionally, a linear trend.

## Output

`tvgc()` returns an object of class `"tvgc"` (a list) with:

- `stats`: matrix of maximum Wald statistics (tested variables × `FE`, `RO`, `RE`).
- `cv90`, `cv95`, `cv99`: matrices of bootstrap critical values.
- `mats`: for each tested variable, the sequences of Wald statistics for each scheme (`FE`, `RO`, `RE`), used by `tvgc_plot()`.
- `p`, `d`, `window`, `boot`, `sizecontrol`, `lag_start`, `trend`, `robust`, `hc_type`: the settings used.

`print()` and `summary()` methods are available. A rejection at level α is declared when the maximum statistic exceeds the corresponding critical value.

## Reproducibility

A separate seed is derived from `seed` for every bootstrap replication of every tested variable. The critical values are therefore exactly reproducible for a given `seed` and do not depend on `cores`. The random number generator state of the calling session is restored when the function returns. Matlab, Stata and R use different generators, so critical values will not match those of other software exactly; conclusions should be stable across seeds when `boot` is large.

## Computation time

The bootstrap is the costly part. With the money–income example (`T = 664`, `window = 72`, `sizecontrol = 60`) and `boot = 49` on one core, the run takes about a minute and a half; `boot = 499` takes roughly ten times longer, so use `cores > 1` where available.

## Citation

Please cite the software through its DOI (see `citation.cff`) and the original methodological papers above.

## Author

Javier Emmanuel Anguiano Pita — SECIHTI – Universidad de Guadalajara (CUCEA / DEEC). ORCID: [0000-0002-3902-534X](https://orcid.org/0000-0002-3902-534X)
