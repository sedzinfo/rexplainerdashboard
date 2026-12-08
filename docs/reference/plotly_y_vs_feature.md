# Actual/Predicted/Residuals vs an arbitrary feature

Actual/Predicted/Residuals vs an arbitrary feature

## Usage

``` r
plotly_y_vs_feature(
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

  show the points (boxes: all points; numbers: markers instead of lines)

- is_cat:

  `x` is categorical (box plot per level)

- na_fill:

  value that stands for a missing feature value (left out)
