# Run the lift curve server

Runs the lift curve with the cutoff as a vertical line.

## Usage

``` r
mod_lift_curve_server(id, explainer, cutoff = NULL, pos_label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer`

- cutoff:

  reactive of the probability cutoff, or `NULL` for 0.5

- pos_label:

  reactive of the positive class, or `NULL`

## Value

nothing useful; the module fills `output$plot`

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_lift_curve_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(percentage = FALSE, wizard = TRUE)
    # the plot, as plotly JSON
    json <- output$plot
  }
)
```
