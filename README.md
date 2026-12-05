# SPIDER
This package implements the SPIDER model-search algorithm to screen and grow a set of candidate predictors based on a set threshold. This is achieved by retaining the best set of fitted and screened singleton models to grow a new set set of parent models with one added predictor that was not present in the last model. The process of parent model growth will continue to grow and retain criterion that is ≤ the dimension threshold and will return a spider class object when d < p_max and the retained set is nonempty. 

## Installation

```r
# install.packages("remotes")
remotes::install_github("AU-R-Programming/Final-Project---Group-5")
```

## Example

```{r example}
set.seed(6210)
n <- 100
p <- 6

X <- matrix(
  rnorm(n * p),
  nrow = n,
  ncol = p
)

y <- 4 * X[,1] +
     2 * X[,3] +
     rnorm(n)

fit <- spider(
  y = y,
  X = X,
  p_max = 3,
  q = 0.50,
  m = NULL,
  seed = 6210
)

fit$meta
fit$threshold
fit$id_screening
fit$group[[1]]
fit$criteria[[1]]
fit$selected_group[[1]]
```

