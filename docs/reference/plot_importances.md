# Plot feature importances

Plots feature importances as horizontal bars, the most important on top.

## Usage

``` r
plot_importances(
  importance_df,
  descriptions = NULL,
  units = "",
  source = "A",
  title = "Feature importances"
)
```

## Arguments

- importance_df:

  data frame with a `Feature` column and one numeric column
  (`MeanAbsShap`, `Importance`, ...)

- descriptions:

  named character vector of feature descriptions, shown on hover

- units:

  units of the values, shown on hover

- source:

  plotly source id, for click events in Shiny

- title:

  title of the plot

## Value

plotly figure

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
importances <- explainer$get_importances_df(kind = "shap")
fig <- plot_importances(
  importance_df = importances, descriptions = unlist(feature_descriptions),
  title = "Mean absolute SHAP value"
)
if (interactive()) fig
```
