# Get the ranger column of a class

Gets the column of class `pl` in the probabilities of a ranger forest,
matched by class value.

## Usage

``` r
get_ranger_class_column(explainer, pl)
```

## Arguments

- explainer:

  an explainer of a ranger probability forest

- pl:

  class number

## Value

column number

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "ranger")
rexplainerdashboard:::get_ranger_class_column(explainer = explainer, pl = 2)
#> [1] 2
```
