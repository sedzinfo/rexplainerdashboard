# Run the SHAP summary server

Runs the SHAP summary, as bars of the mean absolute SHAP values or as a
dot per row, and returns the last click.

## Usage

``` r
mod_shap_summary_server(id, explainer, pos_label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

## Value

reactive of `list(feature=,index=)` of the last click; `index` is `NULL`
for a bar

## Details

It replaces the `ShapSummaryDependenceConnector` of the Python library:
a click on a bar or a dot tells
[`mod_shap_dependence_server()`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_shap_dependence_server.md)
which feature and row to show.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_shap_summary_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(
      summary_type = "detailed",
      depth = 5,
      index = explainer$get_index(idx = 3)
    )
    # the plot, as plotly JSON
    json <- output$plot
  }
)
```
