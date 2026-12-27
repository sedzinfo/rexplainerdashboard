# Build the trees tab of the report

Builds the trees tab of the HTML report: the predictions of the
individual trees for one row, and the decision path and the diagram of
one tree.

## Usage

``` r
build_report_trees(explainer, state = list(), pos_label = NULL, ...)
```

## Arguments

- explainer:

  an explainer of a tree model; other explainers give an empty list

- state:

  selections of the tab: `index` (the row) and `tree`

- pos_label:

  class (classifiers)

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)

## Value

named list of a plotly figure, a data frame and a visNetwork diagram,
one card each

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
state <- list(index = explainer$get_index(idx = 3), tree = 2)
cards <- rexplainerdashboard:::build_report_trees(
  explainer = explainer,
  state = state
)
names(cards)
#> [1] "Predictions of the individual trees (row Palsson, Master. Gosta Leonard)" "Decision path in tree 2"                                                 
#> [3] "Tree 2"                                                                  
```
