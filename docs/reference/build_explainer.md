# Build a ClassifierExplainer or RegressionExplainer for a fitted model

The R equivalent of Python's
[`ClassifierExplainer()`](ClassifierExplainer.md)/[`RegressionExplainer()`](RegressionExplainer.md)
auto-detecting the tree backend at runtime: this factory inspects the
fitted model's class and constructs the right R6 subclass directly.

## Usage

``` r
build_explainer(
  model,
  X,
  y = NULL,
  type = c("classifier", "regression"),
  labels = NULL,
  cats = NULL,
  ...
)
```

## Arguments

- model:

  a fitted model (xgb.Booster, lgb.Booster, ranger, randomForest,
  lm/glm, or anything else exposing a
  [`predict()`](https://rdrr.io/r/stats/predict.html) method; for other
  model classes pass `predict_fn`)

- X:

  data.frame of encoded feature columns the model was trained on

- y:

  optional response vector (needed for performance metrics and
  permutation importances)

- type:

  "classifier" or "regression"

- labels:

  for classifiers: character vector of class labels, in the same order
  as `sort(unique(y))` by default

- cats:

  one-hot groups shown as one categorical feature: a named list such as
  `list(Sex = c("Sex_female", "Sex_male"))`, or plain prefixes such as
  `c("Sex", "Deck")`

- ...:

  passed on to
  [ClassifierExplainer](ClassifierExplainer.md)/[RegressionExplainer](RegressionExplainer.md)\$new()
  (e.g. `shap`, `X_background`, `descriptions`, `pos_label`, `target`,
  `units`, `index_name`, `na_fill`, `predict_fn`)

## Value

a `ClassifierExplainer` or `RegressionExplainer` R6 object
