#' Monthly U.S. money-income data, 1959-01 to 2014-04
#'
#' Monthly U.S. macroeconomic series used in the money-income application of
#' Shi, Hurn and Phillips (2020) and distributed with the Stata command
#' \code{tvgc} (Baum, Hurn, Lindsay and Otero, 2022).
#'
#' @format A data frame with 664 rows and 5 variables:
#' \describe{
#'   \item{date}{First day of the month (\code{Date}).}
#'   \item{li}{Income (dependent variable in the application).}
#'   \item{lm1}{Money, M1.}
#'   \item{lp}{Price level.}
#'   \item{r}{Interest rate.}
#' }
#' The date column must not be passed to \code{\link{tvgc}}; use the other four
#' columns, with \code{li} first, and pass the dates to \code{\link{tvgc_plot}}.
#'
#' @source Data of the money-income application in Shi, Hurn and Phillips
#'   (2020), as distributed with the Stata command \code{tvgc} of Baum, Hurn,
#'   Lindsay and Otero (2022).
#'
#' @references
#' Shi, S., Hurn, S. & Phillips, P. C. B. (2020). Causal change detection in
#' possibly integrated systems: revisiting the money-income relationship.
#' \emph{Journal of Financial Econometrics}, 18(1), 158-180.
#' \doi{10.1093/jjfinec/nbz004}
#'
#' Baum, C. F., Hurn, S., Lindsay, K. & Otero, J. (2022). Testing for
#' time-varying Granger causality. \emph{The Stata Journal}, 22(2), 355-378.
#' \doi{10.1177/1536867X221106403}
#'
#' @examples
#' head(moneyincome)
"moneyincome"
