# Run the predictions tab server

Runs the predictions tab, with one chosen row for every view.

## Usage

``` r
mod_tab_predictions_server(id, explainer, pos_label = NULL, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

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
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_tab_predictions_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(
      "index-index" = explainer$get_index(idx = 3),
      "contrib_graph-depth" = 4
    )
    # the contributions, as plotly JSON
    json <- output[["contrib_graph-plot"]]
  }
)
```
