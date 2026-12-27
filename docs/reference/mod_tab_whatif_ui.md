# Build the what-if tab UI

Builds the UI of the what-if tab: a row to start from, the feature
values to change, the prediction, the contributions and the partial
dependence.

## Usage

``` r
mod_tab_whatif_ui(id, explainer, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  this tab uses `orientation` and the options of the inputs: `n_cols`,
  `input_features`, `hide_features`, `sort_features`, `fill_row_first`,
  `feature_input_ranges` and `round`

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
tab <- mod_tab_whatif_ui(
  id = "whatif",
  explainer = explainer,
  hide_features = "Fare",
  n_cols = 2
)
ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
server <- function(input, output, session) {
  mod_tab_whatif_server(id = "whatif", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
