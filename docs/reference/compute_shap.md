# Compute SHAP values for a fitted model, dispatching to the right backend

Compute SHAP values for a fitted model, dispatching to the right backend

## Usage

``` r
compute_shap(
  model,
  X,
  X_background = NULL,
  method = "guess",
  pred_wrapper = NULL,
  interactions = FALSE,
  unified = NULL
)
```

## Arguments

- model:

  a fitted model object (xgb.Booster, lgb.Booster, ranger, randomForest,
  lm/glm, or anything else via the model-agnostic fallback)

- X:

  data.frame of feature values (the *encoded*, model-ready columns)

- X_background:

  reference data: the tree covers for ranger and randomForest, the mean
  for linear models and the background for kernel SHAP. Defaults to `X`
  (kernel SHAP: 50 evenly spaced rows of `X`). Pass it when `X` is a
  single what-if row.

- method:

  one of "guess", "xgboost", "lightgbm", "ranger", "randomForest",
  "linear", "kernel"

- pred_wrapper:

  `function(model, newdata)` returning the predictions SHAP should
  explain (a vector, or a matrix with one column per class); defaults to
  [`predict_model()`](predict_model.md)

- interactions:

  also compute SHAP interaction values (xgboost, ranger and randomForest
  only)

- unified:

  ranger/randomForest: the model as unified by
  [`treeshap::ranger.unify()`](https://modeloriented.github.io/treeshap/reference/ranger.unify.html)/`randomForest.unify()`
  on `X_background`, to skip unifying again (explainers keep it for
  what-if rows)

## Value

a `shapviz` object, or an `mshapviz` object (one per class) for
multiclass models (see the `shapviz` package)
