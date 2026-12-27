# Run the trees tab server

Runs the trees tab: a click on the bar of a tree shows its decision path
and its diagram.

## Usage

``` r
mod_tab_trees_server(id, explainer, pos_label = NULL, ...)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of a tree model; other explainers get an empty tab

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  this tab uses `feature_filters`

## Value

reactive of the selections of the tab, for the report of the Download
menu

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
shiny::testServer(
  app = mod_tab_trees_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs("index-index" = explainer$get_index(idx = 3))
    # the decision path, as HTML
    html <- output[["path_table-table"]]
  }
)
```
