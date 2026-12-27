# Run the cutoff server

Runs the cutoff slider and returns the chosen cutoff; with an explainer
it keeps the slider of the share of rows labeled positive in step with
it.

## Usage

``` r
mod_cutoff_server(id, explainer = NULL, pos_label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` when the UI has the second slider; `NULL`
  otherwise

- pos_label:

  reactive of the positive class, or `NULL`

## Value

reactive of the cutoff

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_cutoff_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(cutoff = 0.5, percentile = 50)
    session$setInputs(percentile = 20)
    session$returned()
  }
)
```
