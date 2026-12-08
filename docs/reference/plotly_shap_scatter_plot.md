# Full SHAP "summary"/beeswarm plot across all features

Full SHAP "summary"/beeswarm plot across all features

## Usage

``` r
plotly_shap_scatter_plot(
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

  data.frame of (merged-categorical) feature values

- shap_df:

  data.frame of shap values, same columns as `X_cats`

- topx:

  number of features (most important first)

- highlight_index:

  row name to mark in every feature

- source:

  plotly source id (for click events)

- na_fill:

  value that stands for a missing feature value (grey dots)

- model_output:

  scale of the SHAP values, for the axis title
