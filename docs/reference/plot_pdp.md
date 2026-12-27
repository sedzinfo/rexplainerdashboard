# Plot partial dependence

Plots how the prediction changes with one feature, on average and for
single rows.

## Usage

``` r
plot_pdp(pdp, feature_name = "", y_title = "Predicted", n_ice = 100)
```

## Arguments

- pdp:

  list from `$compute_pdp_df()`

- feature_name:

  feature name

- y_title:

  title of the y axis

- n_ice:

  number of ICE lines to draw

## Value

plotly figure

## Details

A numeric feature gets the ICE lines of single rows in gray and their
average; a categorical feature gets bars of the average. A selected row
is drawn in orange.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
pdp <- explainer$compute_pdp_df(
  col = "Age",
  index = explainer$get_index(idx = 1),
  n_grid_points = 8
)
fig <- plot_pdp(
  pdp = pdp,
  feature_name = "Age",
  y_title = "Survival = Survived"
)
if (interactive()) fig
```
