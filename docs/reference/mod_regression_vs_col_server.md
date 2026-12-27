# Run the values against a feature server

Runs the plot of the observed, predicted or residual values against a
feature.

## Usage

``` r
mod_regression_vs_col_server(id, explainer)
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
  app = mod_regression_vs_col_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(
      col = "Sex",
      display = "observed",
      winsor = 2,
      cats_topx = 2,
      cats_sort = "freq"
    )
    # the plot, as plotly JSON
    json <- output$plot
  }
)
```
