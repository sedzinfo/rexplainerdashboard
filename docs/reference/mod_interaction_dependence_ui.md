# Build the interaction dependence UI

Builds the UI of the SHAP interaction dependence plots: two features, a
row to mark, the outliers and two plots.

## Usage

``` r
mod_interaction_dependence_ui(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of an xgboost, ranger or randomForest model

## Value

a shiny tag list

## Details

The first plot shows the interaction against the first feature, the
second plot against the other feature. "Leave out outliers" drops the
rows whose numeric features lie more than 1.5 times the interquartile
range beyond the quartiles. A categorical feature also gets the number
and the order of its categories.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
ui <- bslib::page_fluid(
  mod_interaction_dependence_ui(id = "dependence", explainer = explainer)
)
server <- function(input, output, session) {
  mod_interaction_dependence_server(id = "dependence", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
