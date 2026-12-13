# Run the classifier metrics server

Runs the metrics table of a classifier at the cutoff.

## Usage

``` r
mod_classifier_summary_server(
  id,
  explainer,
  cutoff,
  pos_label = NULL,
  show_metrics = NULL
)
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

- show_metrics:

  metrics to show, in order, and metrics of your own, see
  `ClassifierExplainer$compute_metrics()`; `NULL` for all

## Value

nothing useful; the module fills `output$table`

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
args <- list(
  explainer = explainer, cutoff = shiny::reactive(0.5),
  show_metrics = c("accuracy", "roc_auc")
)
shiny::testServer(app = mod_classifier_summary_server, args = args, expr = {
  # the table, as HTML
  html <- output$table
})
```
