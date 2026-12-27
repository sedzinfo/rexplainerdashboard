# Compute the average precision

Computes the area under the precision-recall curve as the average
precision.

## Usage

``` r
compute_average_precision(y, p)
```

## Arguments

- y:

  observed classes, 0 or 1

- p:

  predicted probabilities of class 1

## Value

number from 0 to 1, or `NA` without positives

## Details

It is the precision at each threshold weighted by the rise in recall
there.

## Examples

``` r
rexplainerdashboard:::compute_average_precision(
  y = c(0, 0, 1, 1),
  p = c(0.1, 0.6, 0.4, 0.9)
)
#> [1] 0.8333333
```
