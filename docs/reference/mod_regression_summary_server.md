# Run the regression metrics server

Runs the metrics table of a regression model.

## Usage

``` r
mod_regression_summary_server(id, explainer, show_metrics = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `RegressionExplainer`

- show_metrics:

  metrics to show, in order, and metrics of your own, see
  `RegressionExplainer$compute_metrics()`; `NULL` for all

## Value

nothing useful; the module fills `output$table`

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
args <- list(explainer = explainer, show_metrics = c("rmse", "r2"))
shiny::testServer(app = mod_regression_summary_server, args = args, expr = {
  # the table, as HTML
  html <- output$table
})
```
