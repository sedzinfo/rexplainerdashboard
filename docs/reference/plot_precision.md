# Plot the calibration

Plots the observed share of positives against the predicted probability,
per bin.

## Usage

``` r
plot_precision(precision_df, cutoff = NULL, labels = NULL, pos_label = NULL)
```

## Arguments

- precision_df:

  data frame from `ClassifierExplainer$get_precision_df()`

- cutoff:

  probability cutoff, drawn as a vertical line; `NULL` for none

- labels:

  names of the classes, for the lines of the `multiclass` table

- pos_label:

  number of the positive class, for the lines of the `multiclass` table;
  `NULL` for the last

## Value

plotly figure

## Details

When `precision_df` has a column `precision_<k>` per class (the
`multiclass` table), every class gets a line, the positive class a thick
one: the share of each class among the rows of a bin.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
fig <- plot_precision(
  precision_df = explainer$get_precision_df(bin_size = 0.1),
  cutoff = 0.5
)
if (interactive()) fig
```
