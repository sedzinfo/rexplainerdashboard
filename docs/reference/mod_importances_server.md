# Run the importances server

Runs the feature importances plot: SHAP or permutation importances.

## Usage

``` r
mod_importances_server(id, explainer, pos_label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

## Value

nothing useful; the module fills `output$plot`

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_importances_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(kind = "permutation", depth = 5)
    # the plot, as plotly JSON
    json <- output$plot
  }
)
```
