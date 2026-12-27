# Run the cumulative precision server

Runs the cumulative precision plot with the cutoff as a vertical line.

## Usage

``` r
mod_cumulative_precision_server(id, explainer, cutoff, pos_label = NULL)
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
shiny::testServer(
  app = mod_cumulative_precision_server,
  args = args,
  expr = {
    # the plot, as plotly JSON
    json <- output$plot
  }
)
```
