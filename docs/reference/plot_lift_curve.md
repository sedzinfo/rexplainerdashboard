# Plot a lift curve

Plots the share of the positives found when the rows with the highest
predictions are taken first.

## Usage

``` r
plot_lift_curve(
  lift_df,
  percentile = NULL,
  add_wizard = TRUE,
  percentage = TRUE
)
```

## Arguments

- lift_df:

  data frame from `ClassifierExplainer$get_liftcurve_df()`

- percentile:

  share of rows above the cutoff, drawn as a vertical line; `NULL` for
  none

- add_wizard:

  also draw the perfect model

- percentage:

  percentages of the rows and of the positives instead of counts

## Value

plotly figure

## Details

The curve is drawn against a random order and, with `add_wizard=TRUE`, a
perfect model.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
fig <- plot_lift_curve(
  lift_df = explainer$get_liftcurve_df(),
  percentile = 0.3
)
if (interactive()) fig
```
