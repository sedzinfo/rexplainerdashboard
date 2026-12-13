# Build the interactions tab UI

Builds the UI of the interactions tab: the SHAP interaction summary and
the interaction dependence plots.

## Usage

``` r
mod_tab_interactions_ui(id, explainer, ...)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of an xgboost, ranger or randomForest model, or with
  interaction values from `set_shap_interaction_values()`

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
tab <- mod_tab_interactions_ui(id = "interactions", explainer = explainer)
ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
server <- function(input, output, session) {
  mod_tab_interactions_server(id = "interactions", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
