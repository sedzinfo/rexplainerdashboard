# Run the classifier metrics server

Runs the metrics table of a classifier at the cutoff.

## Usage

``` r
mod_classifier_summary_server(id, explainer, cutoff, pos_label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer`

- cutoff:

  reactive of the probability cutoff

- pos_label:

  reactive of the positive class, or `NULL`

## Value

nothing useful; the module fills `output$table`

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
args<-list(explainer=explainer,cutoff=shiny::reactive(0.5))
shiny::testServer(app=mod_classifier_summary_server,args=args,expr={
  # the table, as HTML
  html<-output$table
})
```
