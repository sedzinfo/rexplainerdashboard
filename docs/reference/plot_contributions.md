# Plot the contributions to a prediction

Plots how each feature moves one prediction away from the average, as a
waterfall.

## Usage

``` r
plot_contributions(
  contrib_df,
  target = "",
  higher_is_better = TRUE,
  round = 3,
  orientation = c("horizontal", "vertical")
)
```

## Arguments

- contrib_df:

  data frame from `$get_contrib_df()`, with its attributes

- target:

  name of the outcome, for the title

- higher_is_better:

  positive contributions in red (`TRUE`) or in blue (`FALSE`)

- round:

  number of decimals of the labels

- orientation:

  "horizontal" bars from top to bottom, or "vertical" bars from left to
  right

## Value

plotly figure

## Details

The bars run from the average prediction (the base value) through the
contribution of each feature, in the order of `contrib_df`, to the
prediction. The features left out of `contrib_df` (its `rest` attribute)
form one more bar, so the bars always end at the prediction.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
contrib <- explainer$get_contrib_df(
  index = explainer$get_index(idx = 1),
  topx = 4
)
fig <- plot_contributions(
  contrib_df = contrib,
  target = "Survival",
  orientation = "vertical"
)
if (interactive()) fig
```
