# Get the scale of the SHAP values

Gets the scale that the SHAP values of a method are on.

## Usage

``` r
get_shap_output_scale(method, is_classifier)
```

## Arguments

- method:

  SHAP method, see
  [`compute_shap()`](https://sedzinfo.github.io/rexplainerdashboard/reference/compute_shap.md)

- is_classifier:

  `TRUE` for a classifier

## Value

"raw", "logodds" or "probability"

## Details

Boosters explain the raw margin, log-odds for classifiers; the other
methods explain the output of `predict_fn`.

## Examples

``` r
rexplainerdashboard:::get_shap_output_scale(
  method = "xgboost",
  is_classifier = TRUE
)
#> [1] "logodds"
rexplainerdashboard:::get_shap_output_scale(
  method = "kernel",
  is_classifier = TRUE
)
#> [1] "probability"
```
