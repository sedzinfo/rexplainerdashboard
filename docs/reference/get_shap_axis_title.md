# Get the SHAP axis title

Gets the axis title of SHAP values on the scale they are on.

## Usage

``` r
get_shap_axis_title(model_output = "raw")
```

## Arguments

- model_output:

  "raw", "logodds" or "probability"

## Value

character string

## Examples

``` r
rexplainerdashboard:::get_shap_axis_title(model_output = "logodds")
#> [1] "SHAP value (log-odds)"
```
