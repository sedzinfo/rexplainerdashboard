# Build the row selector UI

Builds the UI of the row selector: a dropdown of row names, a "Random"
button and the filters of "Random".

## Usage

``` r
mod_random_index_ui(id, explainer, label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- label:

  label of the dropdown; `NULL` for the `index_name` of the explainer

## Value

a shiny tag list

## Details

A classifier is filtered by observed class, and by a range of the
predicted probability or of its percentile. Regression is filtered by a
range of the predicted or the observed value, and of the residual or the
absolute residual. The filters that need the observed outcome are left
out when the explainer has no `y`.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(
  mod_random_index_ui(id = "index", explainer = explainer)
)
server <- function(input, output, session) {
  mod_random_index_server(id = "index", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
