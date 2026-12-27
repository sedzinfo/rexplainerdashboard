# Run the SHAP dependence server

Runs the SHAP dependence plot of a feature; a click in the SHAP summary
picks the feature, the color and the row to mark.

## Usage

``` r
mod_shap_dependence_server(id, explainer, pos_label = NULL, click = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

- click:

  reactive of `list(feature=,index=)` from
  [`mod_shap_summary_server()`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_shap_summary_server.md),
  or `NULL`

## Value

nothing useful; the module fills `output$plot`

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_shap_dependence_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(col = "Age", color_col = "Sex", remove_outliers = TRUE)
    # the plot, as plotly JSON
    json <- output$plot
  }
)
```
