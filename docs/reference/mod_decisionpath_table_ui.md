# Build the decision path UI

Builds the UI of the decision path of one row in one tree: a table.

## Usage

``` r
mod_decisionpath_table_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
ui <- bslib::page_fluid(mod_decisionpath_table_ui(id = "path"))
server <- function(input, output, session) {
  index <- shiny::reactive(explainer$get_index(idx = 3))
  mod_decisionpath_table_server(
    id = "path", explainer = explainer, index = index,
    tree_idx = shiny::reactive(1)
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
