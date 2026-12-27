# Build the classification plot UI

Builds the UI of the classification plot: a percentage checkbox and a
plot.

## Usage

``` r
mod_classification_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(mod_classification_ui(id = "classification"))
server <- function(input, output, session) {
  mod_classification_server(
    id = "classification",
    explainer = explainer,
    cutoff = shiny::reactive(0.5)
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
