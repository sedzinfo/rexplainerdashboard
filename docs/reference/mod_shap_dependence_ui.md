# Build the SHAP dependence UI

Builds the UI of the SHAP dependence plot: a feature, a feature for the
color, a row to mark, the outliers and a plot.

## Usage

``` r
mod_shap_dependence_ui(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

## Value

a shiny tag list

## Details

"Leave out outliers" drops the rows whose numeric feature, or color
feature, lies more than 1.5 times the interquartile range beyond the
quartiles. A categorical feature also gets the number and the order of
its categories.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(
  mod_shap_dependence_ui(id = "dependence", explainer = explainer)
)
server <- function(input, output, session) {
  mod_shap_dependence_server(id = "dependence", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
