# Run the predicted against observed server

Runs the plot of the predicted against the observed values.

## Usage

``` r
mod_predicted_vs_actual_server(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  a `RegressionExplainer`

## Value

nothing useful; the module fills `output$plot`

## Examples

``` r
explainer<-build_demo_explainer(type="regression")
shiny::testServer(app=mod_predicted_vs_actual_server,args=list(explainer=explainer),expr={
  # the plot, as plotly JSON
  json<-output$plot
})
```
