# SHAP contribution waterfall plot for one prediction

Bars from the average prediction (base value) through each feature's
contribution, in the order of `contrib_df`, to the prediction. Features
left out of `contrib_df` (its `rest` attribute) form one extra bar, so
the bars always end at the prediction.

## Usage

``` r
plotly_contribution_plot(
  contrib_df,
  target = "",
  higher_is_better = TRUE,
  round = 3
)
```

## Arguments

- contrib_df:

  output of `$get_contrib_df()` (with its attributes)

- target:

  name of the predicted outcome, for the title

- higher_is_better:

  colour positive contributions as good (red) or bad (blue)

- round:

  number of decimals in the bar labels
