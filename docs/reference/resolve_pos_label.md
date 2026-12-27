# Get the number of a class

Turns a class label or number into the number of the class.

## Usage

``` r
resolve_pos_label(explainer, pos_label)
```

## Arguments

- explainer:

  a `ClassifierExplainer`

- pos_label:

  a label, a number, or `NULL` for the explainer's own `pos_label`

## Value

class number, from 1 to the number of classes

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
rexplainerdashboard:::resolve_pos_label(
  explainer = explainer,
  pos_label = "Not survived"
)
#> [1] 1
rexplainerdashboard:::resolve_pos_label(
  explainer = explainer,
  pos_label = NULL
)
#> [1] 2
```
