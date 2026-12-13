# Build the regression metrics UI

Builds the UI of the metrics table of a regression model.

## Usage

``` r
mod_regression_summary_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
ui <- bslib::page_fluid(mod_regression_summary_ui(id = "summary"))
server <- function(input, output, session) {
  mod_regression_summary_server(id = "summary", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
