# Build the regression performance tab UI

Builds the UI of the performance tab of a regression model: the metrics,
the predicted against observed values, the residuals and the values
against a feature.

## Usage

``` r
mod_tab_regression_performance_ui(id, explainer, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `RegressionExplainer`

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
tab <- mod_tab_regression_performance_ui(
  id = "performance",
  explainer = explainer
)
ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
server <- function(input, output, session) {
  mod_tab_regression_performance_server(
    id = "performance",
    explainer = explainer
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
