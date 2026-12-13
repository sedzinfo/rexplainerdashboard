# Build the partial dependence UI

Builds the UI of the partial dependence plot: a feature, the sample
size, the number of grid points, the number of lines of single rows and
a plot.

## Usage

``` r
mod_pdp_ui(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

## Value

a shiny tag list

## Details

"Leave out missing values" drops the `na_fill` value from the grid and
its rows from the lines. A categorical feature also gets the order of
its categories.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(mod_pdp_ui(id = "pdp", explainer = explainer))
server <- function(input, output, session) {
  index <- shiny::reactive(explainer$get_index(idx = 3))
  mod_pdp_server(id = "pdp", explainer = explainer, index = index)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
