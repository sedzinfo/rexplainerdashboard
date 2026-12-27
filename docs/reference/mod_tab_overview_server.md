# Run the overview page server

Runs the page with the main views of `run_app(simple=TRUE)`.

## Usage

``` r
mod_tab_overview_server(id, explainer, pos_label = NULL, ...)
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
  this page uses `feature_filters`

## Value

reactive of the selections of the page, for the report of the Download
menu

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_tab_overview_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(
      "summary-summary_type" = "aggregate",
      "summary-depth" = 5,
      "index-index" = explainer$get_index(idx = 3),
      "contrib-depth" = 4
    )
    # the contributions, as plotly JSON
    json <- output[["contrib-plot"]]
  }
)
```
