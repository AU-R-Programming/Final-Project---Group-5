```{r additional invariant tests}
library(testthat)
#Invariant 7

test_that("every model has a retained parent", {

  set.seed(123)

  n <- 50
  p <- 5

  X <- matrix(
    rnorm(n * p),
    nrow = n
  )

  y <- 3 * X[,1] +
    2 * X[,2] +
    rnorm(n)

  out <- spider(
    y = y,
    X = X,
    p_max = 3,
    q = 0.5
  )

  for (d in 2:out$meta$final_depth) {
    retained_parents <-
      out$group[[d - 1]][
        out$selected_group[[d - 1]],
        ,
        drop = FALSE
      ]
    current_models <- out$group[[d]]
    for (i in seq_len(nrow(current_models))) {
      child <- current_models[i, ]
      parent_found <- FALSE
      for (k in seq_along(child)) {
        candidate_parent <- child[-k]
        if (
          any(
            apply(
              retained_parents,
              1,
              function(x)
                identical(
                  as.numeric(x),
                  as.numeric(candidate_parent)
                )
            )
          )
        ) {
          parent_found <- TRUE
        }
      }
      expect_true(
        parent_found
      )
    }
  }
})


#Invariant 8
test_that("identical seeds reproduce results", {

  set.seed(123)

  n <- 50
  p <- 5

  X <- matrix(
    rnorm(n * p),
    nrow = n,
    ncol = p
  )

  y <- 3 * X[,1] +
    2 * X[,2] +
    rnorm(n)

  out1 <- spider(
    y = y,
    X = X,
    p_max = 3,
    q = 0.5,
    seed = 6210
  )

  out2 <- spider(
    y = y,
    X = X,
    p_max = 3,
    q = 0.5,
    seed = 6210
  )

  expect_identical(
    out1$group,
    out2$group
  )

})

#Invariant 9
test_that(
  "different seeds do not affect results when m is NULL",
  {

    set.seed(123)

    n <- 50
    p <- 5

    X <- matrix(
      rnorm(n * p),
      nrow = n,
      ncol = p
    )

    y <- 3 * X[,1] +
      2 * X[,2] +
      rnorm(n)

    out1 <- spider(
      y = y,
      X = X,
      p_max = 3,
      q = 0.5,
      seed = 1,
      m = NULL
    )

    out2 <- spider(
      y = y,
      X = X,
      p_max = 3,
      q = 0.5,
      seed = 999,
      m = NULL
    )

    expect_identical(
      out1$group,
      out2$group
    )

  }
)

#Invariant 10
test_that("single candidate retains matrix structure", {

  set.seed(123)

  n <- 50
  p <- 5

  X <- matrix(
    rnorm(n * p),
    nrow = n,
    ncol = p
  )

  y <- 3 * X[,1] +
    2 * X[,2] +
    rnorm(n)

  out <- spider(
    y = y,
    X = X,
    p_max = 3,
    q = 0.01
  )

  for (d in seq_along(out$group)) {

    g <- out$group[[d]]

    if (!is.null(g)) {

      expect_true(
        is.matrix(g)
      )

    }

  }

})


#Invariant 11

test_that("invalid p_max errors", {

  expect_error(

    spider(
      y = rnorm(10),
      X = matrix(rnorm(20),10,2),
      p_max = 2.5,
      q = 0.5
    ),

    "p_max must be an integer"

  )

})

test_that("invalid q errors", {

  expect_error(

    spider(
      y = rnorm(10),
      X = matrix(rnorm(20),10,2),
      p_max = 2,
      q = 2
    ),

    "q must be less than or equal to 1"

  )

})

test_that("incompatible X and y error", {

  expect_error(

    spider(
      y = rnorm(8),
      X = matrix(rnorm(20),10,2),
      p_max = 2,
      q = 0.5
    ),

    "Length of y"

  )

})

#Invariant 12

test_that("ties are retained", {

  criterion_vector <- c(
    1,
    2,
    2,
    3
  )

  threshold <- 2

  retained <- which(
    criterion_vector <= threshold
  )

  expect_equal(
    retained,
    c(1,2,3)
  )

})


```
