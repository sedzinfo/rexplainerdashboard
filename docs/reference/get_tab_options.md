# Get the options of the tabs

Gets the options of the tabs from the named arguments of
[`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md),
with the defaults for those not given.

## Usage

``` r
get_tab_options(...)
```

## Arguments

- ...:

  options by name; see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)

## Value

named list of every option

## Examples

``` r
str(rexplainerdashboard:::get_tab_options(
  cutoff = 0.3,
  orientation = "vertical"
))
#> List of 12
#>  $ cutoff              : num 0.3
#>  $ show_metrics        : NULL
#>  $ no_permutations     : logi FALSE
#>  $ orientation         : chr "vertical"
#>  $ feature_filters     : NULL
#>  $ n_cols              : num 3
#>  $ input_features      : NULL
#>  $ hide_features       : NULL
#>  $ sort_features       : chr "shap"
#>  $ fill_row_first      : logi TRUE
#>  $ feature_input_ranges: NULL
#>  $ round               : num 2
```
