# Build the tree diagram UI

Builds the UI of the diagram of one tree: an interactive network.

## Usage

``` r
mod_decisionpath_graph_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag

## Details

The diagram approximates the dtreeviz picture of the Python library.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
ui <- bslib::page_fluid(mod_decisionpath_graph_ui(id = "graph"))
server <- function(input, output, session) {
  index <- shiny::reactive(explainer$get_index(idx = 3))
  mod_decisionpath_graph_server(
    id = "graph", explainer = explainer, index = index,
    tree_idx = shiny::reactive(1)
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
