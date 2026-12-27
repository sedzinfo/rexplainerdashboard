# Build the cumulative precision UI

Builds the UI of the cumulative precision plot.

## Usage

``` r
mod_cumulative_precision_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(mod_cumulative_precision_ui(id = "cumprec"))
server <- function(input, output, session) {
  mod_cumulative_precision_server(
    id = "cumprec",
    explainer = explainer,
    cutoff = shiny::reactive(0.5)
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
