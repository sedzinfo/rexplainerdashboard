# Plot the predictions of the trees

Plots the prediction of each tree for one row as bars.

## Usage

``` r
plot_tree_predictions(
  tree_df,
  final_prediction = NULL,
  highlight_tree = NULL,
  y = NULL,
  source = "A"
)
```

## Arguments

- tree_df:

  data frame from
  [`get_tree_predictions()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_tree_predictions.md)

- final_prediction:

  prediction of the whole model, drawn as a line

- highlight_tree:

  tree to color orange

- y:

  observed value, drawn as a line

- source:

  plotly source id, for click events in Shiny

## Value

plotly figure

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "ranger")
tree_df <- get_tree_predictions(
  explainer = explainer,
  index = explainer$get_index(idx = 1)
)
fig <- plot_tree_predictions(
  tree_df = tree_df, final_prediction = explainer$get_pred_probas()[1],
  highlight_tree = 3
)
if (interactive()) fig
```
