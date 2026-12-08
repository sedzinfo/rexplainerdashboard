# SHAP dependence plot: one feature's value vs its shap value

Rows where a numeric feature equals `na_fill` are left out.

## Usage

``` r
plotly_dependence_plot(
  x,
  shap_values,
  feature_name = "",
  color_values = NULL,
  color_name = NULL,
  is_cat = FALSE,
  highlight_index = NULL,
  index = NULL,
  na_fill = NULL,
  model_output = "raw",
  y_title = NULL
)
```

## Arguments

- x:

  feature values

- shap_values:

  SHAP values of the feature

- feature_name:

  feature name

- color_values:

  values of a second feature that colours the dots

- color_name:

  name of that feature

- is_cat:

  `x` is categorical (box plot per level, no colours)

- highlight_index:

  row name to mark

- index:

  row names, same length as `x`

- na_fill:

  value that stands for a missing feature value

- model_output:

  scale of the SHAP values, for the axis title

- y_title:

  y axis title (default: from `model_output`)
