# Residuals scatter (regression)

Rows where a ratio cannot be computed (observed value 0) are left out.

## Usage

``` r
plotly_residuals_plot(
  y,
  preds,
  vs_actual = FALSE,
  residuals = c("difference", "ratio", "log-ratio")
)
```

## Arguments

- y:

  observed values

- preds:

  predicted values

- vs_actual:

  against the observed instead of the predicted values

- residuals:

  "difference", "ratio" or "log-ratio"
