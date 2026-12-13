# Plot a ROC curve

Plots the ROC curve with its area under the curve and the point of a
cutoff.

## Usage

``` r
plot_roc_auc(roc, cutoff = NULL)
```

## Arguments

- roc:

  list with `fpr`, `tpr`, `thresholds` and `score`, from
  `ClassifierExplainer$compute_roc_auc_curve()`

- cutoff:

  probability cutoff to mark; `NULL` for none

## Value

plotly figure

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
fig <- plot_roc_auc(roc = explainer$compute_roc_auc_curve(), cutoff = 0.5)
if (interactive()) fig
```
