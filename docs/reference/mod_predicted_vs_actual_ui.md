# Build the predicted against observed UI

Builds the UI of the plot of the predicted against the observed values:
log axes and a plot.

## Usage

``` r
mod_predicted_vs_actual_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
ui <- bslib::page_fluid(mod_predicted_vs_actual_ui(id = "pva"))
server <- function(input, output, session) {
  mod_predicted_vs_actual_server(id = "pva", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
