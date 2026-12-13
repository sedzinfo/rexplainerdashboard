# Build the dependence tab UI

Builds the UI of the dependence tab: the SHAP summary and the SHAP
dependence plot.

## Usage

``` r
mod_tab_dependence_ui(id, explainer, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
tab <- mod_tab_dependence_ui(id = "dependence", explainer = explainer)
ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
server <- function(input, output, session) {
  mod_tab_dependence_server(id = "dependence", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
