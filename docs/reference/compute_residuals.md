# Compute residuals

Computes residuals of one kind: `y - preds`, `preds / y` or
`log(preds / y)`.

## Usage

``` r
compute_residuals(y, preds, kind = c("difference", "ratio", "log-ratio"))
```

## Arguments

- y:

  observed values

- preds:

  predicted values

- kind:

  "difference", "ratio" or "log-ratio"

## Value

numeric vector of residuals

## Details

The log-ratio is `NA` where the ratio is not positive, without a
warning.

## Examples

``` r
rexplainerdashboard:::compute_residuals(
  y = c(10, 20, 0),
  preds = c(12, 15, 3),
  kind = "log-ratio"
)
#> [1]  0.1823216 -0.2876821         NA
```
