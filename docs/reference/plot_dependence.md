# Plot SHAP dependence

Plots the SHAP values of one feature against its values.

## Usage

``` r
plot_dependence(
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
  y_title = NULL,
  cats_order = NULL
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

  values of a second feature that colors the dots

- color_name:

  name of that feature

- is_cat:

  `x` is categorical: a box plot per level, without colors

- highlight_index:

  row name to mark

- index:

  row names, one per value of `x`

- na_fill:

  value that stands for a missing feature value

- model_output:

  scale of the SHAP values, for the axis title

- y_title:

  title of the y axis; `NULL` for one from `model_output`

- cats_order:

  levels of a categorical `x` to show, in order; `NULL` for all

## Value

plotly figure

## Details

A second feature can color the dots. Rows where a numeric feature has
the `na_fill` value are left out. For a categorical feature,
`cats_order` picks the levels shown and their order.

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
shap<-explainer$get_shap_values_df_cats()
fig<-plot_dependence(x=explainer$X_cats$Age,shap_values=shap$Age,feature_name="Age",
                     color_values=explainer$X_cats$Sex,color_name="Sex",
                     index=rownames(explainer$X_cats))
if(interactive()) fig
```
