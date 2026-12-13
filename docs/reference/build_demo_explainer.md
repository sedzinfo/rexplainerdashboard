# Build a demo explainer

Builds a small explainer of the titanic data for examples and tests.

## Usage

``` r
build_demo_explainer(
  type = c("classifier", "regression"),
  model = c("linear", "xgboost", "lightgbm", "ranger", "randomForest"),
  n = 80
)
```

## Arguments

- type:

  "classifier" (survival) or "regression" (fare)

- model:

  "linear" ([`glm()`](https://rdrr.io/r/stats/glm.html) or
  [`lm()`](https://rdrr.io/r/stats/lm.html)), "xgboost", "lightgbm",
  "ranger" or "randomForest"

- n:

  number of test rows in the explainer

## Value

a `ClassifierExplainer` or `RegressionExplainer`

## Details

The model is fitted on the training rows with six features, and the
explainer holds the first `n` test rows. `Sex_female` and `Sex_male`
form one feature `Sex`. The linear models need no other package; a tree
model needs its package.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "linear")
explainer
#> <ClassifierExplainer> n = 80, features = 5, SHAP: kernel (probability)
explainer$get_importances_df(kind = "shap")
#>                                Feature MeanAbsShap
#> 1                                  Sex 0.227339468
#> 2                       PassengerClass 0.094207539
#> 3 No_of_siblings_plus_spouses_on_board 0.033390899
#> 4                                 Fare 0.014069986
#> 5                                  Age 0.001828339
```
