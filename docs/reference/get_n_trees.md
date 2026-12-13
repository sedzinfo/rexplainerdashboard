# Get the number of trees

Gets the number of trees of a forest, or of boosting rounds of a
booster.

## Usage

``` r
get_n_trees(model)
```

## Arguments

- model:

  an xgb.Booster, lgb.Booster, ranger or randomForest model

## Value

number of trees or rounds

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
get_n_trees(model = explainer$model)
#> [1] 20
```
