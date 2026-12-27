# Run the residuals server

Runs the residuals plot against the predicted or the observed values.

## Usage

``` r
mod_residuals_server(id, explainer)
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
explainer <- build_demo_explainer(type = "regression")
shiny::testServer(
  app = mod_residuals_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(vs = "actual", kind = "ratio")
    # the plot, as plotly JSON
    json <- output$plot
  }
)
```
