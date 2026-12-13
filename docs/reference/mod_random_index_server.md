# Run the row selector server

Runs the row selector and returns the chosen row name.

## Usage

``` r
mod_random_index_server(
  id,
  explainer,
  pos_label = NULL,
  feature_filters = NULL
)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- pos_label:

  reactive of the positive class (classifiers), or `NULL`; the
  probability and percentile filters are of this class

- feature_filters:

  named list of feature filters, see `get_random_index()`, or a reactive
  of one; `NULL` for none

## Value

reactive of the row name

## Details

The dropdown gets its choices from the server, so it stays quick with
many rows. "Random" picks a row within the filters, or shows a notice
when no row matches. `feature_filters` keeps "Random" to rows with some
feature values, as in `get_random_index()`.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
args <- list(explainer = explainer, feature_filters = list(Sex = "female"))
shiny::testServer(app = mod_random_index_server, args = args, expr = {
  session$setInputs(
    index = "Palsson, Master. Gosta Leonard", filter_labels = "Survived",
    filter_on = "percentile", filter_percentile = c(0.5, 1), random = 1
  )
  session$returned()
})
```
