# Generate cross-validation folds

Generates a fold number for every row, with folds as equal in size as
they can be.

## Usage

``` r
generate_cv_folds(y, k, stratify = FALSE)
```

## Arguments

- y:

  observed outcome

- k:

  number of folds

- stratify:

  spread each class of `y` evenly over the folds

## Value

integer vector of fold numbers, one per row

## Details

With `stratify=TRUE` each class is spread evenly over the folds. The
folds come from the random stream: set a seed first to get the same
folds again.

## Examples

``` r
set.seed(1)
rexplainerdashboard:::generate_cv_folds(
  y = c(0, 0, 0, 0, 1, 1, 1, 1),
  k = 2,
  stratify = TRUE
)
#> [1] 1 2 1 2 1 1 2 2
```
