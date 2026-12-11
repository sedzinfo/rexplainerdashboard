# Plot a SHAP summary

Plots the SHAP value of every row and feature as a dot, colored by the
feature value.

## Usage

``` r
plot_shap_summary(
  X_cats,
  shap_df,
  topx = NULL,
  highlight_index = NULL,
  source = "A",
  na_fill = NULL,
  model_output = "raw"
)
```

## Arguments

- X_cats:

  data frame of feature values, one-hot groups merged

- shap_df:

  data frame of SHAP values with the columns of `X_cats`

- topx:

  number of features, most important first; `NULL` for all

- highlight_index:

  row name to mark in every feature

- source:

  plotly source id, for click events in Shiny

- na_fill:

  value that stands for a missing feature value (gray dots)

- model_output:

  scale of the SHAP values, for the axis title

## Value

plotly figure

## Details

Features are sorted by their mean absolute SHAP value, the most
important on top. The `customdata` of each dot holds "feature::index",
so a click handler in Shiny knows the feature and the row without
reading the hover text.

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
fig<-plot_shap_summary(X_cats=explainer$X_cats,shap_df=explainer$get_shap_values_df_cats(),
                       topx=5,model_output=explainer$model_output)
if(interactive()) fig
```
