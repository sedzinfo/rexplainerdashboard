# Run the predicted value server

Runs the predicted value of one row: the value, large, a table with the
observed value and, if asked, the percentile of the prediction among all
rows.

## Usage

``` r
mod_regression_prediction_summary_server(
  id,
  explainer,
  index = NULL,
  X_row = NULL
)
```

## Arguments

- id:

  module id

- explainer:

  a `RegressionExplainer`

- index:

  reactive of a row name; or give `X_row`

- X_row:

  reactive of a data frame with one row of encoded features

## Value

nothing useful; the module fills `output$hero` and `output$table`

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
args <- list(
  explainer = explainer,
  index = shiny::reactive(explainer$get_index(idx = 3))
)
shiny::testServer(
  app = mod_regression_prediction_summary_server,
  args = args,
  expr = {
    session$setInputs(percentile = TRUE)
    # the large number and the table, as HTML
    hero <- output$hero
    html <- output$table
  }
)
```
