# Build the prediction UI

Builds the UI of the prediction of one row that fits the explainer:
classifier or regression.

## Usage

``` r
mod_prediction_summary_ui(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
ui <- rexplainerdashboard:::mod_prediction_summary_ui(
  id = "prediction",
  explainer = explainer
)
```
