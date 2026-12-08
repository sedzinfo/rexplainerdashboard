# Guess the appropriate SHAP backend for a fitted model

Mirrors the Python library's `guess_shap()` decision table: tree models
get an exact tree-SHAP algorithm, linear models with an identity link
get exact linear SHAP, and anything else falls back to the
model-agnostic (slower) kernel SHAP.

## Usage

``` r
guess_shap_method(model)
```

## Arguments

- model:

  a fitted model

## Value

one of "xgboost", "lightgbm", "ranger", "randomForest", "linear",
"kernel"
