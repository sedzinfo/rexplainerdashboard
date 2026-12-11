# Unify a forest for treeshap

Converts a ranger or randomForest model into the form that treeshap
reads.

## Usage

``` r
unify_forest(model, ref, method)
```

## Arguments

- model:

  a ranger or randomForest model

- ref:

  data frame that gives the node covers

- method:

  "ranger" or "randomForest"

## Value

a `model_unified` object of treeshap

## Examples

``` r
explainer<-build_demo_explainer(type="regression",model="ranger")
unified<-rexplainerdashboard:::unify_forest(model=explainer$model,ref=explainer$X,
                                            method="ranger")
class(unified)
#> [1] "model_unified"
```
