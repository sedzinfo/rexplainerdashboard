# Plot residuals

Plots the residuals against the predicted or the observed values.

## Usage

``` r
plot_residuals(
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

## Value

plotly figure

## Details

Rows without a ratio (an observed value of 0) are left out.

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
fig <- plot_residuals(
  y = explainer$y,
  preds = explainer$preds,
  vs_actual = FALSE,
  residuals = "difference"
)
if (interactive()) fig
```
