# Build the overview page UI

Builds the UI of the page with the main views: performance, the SHAP
summary and dependence, and one prediction.

## Usage

``` r
mod_tab_overview_ui(id, explainer, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  this page uses `cutoff` and `orientation`

## Value

a shiny tag list

## Details

This is the page of `run_app(simple=TRUE)`.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
page <- mod_tab_overview_ui(id = "overview", explainer = explainer)
ui <- bslib::page_fluid(theme = get_dashboard_theme(), page)
server <- function(input, output, session) {
  mod_tab_overview_server(id = "overview", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
