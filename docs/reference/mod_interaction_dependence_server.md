# Run the interaction dependence server

Runs the SHAP interaction dependence plots of a pair of features, in
both directions; a selection in the interaction summary picks the pair
and the row to mark.

## Usage

``` r
mod_interaction_dependence_server(
  id,
  explainer,
  pos_label = NULL,
  selection = NULL
)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of an xgboost, ranger or randomForest model

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

- selection:

  reactive of `list(col=,feature=,index=)` from
  [`mod_interaction_summary_server()`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_interaction_summary_server.md),
  or `NULL`

## Value

nothing useful; the module fills `output$plot` and `output$plot_reverse`

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
shiny::testServer(
  app = mod_interaction_dependence_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(
      col = "Age",
      interact_col = "Sex",
      remove_outliers = TRUE
    )
    # the plots, as plotly JSON
    json <- output$plot
    json_reverse <- output$plot_reverse
  }
)
```
