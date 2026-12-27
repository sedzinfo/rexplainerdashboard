# Build the precision-recall curve UI

Builds the UI of the precision-recall curve: a plot.

## Usage

``` r
mod_pr_auc_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(mod_pr_auc_ui(id = "pr"))
server <- function(input, output, session) {
  mod_pr_auc_server(
    id = "pr",
    explainer = explainer,
    cutoff = shiny::reactive(0.5)
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
