# Build the contributions table UI

Builds the UI of the contributions to one prediction as a table.

## Usage

``` r
mod_contributions_table_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(mod_contributions_table_ui(id = "contrib"))
server <- function(input, output, session) {
  index <- shiny::reactive(explainer$get_index(idx = 3))
  mod_contributions_table_server(
    id = "contrib",
    explainer = explainer,
    index = index
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
