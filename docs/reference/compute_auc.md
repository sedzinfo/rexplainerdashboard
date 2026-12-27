# Compute the ROC AUC

Computes the area under the ROC curve as the Mann-Whitney statistic.

## Usage

``` r
compute_auc(y, p)
```

## Arguments

- y:

  observed classes, 0 or 1

- p:

  predicted probabilities of class 1

## Value

number from 0 to 1, or `NA` without both classes

## Details

It is the chance that a random positive gets a higher score than a
random negative, ties counting half.

## Examples

``` r
rexplainerdashboard:::compute_auc(
  y = c(0, 0, 1, 1),
  p = c(0.1, 0.6, 0.4, 0.9)
)
#> [1] 0.75
```
