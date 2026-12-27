# Build the importances UI

Builds the UI of the feature importances: the kind of importance, the
number of features and a plot.

## Usage

``` r
mod_importances_ui(id, explainer, no_permutations = FALSE)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- no_permutations:

  offer only the SHAP importances, so the permutation importances, which
  take long for large data, are never computed

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(
  mod_importances_ui(id = "importances", explainer = explainer)
)
server <- function(input, output, session) {
  mod_importances_server(id = "importances", explainer = explainer)
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
