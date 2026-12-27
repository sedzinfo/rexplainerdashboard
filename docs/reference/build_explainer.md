# Build an explainer

Builds a `ClassifierExplainer` or `RegressionExplainer` for a fitted
model.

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

  a fitted model: xgb.Booster, lgb.Booster, ranger, randomForest, lm or
  glm, or any other model with a
  [`predict()`](https://rdrr.io/r/stats/predict.html) method; for other
  model classes pass `predict_fn`

- X:

  data frame of the encoded features the model was trained on

- y:

  observed outcome, optional; the performance views and the permutation
  importances need it

- type:

  "classifier" or "regression"

- labels:

  names of the classes in the order of `sort(unique(y))` (classifiers)

- cats:

  one-hot groups shown as one feature: a named list such as
  `list(Sex=c("Sex_female","Sex_male"))`, or prefixes such as
  `c("Sex","Deck")`

- ...:

  passed on to `ClassifierExplainer$new()` or
  `RegressionExplainer$new()`: `shap`, `X_background`, `descriptions`,
  `pos_label`, `target`, `units`, `index_name`, `na_fill` or
  `predict_fn`

## Value

a `ClassifierExplainer` or `RegressionExplainer`

## Details

The R counterpart of the Python
[`ClassifierExplainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/ClassifierExplainer.md)
and
[`RegressionExplainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/RegressionExplainer.md):
the class comes from `type`, and the SHAP method from the class of the
model.

## Examples

``` r
d <- get_titanic_survival()
cols <- c("Age", "Fare", "PassengerClass", "Sex_female", "Sex_male")
model <- stats::glm(y ~ Age + Fare + PassengerClass + Sex_female,
  data = cbind(d$X_train[, cols], y = d$y_train),
  family = stats::binomial()
)
explainer <- build_explainer(
  model = model,
  X = d$X_test[1:50, cols],
  y = d$y_test[1:50],
  type = "classifier",
  labels = c("Not survived", "Survived"),
  cats = c("Sex"),
  target = "Survival"
)
explainer$get_contrib_df(index = explainer$get_index(idx = 1))
#>          Feature   Value Contribution
#> 1 PassengerClass       1  0.205471358
#> 2            Sex    <NA> -0.155489356
#> 3           Fare 71.2833  0.016064462
#> 4            Age      38  0.001062958
```
