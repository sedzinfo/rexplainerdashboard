# Average the metrics of the folds

Computes the mean of each metric over the cross-validation folds.

## Usage

``` r
compute_mean_metrics(metrics)
```

## Arguments

- metrics:

  list with one named list of metrics per fold

## Value

named list of means

## Details

A fold where a metric could not be computed (`NA`) is left out of its
mean.

## Examples

``` r
rexplainerdashboard:::compute_mean_metrics(
  metrics = list(list(r2 = 0.5, mae = 2), list(r2 = 0.7, mae = NA))
)
#> $r2
#> [1] 0.6
#> 
#> $mae
#> [1] 2
#> 
```
