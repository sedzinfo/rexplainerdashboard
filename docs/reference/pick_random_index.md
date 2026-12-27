# Pick a random row within the filters

Picks a random row name within the filters of the row selector.

## Usage

``` r
pick_random_index(
  explainer,
  filters = list(),
  pos_label = NULL,
  feature_filters = NULL
)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- filters:

  named list of the values of the filter inputs

- pos_label:

  class of the probability and percentile filters (classifiers)

- feature_filters:

  named list of feature filters, see `get_random_index()`

## Value

row name

## Details

`filters` holds the values of the filter inputs: `labels` (observed
classes), `on` ("proba" or "percentile" for a classifier, "preds" or "y"
for regression), the ranges `proba`, `percentile`, `preds` and `y`,
`residuals_kind` ("residuals" or "abs_residuals") and the ranges
`residuals` and `abs_residuals`. A missing value means no filter, except
`labels`: no label means no row. When no row matches, it stops with an
error.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
filters <- list(labels = "Survived", on = "proba", proba = c(0.5, 1))
rexplainerdashboard:::pick_random_index(
  explainer = explainer,
  filters = filters
)
#> [1] "Devaney, Miss. Margaret Delia"
```
