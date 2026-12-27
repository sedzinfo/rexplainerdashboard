# Build the lift curve UI

Builds the UI of the lift curve: percentages or counts, the perfect
model and a plot.

## Usage

``` r
mod_lift_curve_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(mod_lift_curve_ui(id = "lift"))
server <- function(input, output, session) {
  mod_lift_curve_server(
    id = "lift",
    explainer = explainer,
    cutoff = shiny::reactive(0.5)
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
