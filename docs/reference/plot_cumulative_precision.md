# Plot the cumulative precision

Plots the share of positives among the rows with the highest
predictions.

## Usage

``` r
plot_cumulative_precision(lift_df, percentile = NULL)
```

## Arguments

- lift_df:

  data frame from `ClassifierExplainer$get_liftcurve_df()`

- percentile:

  share of rows above the cutoff, drawn as a vertical line; `NULL` for
  none

## Value

plotly figure

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
fig <- plot_cumulative_precision(
  lift_df = explainer$get_liftcurve_df(),
  percentile = 0.3
)
if (interactive()) fig
```
