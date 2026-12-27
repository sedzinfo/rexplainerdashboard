# Build the calibration UI

Builds the UI of the calibration plot: the bins and a plot.

## Usage

``` r
mod_precision_ui(id, explainer = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer`, or `NULL` without the "All classes" checkbox

## Value

a shiny tag list

## Details

The bins have one width, or the same number of rows. Given the explainer
of a multiclass model, an "All classes" checkbox draws the share of
every class.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(
  mod_precision_ui(id = "precision", explainer = explainer)
)
server <- function(input, output, session) {
  mod_precision_server(
    id = "precision",
    explainer = explainer,
    cutoff = shiny::reactive(0.5)
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
