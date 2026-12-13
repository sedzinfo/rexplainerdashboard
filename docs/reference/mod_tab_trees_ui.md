# Build the trees tab UI

Builds the UI of the trees tab: a row, the predictions of the individual
trees, the decision path and the tree diagram.

## Usage

``` r
mod_tab_trees_ui(id, explainer, ...)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of a tree model

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
tab <- mod_tab_trees_ui(id = "trees", explainer = explainer)
ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
server <- function(input, output, session) {
  mod_tab_trees_server(id = "trees", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
