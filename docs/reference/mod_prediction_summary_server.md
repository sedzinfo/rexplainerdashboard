# Run the prediction server

Runs the prediction of one row with the module that fits the explainer.

## Usage

``` r
mod_prediction_summary_server(
  id,
  explainer,
  index = NULL,
  X_row = NULL,
  pos_label = NULL
)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- index:

  reactive of a row name; or give `X_row`

- X_row:

  reactive of a data frame with one row of encoded features

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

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
  app = rexplainerdashboard:::mod_prediction_summary_server,
  args = args,
  expr = {
    # the table, as HTML
    html <- output$table
  }
)
```
