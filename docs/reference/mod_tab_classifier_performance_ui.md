# Build the classifier performance tab UI

Builds the UI of the performance tab of a classifier: the cutoff, the
metrics, the confusion matrix and the curves.

## Usage

``` r
mod_tab_classifier_performance_ui(id, explainer, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer`

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  this tab uses `cutoff`

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
tab <- mod_tab_classifier_performance_ui(
  id = "performance",
  explainer = explainer,
  cutoff = 0.4
)
ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
server <- function(input, output, session) {
  mod_tab_classifier_performance_server(
    id = "performance",
    explainer = explainer
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
