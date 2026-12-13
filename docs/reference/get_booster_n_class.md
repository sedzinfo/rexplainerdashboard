# Count the classes with their own trees

Counts the classes that have their own trees in a booster.

## Usage

``` r
get_booster_n_class(explainer)
```

## Arguments

- explainer:

  an explainer of a booster

## Value

number of classes; 1 for regression and binary models

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
rexplainerdashboard:::get_booster_n_class(explainer = explainer)
#> [1] 1
```
