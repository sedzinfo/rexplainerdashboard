# Build the importances tab UI

Builds the UI of the importances tab: the feature importances and, with
descriptions, the table of feature descriptions.

## Usage

``` r
mod_tab_importances_ui(id, explainer, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  this tab uses `no_permutations`

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
tab <- mod_tab_importances_ui(
  id = "importances",
  explainer = explainer,
  no_permutations = TRUE
)
ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
server <- function(input, output, session) {
  mod_tab_importances_server(id = "importances", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
