# Build the ROC curve UI

Builds the UI of the ROC curve: a plot.

## Usage

``` r
mod_roc_auc_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(mod_roc_auc_ui(id = "roc"))
server <- function(input, output, session) {
  mod_roc_auc_server(
    id = "roc",
    explainer = explainer,
    cutoff = shiny::reactive(0.5)
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
