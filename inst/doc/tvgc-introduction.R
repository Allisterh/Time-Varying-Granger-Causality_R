## ----setup, include = FALSE---------------------------------------------------
knitr::opts_chunk$set(collapse = TRUE, comment = "#>", fig.width = 7,
                      fig.height = 3.6)

## ----data---------------------------------------------------------------------
set.seed(2026)
n  <- 160
dx <- rnorm(n)
x  <- cumsum(dx)
dy <- rnorm(n)
for (t in 70:120) dy[t] <- 0.8 * dx[t - 1] + rnorm(1)
dat <- cbind(y = cumsum(dy), x = x)

## ----run----------------------------------------------------------------------
library(tvgc)
res <- tvgc(dat, p = 1, d = 1, window = 40, sizecontrol = 12,
            boot = 99, seed = 1, verbose = FALSE)
summary(res)

## ----plots, eval = requireNamespace("ggplot2", quietly = TRUE)----------------
plots <- tvgc_plot(res, pct = 95)
names(plots)

## ----moneyincome--------------------------------------------------------------
y <- as.matrix(moneyincome[, c("li", "lm1", "lp", "r")])  # li = dependent variable
last <- seq(nrow(y) - 179, nrow(y))
res2 <- tvgc(y[last, ], p = 2, d = 1, trend = TRUE, window = 60,
             sizecontrol = 24, boot = 49, seed = 123, robust = TRUE,
             verbose = FALSE)
summary(res2)

## ----application, eval = FALSE------------------------------------------------
# res <- tvgc(y, p = 2, d = 1, trend = TRUE, window = 72, sizecontrol = 60,
#             boot = 499, seed = 123, robust = TRUE, cores = 4)
# summary(res)
# tvgc_plot(res, dates = moneyincome$date, pct = 95)

