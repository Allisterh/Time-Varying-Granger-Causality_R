# =============================================================================
# Example: time-varying Granger causality, money-income data
# Data: monthly U.S. series, 1959-01 to 2014-04 (columns date, li, lm1, lp, r)
# Run from the folder that contains tvgc.R and money-income-data.rds
# =============================================================================

source("tvgc.R")

dat   <- readRDS("money-income-data.rds")
dates <- dat$date
final_data <- as.matrix(dat[, c("li", "lm1", "lp", "r")])   # column 1 = dependent

# Publication settings: boot = 499 (slow on one core; increase `cores` on Linux/macOS)
res <- tvgc(final_data, p = 2, d = 1, trend = TRUE, window = 72,
            sizecontrol = 60, boot = 499, seed = 123, robust = TRUE)

res
summary(res)

plots <- tvgc_plot(res, dates = dates, pct = 95)
plots$lm1_RE
