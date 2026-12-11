# Run the predicted probability server

Runs the predicted probability of one row: the probability of the
positive class, large, and a table of all classes.

## Usage

``` r
mod_classifier_prediction_summary_server(
  id,
  explainer,
  index = NULL,
  X_row = NULL,
  pos_label = NULL
)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer`

- index:

  reactive of a row name; or give `X_row`

- X_row:

  reactive of a data frame with one row of encoded features

- pos_label:

  reactive of the positive class, or `NULL`

## Value

nothing useful; the module fills `output$hero` and `output$table`

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
args<-list(explainer=explainer,index=shiny::reactive(explainer$get_index(idx=3)))
shiny::testServer(app=mod_classifier_prediction_summary_server,args=args,expr={
  # the table, as HTML
  html<-output$table
})
```
