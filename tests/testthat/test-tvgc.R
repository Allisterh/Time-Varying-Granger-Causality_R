make_data <- function(n = 60, seed = 1) {
  set.seed(seed)
  y <- apply(matrix(stats::rnorm(n * 2), n, 2), 2, cumsum)
  colnames(y) <- c("Y", "X")
  y
}

# Independent computation of the Wald statistic of the first window:
# regression observations from p + d + 1 to p + d + window
wald_first <- function(y, p, d, window, robust = FALSE) {
  k <- p + d
  idx <- (k + 1):(k + window)
  Y <- y[idx, 1]
  X <- cbind(1, do.call(cbind, lapply(seq_len(k), function(l) y[idx - l, ])))
  XtXi <- solve(crossprod(X))
  b <- XtXi %*% crossprod(X, Y)
  e <- as.vector(Y - X %*% b)
  V <- if (robust) XtXi %*% crossprod(X * e) %*% XtXi else
    sum(e^2) / length(Y) * XtXi
  r <- 1 + (seq_len(p) - 1) * 2 + 2
  as.numeric(t(b[r]) %*% solve(V[r, r, drop = FALSE]) %*% b[r])
}

fit <- function(y, ...) {
  tvgc(y, p = 1, d = 1, window = 30, sizecontrol = 4, boot = 20, seed = 42,
       verbose = FALSE, ...)
}

test_that("output has the documented structure", {
  y <- make_data()
  res <- fit(y)
  expect_s3_class(res, "tvgc")
  expect_equal(dim(res$stats), c(1L, 3L))
  expect_true(all(res$cv90 <= res$cv95 + 1e-12))
  expect_true(all(res$cv95 <= res$cv99 + 1e-12))
  expect_equal(res$window, 30L)
  expect_equal(res$resample, "equation")
})

test_that("first-window Wald statistic matches an independent computation", {
  y <- make_data()
  expect_equal(fit(y)$mats$X$FE[1], wald_first(y, 1, 1, 30), tolerance = 1e-8)
  expect_equal(fit(y, robust = TRUE)$mats$X$FE[1],
               wald_first(y, 1, 1, 30, robust = TRUE), tolerance = 1e-8)
  res2 <- tvgc(y, p = 2, d = 1, window = 30, sizecontrol = 4, boot = 20,
               seed = 42, verbose = FALSE)
  expect_equal(res2$mats$X$FE[1], wald_first(y, 2, 1, 30), tolerance = 1e-8)
})

test_that("results are reproducible and restore the random number generator", {
  y <- make_data()
  set.seed(99); before <- .Random.seed
  a <- fit(y)
  expect_identical(.Random.seed, before)
  b <- fit(y)
  expect_identical(a$stats, b$stats)
  expect_identical(a$cv95, b$cv95)
})

test_that("critical values do not depend on the number of cores", {
  skip_on_cran()
  skip_on_os("windows")
  y <- make_data()
  expect_equal(fit(y)$cv95, fit(y, cores = 2L)$cv95)
})

test_that("joint resampling runs", {
  y <- make_data()
  res <- fit(y, resample = "joint")
  expect_equal(res$resample, "joint")
})

test_that("input validation gives informative errors", {
  y <- make_data()
  expect_error(tvgc(y[, 1, drop = FALSE]), "at least two columns")
  expect_error(tvgc(y, p = 0), "positive integer")
  expect_error(tvgc(y, verbose = FALSE), "sizecontrol")
  y_na <- y; y_na[5, 2] <- NA
  expect_error(fit(y_na))
})

test_that("print and summary methods work", {
  res <- fit(make_data())
  expect_output(print(res), "Granger causality")
  s <- summary(res)
  expect_s3_class(s, "data.frame")
  expect_equal(nrow(s), 3L)
  expect_true(all(s$reject %in% c("1%", "5%", "10%", "no")))
})

test_that("tvgc_plot returns ggplot objects", {
  skip_if_not_installed("ggplot2")
  res <- fit(make_data())
  pdf(NULL); on.exit(dev.off())
  plots <- tvgc_plot(res)
  expect_type(plots, "list")
  expect_s3_class(plots[[1]], "ggplot")
})

test_that("the money-income data are available", {
  data("moneyincome", package = "tvgc", envir = environment())
  expect_equal(dim(moneyincome), c(664L, 5L))
  expect_s3_class(moneyincome$date, "Date")
})
