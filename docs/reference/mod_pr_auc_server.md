# Run the precision-recall curve server

Runs the precision-recall curve with the point of the cutoff.

## Usage

``` r
mod_pr_auc_server(id, explainer, cutoff, pos_label = NULL)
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
shiny::testServer(app = mod_pr_auc_server, args = args, expr = {
  # the plot, as plotly JSON
  json <- output$plot
})
```
