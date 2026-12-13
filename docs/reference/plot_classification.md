# Plot the classes at a cutoff

Plots the observed classes below and above the cutoff as stacked bars.

## Usage

``` r
plot_classification(classification_df, percentage = FALSE)
```

## Arguments

- classification_df:

  data frame from `ClassifierExplainer$get_classification_df()`

- percentage:

  percentages within each group instead of counts

## Value

plotly figure

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
classes <- explainer$get_classification_df(cutoff = 0.5)
fig <- plot_classification(classification_df = classes, percentage = TRUE)
if (interactive()) fig
```
