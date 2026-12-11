# Run the regression metrics server

Runs the metrics table of a regression model.

## Usage

``` r
mod_regression_summary_server(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  a `RegressionExplainer`

## Value

nothing useful; the module fills `output$table`

## Examples

``` r
explainer<-build_demo_explainer(type="regression")
shiny::testServer(app=mod_regression_summary_server,args=list(explainer=explainer),expr={
  # the table, as HTML
  html<-output$table
})
```
