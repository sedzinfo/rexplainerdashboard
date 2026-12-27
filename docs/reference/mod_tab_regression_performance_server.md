# Run the regression performance tab server

Runs the performance tab of a regression model.

## Usage

``` r
mod_tab_regression_performance_server(id, explainer, pos_label = NULL, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `RegressionExplainer`

- pos_label:

  not used; every tab server takes the same arguments

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  this tab uses `show_metrics`

## Value

reactive of the selections of the tab, for the report of the Download
menu

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
shiny::testServer(
  app = mod_tab_regression_performance_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(
      "residuals-vs" = "actual",
      "residuals-kind" = "difference"
    )
    # the residuals plot, as plotly JSON
    json <- output[["residuals-plot"]]
  }
)
```
