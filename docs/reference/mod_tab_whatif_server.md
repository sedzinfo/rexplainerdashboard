# Run the what-if tab server

Runs the what-if tab: every view follows the edited feature values.

## Usage

``` r
mod_tab_whatif_server(id, explainer, pos_label = NULL, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  this tab uses `feature_filters`

## Value

reactive of the selections of the tab, for the report of the Download
menu

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_tab_whatif_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(
      "features-feat_Age" = 30,
      "features-feat_PassengerClass" = 1,
      "features-feat_Fare" = 50,
      "features-feat_Sex" = "female",
      "features-feat_No_of_siblings_plus_spouses_on_board" = 0
    )
    # the prediction, as HTML
    html <- output[["summary-table"]]
  }
)
```
