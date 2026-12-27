# Plot values against a feature

Plots observed, predicted or residual values against the values of one
feature.

## Usage

``` r
plot_y_vs_feature(
  x,
  y,
  col_name = "",
  y_name = "y",
  points = TRUE,
  is_cat = FALSE,
  na_fill = NULL,
  winsor = 0,
  cats_order = NULL
)
```

## Arguments

- x:

  feature values

- y:

  values to plot

- col_name:

  feature name

- y_name:

  name of `y`

- points:

  show every point on the box plots of a categorical `x`

- is_cat:

  `x` is categorical: a box plot per level

- na_fill:

  value that stands for a missing feature value

- winsor:

  percentage of the lowest and of the highest values of `y` left off the
  y axis, from 0 to 49

- cats_order:

  levels of a categorical `x` to show, in order; `NULL` for all

## Value

plotly figure

## Details

A categorical feature gets a box plot per level, a numeric one a scatter
plot; missing values and the `na_fill` value are left out. With `winsor`
the y axis shows the values between the `winsor` and the `100 - winsor`
percentile, so a few extreme values do not squeeze the rest.

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
fig <- plot_y_vs_feature(
  x = explainer$X_cats$Sex,
  y = explainer$y,
  col_name = "Sex",
  y_name = "Fare",
  is_cat = TRUE,
  winsor = 2
)
if (interactive()) fig
```
