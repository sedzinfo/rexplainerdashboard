# Detect whether a model is a supported tree ensemble

Detect whether a model is a supported tree ensemble

## Usage

``` r
tree_backend_of(model)
```

## Arguments

- model:

  a fitted model

## Value

"xgboost", "lightgbm", "ranger", "randomForest" or `NA`
