# Get the point of a cutoff

Finds the point of a probability cutoff on a curve whose thresholds
decrease.

## Usage

``` r
get_cutoff_point(thresholds, cutoff)
```

## Arguments

- thresholds:

  decreasing thresholds of the curve

- cutoff:

  probability cutoff

## Value

position of the point

## Details

"Positive when p \>= cutoff" is the point of the smallest threshold at
or above the cutoff.

## Examples

``` r
rexplainerdashboard:::get_cutoff_point(
  thresholds = c(Inf, 0.9, 0.6, 0.4, 0.1),
  cutoff = 0.5
)
#> [1] 3
```
