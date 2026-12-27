# Compute SHAP values

Computes the SHAP values of a fitted model with the method that fits it.

## Usage

``` r
compute_shap(
  model,
  X,
  X_background = NULL,
  method = "guess",
  pred_wrapper = NULL,
  interactions = FALSE,
  unified = NULL,
  shap_kwargs = NULL
)
```

## Arguments

- model:

  a fitted model: xgb.Booster, lgb.Booster, ranger, randomForest, lm or
  glm, or any other model through kernel SHAP

- X:

  data frame of encoded features

- X_background:

  reference data: the tree covers of ranger and randomForest, the means
  of a linear model and the background of kernel SHAP; `NULL` for `X`
  (kernel SHAP: 50 evenly spaced rows of `X`); pass it when `X` is one
  what-if row

- method:

  "guess", "xgboost", "lightgbm", "ranger", "randomForest", "linear" or
  "kernel"

- pred_wrapper:

  `function(model,newdata)` that gives the predictions to explain, a
  vector or a matrix with one column per class; `NULL` for
  [`predict_model()`](https://sedzinfo.github.io/rexplainerdashboard/reference/predict_model.md)

- interactions:

  also compute SHAP interaction values (xgboost, ranger and
  randomForest)

- unified:

  ranger or randomForest: the model unified by
  [`treeshap::ranger.unify()`](https://modeloriented.github.io/treeshap/reference/ranger.unify.html)
  or
  [`treeshap::randomForest.unify()`](https://modeloriented.github.io/treeshap/reference/randomForest.unify.html)
  on `X_background`, so it is not unified again

- shap_kwargs:

  named list of extra arguments: of
  [`kernelshap::kernelshap()`](https://rdrr.io/pkg/kernelshap/man/kernelshap.html)
  for kernel SHAP, such as `list(exact=FALSE)`, or of the
  [`predict()`](https://rdrr.io/r/stats/predict.html) of xgboost and
  lightgbm, such as `list(approxcontrib=TRUE)` for quicker approximate
  xgboost values; not used by the other methods

## Value

a `shapviz` object, or an `mshapviz` object with one `shapviz` per class
for multiclass models

## Examples

``` r
d <- get_titanic_fare()
cols <- c("Age", "PassengerClass")
model <- stats::lm(y ~ ., data = cbind(d$X_train[, cols], y = d$y_train))
sv <- compute_shap(
  model = model,
  X = d$X_test[1:20, cols],
  method = "linear"
)
head(shapviz::get_shap_values(sv))
#>                                                            Age PassengerClass
#> Cumings, Mrs. John Bradley (Florence Briggs Thayer) 0.02061317       47.72836
#> Futrelle, Mrs. Jacques Heath (Lily May Peel)        0.02008799       47.72836
#> Palsson, Master. Gosta Leonard                      0.01431105      -20.45501
#> Johnson, Mrs. Oscar W (Elisabeth Vilhelmina Berg)   0.01868752      -20.45501
#> Nasser, Mrs. Nicholas (Adele Achem)                 0.01641176       13.63668
#> Saundercock, Mr. William Henry                      0.01746211      -20.45501
```
