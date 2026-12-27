# Run the interaction summary server

Runs the SHAP interaction summary of one feature, as bars or as dots,
and returns the selection.

## Usage

``` r
mod_interaction_summary_server(id, explainer, pos_label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of an xgboost, ranger or randomForest model

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

## Value

reactive of `list(col=,feature=,index=)`: the chosen feature and the
feature and row of the last click

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
shiny::testServer(
  app = mod_interaction_summary_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(
      col = "Sex",
      summary_type = "detailed",
      depth = 4,
      index = explainer$get_index(idx = 3)
    )
    # the plot, as plotly JSON
    json <- output$plot
  }
)
```
