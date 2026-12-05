# spider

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

