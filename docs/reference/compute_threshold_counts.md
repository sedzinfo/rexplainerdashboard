# Count true and false positives

Counts the true and false positives of "positive when p \>= threshold"
at every distinct predicted probability.

## Usage

``` r
compute_threshold_counts(p, y)
```

## Arguments

- p:

  predicted probabilities

- y:

  observed classes, 0 or 1

## Value

list with `thresholds`, `tp` and `fp`

## Details

The thresholds go from the highest down, in one pass over the sorted
data.

## Examples

``` r
rexplainerdashboard:::compute_threshold_counts(
  p = c(0.1, 0.6, 0.4, 0.9),
  y = c(0, 0, 1, 1)
)
#> $thresholds
#> [1] 0.9 0.6 0.4 0.1
#> 
#> $tp
#> [1] 1 1 2 2
#> 
#> $fp
#> [1] 0 1 1 2
#> 
```
