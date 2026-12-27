# Build the tree predictions UI

Builds the UI of the bar chart of the predictions of the individual
trees.

## Usage

``` r
mod_tree_predictions_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
ui <- bslib::page_fluid(mod_tree_predictions_ui(id = "trees"))
server <- function(input, output, session) {
  index <- shiny::reactive(explainer$get_index(idx = 3))
  mod_tree_predictions_server(
    id = "trees",
    explainer = explainer,
    index = index
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
