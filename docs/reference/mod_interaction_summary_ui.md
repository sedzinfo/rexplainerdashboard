# Build the interaction summary UI

Builds the UI of the SHAP interaction summary of one feature: the
feature, the summary type, the number of features and a plot.

## Usage

``` r
mod_interaction_summary_ui(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of an xgboost, ranger or randomForest model

## Value

a shiny tag list

## Details

The detailed summary also offers a row to mark in every feature.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
ui <- bslib::page_fluid(
  mod_interaction_summary_ui(id = "summary", explainer = explainer)
)
server <- function(input, output, session) {
  mod_interaction_summary_server(id = "summary", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
