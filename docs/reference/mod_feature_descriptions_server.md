# Run the feature descriptions server

Runs the table of feature descriptions, by name or by importance.

## Usage

``` r
mod_feature_descriptions_server(id, explainer, pos_label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

## Value

nothing useful; the module fills `output$table`

## Details

A long feature name may break after each "\_", so the table fits on a
phone.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_feature_descriptions_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(sort = "shap")
    # the table, as HTML
    html <- output$table
  }
)
```
