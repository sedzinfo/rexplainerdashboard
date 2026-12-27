# Build the predicted probability UI

Builds the UI of the predicted probability of one row: one large number,
a table and the percentile of the prediction.

## Usage

``` r
mod_classifier_prediction_summary_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(
  mod_classifier_prediction_summary_ui(id = "prediction")
)
server <- function(input, output, session) {
  index <- shiny::reactive(explainer$get_index(idx = 3))
  mod_classifier_prediction_summary_server(
    id = "prediction",
    explainer = explainer,
    index = index
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
