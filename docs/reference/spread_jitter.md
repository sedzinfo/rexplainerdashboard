# Spread offsets evenly

Generates evenly spread offsets between `-width` and `width` from a
golden-ratio sequence.

## Usage

``` r
spread_jitter(n, width = 0.35)
```

## Arguments

- n:

  number of offsets

- width:

  largest offset

## Value

numeric vector of `n` offsets

## Details

The dots of the SHAP summary keep their place when the plot is drawn
again.

## Examples

``` r
rexplainerdashboard:::spread_jitter(n = 5, width = 0.35)
#> [1]  0.08262379 -0.18475242  0.24787138 -0.01950483 -0.28688104
```
