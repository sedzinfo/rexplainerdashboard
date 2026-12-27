# Build the class selector UI

Builds the UI of the class selector: a dropdown of the classes of a
classifier.

## Usage

``` r
mod_pos_label_ui(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

## Value

a shiny tag, or `NULL` for a regression explainer

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(
  mod_pos_label_ui(id = "pos_label", explainer = explainer)
)
server <- function(input, output, session) {
  mod_pos_label_server(id = "pos_label", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
