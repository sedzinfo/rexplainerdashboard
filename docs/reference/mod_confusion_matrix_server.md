# Run the confusion matrix server

Runs the confusion matrix at the cutoff, as counts or percentages.

## Usage

``` r
mod_confusion_matrix_server(id, explainer, cutoff, pos_label = NULL)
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
shiny::testServer(app = mod_confusion_matrix_server, args = args, expr = {
  session$setInputs(percentage = TRUE, normalize = "observed")
  # the plot, as plotly JSON
  json <- output$plot
})
```
