# Plot the calibration

Plots the observed share of positives against the predicted probability,
per bin.

## Usage

``` r
plot_precision(precision_df, cutoff = NULL)
```

## Arguments

- precision_df:

  data frame from `ClassifierExplainer$get_precision_df()`

- cutoff:

  probability cutoff, drawn as a vertical line; `NULL` for none

## Value

plotly figure

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
fig<-plot_precision(precision_df=explainer$get_precision_df(bin_size=0.1),cutoff=0.5)
if(interactive()) fig
```
