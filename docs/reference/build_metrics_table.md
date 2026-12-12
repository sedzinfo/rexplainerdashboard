# Build the table of metrics

Builds the table of the metrics with a description of each.

## Usage

``` r
build_metrics_table(metrics, descriptions, show_metrics = NULL, round = 3)
```

## Arguments

- metrics:

  named list of metric values

- descriptions:

  named list: metric -\> description

- show_metrics:

  metrics shown, from
  [`normalize_show_metrics()`](normalize_show_metrics.md); `NULL` for
  all

- round:

  number of decimals

## Value

data frame with `Metric`, `Value` and `Description`

## Examples

``` r
rexplainerdashboard:::build_metrics_table(metrics=list(rmse=1.234,own=0.5),
                                          descriptions=list(rmse="Root Mean Squared Error"),
                                          show_metrics=list(rmse="rmse",own=function(y,p) 0.5),
                                          round=2)
#>   Metric Value             Description
#> 1   rmse  1.23 Root Mean Squared Error
#> 2    own  0.50      Metric of your own
```
