# Build the confusion matrix UI

Builds the UI of the confusion matrix: a plot and its options.

## Usage

``` r
mod_confusion_matrix_ui(id, explainer = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer`, or `NULL` without the "All classes" checkbox

## Value

a shiny tag list

## Details

Given the explainer of a multiclass model, an "All classes" checkbox
switches to the matrix of all classes. The percentages are of all rows,
of each observed class or of each predicted class.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(
  mod_confusion_matrix_ui(id = "cm", explainer = explainer)
)
server <- function(input, output, session) {
  mod_confusion_matrix_server(
    id = "cm",
    explainer = explainer,
    cutoff = shiny::reactive(0.5)
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
