# Run the ROC curve server

Runs the ROC curve with the point of the cutoff.

## Usage

``` r
mod_roc_auc_server(id, explainer, cutoff, pos_label = NULL)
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

nothing useful; the module fills `output$plot`

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
args <- list(explainer = explainer, cutoff = shiny::reactive(0.5))
shiny::testServer(app = mod_roc_auc_server, args = args, expr = {
  # the plot, as plotly JSON
  json <- output$plot
})
```
