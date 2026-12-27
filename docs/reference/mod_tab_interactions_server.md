# Run the interactions tab server

Runs the interactions tab: a click in the summary shows that pair of
features in the dependence plots.

## Usage

``` r
mod_tab_interactions_server(id, explainer, pos_label = NULL, ...)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of an xgboost, ranger or randomForest model, or with
  interaction values from `set_shap_interaction_values()`

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)

## Value

reactive of the selections of the tab, for the report of the Download
menu

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
shiny::testServer(
  app = mod_tab_interactions_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(
      "summary-col" = "Sex",
      "summary-summary_type" = "aggregate",
      "summary-depth" = 4,
      "dependence-col" = "Sex",
      "dependence-interact_col" = "Age"
    )
    # the dependence plot, as plotly JSON
    json <- output[["dependence-plot"]]
  }
)
```
