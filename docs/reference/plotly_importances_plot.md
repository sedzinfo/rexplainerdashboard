# Horizontal bar chart of feature importances

Horizontal bar chart of feature importances

## Usage

``` r
plotly_importances_plot(
  importance_df,
  descriptions = NULL,
  units = "",
  source = "A",
  title = "Feature importances"
)
```

## Arguments

- importance_df:

  data.frame with a `Feature` column and one numeric value column
  (`MeanAbsShap`, `Importance`, ...)

- descriptions:

  named character vector of feature descriptions, shown on hover

- units:

  units of the values, shown on hover

- source:

  plotly source id (for click events)

- title:

  plot title
