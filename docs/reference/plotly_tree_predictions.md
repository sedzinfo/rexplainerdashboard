# Bar chart of individual-tree predictions for one observation

Bar chart of individual-tree predictions for one observation

## Usage

``` r
plotly_tree_predictions(
  tree_df,
  final_prediction = NULL,
  highlight_tree = NULL,
  y = NULL,
  source = "A"
)
```

## Arguments

- tree_df:

  output of
  [`get_tree_predictions()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_tree_predictions.md)

- final_prediction:

  prediction of the whole model, drawn as a line

- highlight_tree:

  tree to colour

- y:

  observed value, drawn as a line

- source:

  plotly source id (for click events)
