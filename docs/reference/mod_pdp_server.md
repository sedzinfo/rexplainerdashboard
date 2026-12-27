# Run the partial dependence server

Runs the partial dependence plot, with the line of one row in orange.

## Usage

``` r
mod_pdp_server(id, explainer, index = NULL, X_row = NULL, pos_label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- index:

  reactive of a row name; or give `X_row`

- X_row:

  reactive of a data frame with one row of encoded features, such as the
  one of
  [`mod_feature_input_server()`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_feature_input_server.md)

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

## Value

nothing useful; the module fills `output$plot`

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
args <- list(
  explainer = explainer,
  index = shiny::reactive(explainer$get_index(idx = 3))
)
shiny::testServer(app = mod_pdp_server, args = args, expr = {
  session$setInputs(
    col = "Age",
    sample = 50,
    gridpoints = 5,
    n_ice = 20,
    drop_na = TRUE
  )
  # the plot, as plotly JSON
  json <- output$plot
})
```
