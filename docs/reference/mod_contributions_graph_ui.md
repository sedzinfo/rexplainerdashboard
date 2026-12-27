# Build the contributions plot UI

Builds the UI of the contributions to one prediction: the number of
features, the order, the direction of the bars and a plot.

## Usage

``` r
mod_contributions_graph_ui(
  id,
  explainer,
  orientation = c("horizontal", "vertical")
)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- orientation:

  bars to start with: "horizontal" or "vertical"

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(mod_contributions_graph_ui(
  id = "contrib", explainer = explainer,
  orientation = "vertical"
))
server <- function(input, output, session) {
  index <- shiny::reactive(explainer$get_index(idx = 3))
  mod_contributions_graph_server(
    id = "contrib",
    explainer = explainer,
    index = index
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
