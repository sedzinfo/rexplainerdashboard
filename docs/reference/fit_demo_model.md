# Fit a demo model

Fits a small model of one of the supported kinds to the titanic training
rows.

## Usage

``` r
fit_demo_model(X, y, type, model)
```

## Arguments

- X:

  data frame of encoded features

- y:

  outcome: 0 or 1 for a classifier, numbers for regression

- type:

  "classifier" or "regression"

- model:

  "linear", "xgboost", "lightgbm", "ranger" or "randomForest"

## Value

the fitted model

## Examples

``` r
d <- get_titanic_survival()
X <- d$X_train[, c("Age", "Fare", "Sex_female", "Sex_male")]
model <- rexplainerdashboard:::fit_demo_model(
  X = X,
  y = d$y_train,
  type = "classifier",
  model = "linear"
)
stats::coef(model)
#>   (Intercept)           Age          Fare    Sex_female 
#> -1.6359108526  0.0002707094  0.0095871483  2.2915566683 
```
