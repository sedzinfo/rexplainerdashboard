# Get the tree backend of a model

Finds out whether a model is one of the supported tree ensembles.

## Usage

``` r
get_tree_backend(model)
```

## Arguments

- model:

  a fitted model

## Value

"xgboost", "lightgbm", "ranger", "randomForest" or `NA`

## Examples

``` r
model <- stats::lm(mpg ~ wt, data = mtcars)
rexplainerdashboard:::get_tree_backend(model = model)
#> [1] NA
```
