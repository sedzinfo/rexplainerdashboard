# Build the cutoff UI

Builds the UI of the cutoff: a slider of the probability cutoff of a
classifier, and with an explainer a slider of the share of rows to label
positive.

## Usage

``` r
mod_cutoff_ui(id, value = 0.5, explainer = NULL)
```

## Arguments

- id:

  module id

- value:

  cutoff to start with

- explainer:

  a `ClassifierExplainer` for the second slider; `NULL` for the cutoff
  only

## Value

a shiny tag

## Details

The two sliders follow each other: moving the share sets the cutoff that
labels that share of the rows, those with the highest probabilities,
positive (Python's CutoffPercentileComponent).

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(
  mod_cutoff_ui(id = "cutoff", value = 0.5, explainer = explainer)
)
server <- function(input, output, session) {
  mod_cutoff_server(id = "cutoff", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
