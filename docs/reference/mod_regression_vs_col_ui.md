# Build the values against a feature UI

Builds the UI of the plot of the observed, predicted or residual values
against a feature.

## Usage

``` r
mod_regression_vs_col_ui(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  a `RegressionExplainer`

## Value

a shiny tag list

## Details

"Winsor" leaves the lowest and the highest values off the y axis. A
categorical feature also gets the number and the order of its
categories, and whether to show every point.

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
ui <- bslib::page_fluid(
  mod_regression_vs_col_ui(id = "vscol", explainer = explainer)
)
server <- function(input, output, session) {
  mod_regression_vs_col_server(id = "vscol", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
