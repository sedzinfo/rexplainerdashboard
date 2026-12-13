# Predict with a fitted model

Predicts with any of the supported models in the form the explainers
use.

## Usage

``` r
predict_model(m, X)
```

## Arguments

- m:

  a fitted model

- X:

  data frame of encoded features

## Value

numeric vector, or matrix with one column per class

## Details

It gives numbers for regression, the probability of the second class for
binary xgboost, lightgbm and glm models, and a matrix with one
probability column per class for randomForest, ranger probability
forests and multiclass boosters. For any other model class, pass your
own `predict_fn=function(model,X)` to
[`build_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md).

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
p <- predict_model(m = explainer$model, X = explainer$X)
head(p)
#> [1] 0.35563436 0.87176045 0.05024988 0.66219890 0.75183303 0.12801090
```
