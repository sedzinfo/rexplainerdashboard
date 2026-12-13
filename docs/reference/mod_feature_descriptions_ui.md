# Build the feature descriptions UI

Builds the UI of the table of feature descriptions, with its order.

## Usage

``` r
mod_feature_descriptions_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(mod_feature_descriptions_ui(id = "descriptions"))
server <- function(input, output, session) {
  mod_feature_descriptions_server(id = "descriptions", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
