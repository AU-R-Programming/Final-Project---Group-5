#' SPIDER: Sequential Predictor Identification via Dimension-wise Evaluation and Retention
#'
#' Performs a sequential subset search over predictor combinations using
#' dimension-wise expansion and screening. The algorithm evaluates singleton
#' models, retains subsets according to a user-specified quantile threshold,
#' and recursively grows retained subsets up to a maximum dimension.
#'
#' Candidate models are scored using a supplied evaluation function
#' (default: \code{AIC}). Within each dimension, models with criterion values
#' less than or equal to the empirical \code{q}-quantile are retained for
#' further expansion.
#'
#' The implementation currently supports Gaussian linear models only.
#'
#' @param y Numeric response vector of length \code{n}.
#'
#' @param X Numeric predictor matrix with \code{n} rows and \code{p}
#' columns. Each column represents a candidate predictor variable.
#'
#' @param p_max Integer specifying the maximum model dimension to evaluate.
#' Must satisfy
#' \code{1 <= p_max <= ncol(X)}.
#'
#' @param q Numeric retention threshold in the interval \code{(0,1]}.
#' Within each dimension, models with criterion values less than or equal to
#' the empirical \code{q}-quantile are retained.
#'
#' @param m Optional positive integer candidate cap. If the number of
#' generated candidate subsets exceeds \code{m}, a reproducible random sample
#' of size \code{m} is retained before model evaluation. If \code{NULL},
#' no candidate cap is applied.
#'
#' @param family Character string specifying the model family.
#' Only \code{"gaussian"} is currently supported.
#'
#' @param eval_func Model evaluation function used to score fitted models.
#' The function must accept a fitted model object and return a single numeric
#' criterion value. The default is \code{AIC}.
#'
#' @param seed Numeric random seed used for reproducible candidate sampling
#' when \code{m} is active.
#'
#' @param quantile_type Integer quantile algorithm passed directly to
#' \code{\link[stats]{quantile}}.
#'
#' @details
#' The algorithm proceeds as follows:
#'
#' \enumerate{
#' \item Evaluate all singleton predictor models.
#' \item Retain singleton predictors whose criterion values satisfy the
#' dimension-1 threshold.
#' \item Create an initial screening set from retained singleton predictors.
#' \item For dimensions \eqn{d = 2,\ldots,p_{max}}:
#'   \enumerate{
#'     \item Generate children by adding one screened predictor to each
#'     retained parent subset.
#'     \item Sort predictor indices to obtain a canonical representation.
#'     \item Remove duplicate subsets.
#'     \item Optionally apply candidate-cap sampling using \code{m}.
#'     \item Fit and score all remaining candidate models.
#'     \item Retain models at or below the dimension-specific quantile
#'     threshold.
#'   }
#' }
#'
#' Several internal invariants are validated during execution:
#'
#' \itemize{
#' \item Predictor subsets are stored in sorted canonical order.
#' \item Predictor subsets are unique within each dimension.
#' \item Criterion vectors remain aligned with subset matrices.
#' \item Selected-group indices remain valid.
#' \item Retained models satisfy the recorded threshold.
#' }
#'
#' Non-finite criterion values are assigned \code{Inf} and therefore cannot
#' survive retention.
#'
#' @return
#' A list of class \code{"spider"} containing:
#'
#' \describe{
#'   \item{group}{
#'     Candidate-model matrices by dimension.
#'   }
#'
#'   \item{criteria}{
#'     List of criterion values corresponding by row to
#'     \code{group}.
#'   }
#'
#'   \item{selected_group}{
#'     List of retained row indices for each dimension.
#'   }
#'
#'   \item{id_screening}{
#'     Predictor indices retained after singleton screening.
#'   }
#'
#'   \item{threshold}{
#'      The criterion threshold used at each completed dimension.
#'   }
#'
#'   \item{meta}{
#'     Metadata including settings, stopping reason, and
#'     completed search depth.
#'   }
#' }
#'
#' @examples
#' set.seed(123)
#'
#' n <- 100
#' p <- 6
#'
#' X <- matrix(
#'   rnorm(n * p),
#'   nrow = n,
#'   ncol = p
#' )
#'
#' y <- 4 * X[, 1] +
#'      2 * X[, 3] +
#'      rnorm(n)
#'
#' fit <- spider(
#'   y = y,
#'   X = X,
#'   p_max = 3,
#'   q = 0.50,
#'   m = NULL,
#'   seed = 6210
#' )
#'
#' fit$meta
#' fit$threshold
#' fit$id_screening
#'
#' @seealso
#' \code{\link[stats]{AIC}},
#' \code{\link[stats]{lm}},
#' \code{\link[stats]{quantile}}
#'
#' @author
#' Zoë Little
#'
#' @export
spider <- function(
    y,
    X,
    p_max,
    q,
    m = NULL,
    family = "gaussian",
    eval_func = AIC,
    seed = 6210,
    quantile_type = 1
)
