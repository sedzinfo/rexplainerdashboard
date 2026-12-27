# Run the classifier performance tab server

Runs the performance tab of a classifier, with one cutoff for every
view.

## Usage

``` r
mod_tab_classifier_performance_server(id, explainer, pos_label = NULL, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer`

- pos_label:

  reactive of the positive class, or `NULL`

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  this tab uses `show_metrics`

## Value

reactive of the selections of the tab, for the report of the Download
menu

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
args <- list(
  explainer = explainer, pos_label = shiny::reactive("Survived"),
  show_metrics = c("accuracy", "roc_auc")
)
shiny::testServer(
  app = mod_tab_classifier_performance_server,
  args = args,
  expr = {
    session$setInputs("cutoff-cutoff" = 0.4, "precision-bin_size" = 0.1)
    # the ROC curve, as plotly JSON
    json <- output[["roc-plot"]]
  }
)
```
