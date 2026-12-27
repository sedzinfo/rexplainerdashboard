# Build the predictions tab UI

Builds the UI of the predictions tab: a row, its prediction, the
contributions and the partial dependence.

## Usage

``` r
mod_tab_predictions_ui(id, explainer, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  this tab uses `orientation`

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
tab <- mod_tab_predictions_ui(
  id = "predictions",
  explainer = explainer,
  orientation = "vertical"
)
ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
server <- function(input, output, session) {
  mod_tab_predictions_server(id = "predictions", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
