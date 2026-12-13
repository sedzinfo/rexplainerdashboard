# Build the residuals UI

Builds the UI of the residuals plot: two dropdowns and a plot.

## Usage

``` r
mod_residuals_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
ui <- bslib::page_fluid(mod_residuals_ui(id = "residuals"))
server <- function(input, output, session) {
  mod_residuals_server(id = "residuals", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
