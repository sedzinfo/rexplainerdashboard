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
  na_fill = NULL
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

  show the points (box plots: all points; numbers: markers instead of
  lines)

- is_cat:

  `x` is categorical: a box plot per level

- na_fill:

  value that stands for a missing feature value

## Value

plotly figure

## Details

A categorical feature gets a box plot per level, a numeric one a scatter
plot; the `na_fill` value is left out.

## Examples

``` r
explainer<-build_demo_explainer(type="regression")
fig<-plot_y_vs_feature(x=explainer$X_cats$Sex,y=explainer$y,col_name="Sex",y_name="Fare",
                       is_cat=TRUE)
if(interactive()) fig
```
