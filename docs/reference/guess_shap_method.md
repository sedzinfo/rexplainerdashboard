# Guess the SHAP method

Guesses the SHAP method that fits the class of a model.

## Usage

``` r
guess_shap_method(model)
```

## Arguments

- model:

  a fitted model

## Value

"xgboost", "lightgbm", "ranger", "randomForest", "linear" or "kernel"

## Details

It follows the `guess_shap()` table of the Python library: tree models
get exact tree SHAP, linear models with an identity link exact linear
SHAP, and any other model kernel SHAP, which is slower.

## Examples

``` r
model <- stats::lm(mpg ~ wt, data = mtcars)
rexplainerdashboard:::guess_shap_method(model = model)
#> [1] "linear"
```
