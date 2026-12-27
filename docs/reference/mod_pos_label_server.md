# Run the class selector server

Runs the class selector and returns the chosen class.

## Usage

``` r
mod_pos_label_server(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

## Value

reactive of the class label, or of `NULL` for a regression explainer

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_pos_label_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(pos_label = "Not survived")
    session$returned()
  }
)
```
