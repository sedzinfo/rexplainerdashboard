# Build the classifier metrics UI

Builds the UI of the metrics table of a classifier.

## Usage

``` r
mod_classifier_summary_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(mod_classifier_summary_ui(id = "summary"))
server <- function(input, output, session) {
  mod_classifier_summary_server(
    id = "summary",
    explainer = explainer,
    cutoff = shiny::reactive(0.5)
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
