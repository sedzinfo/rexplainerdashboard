# Plot a precision-recall curve

Plots the precision-recall curve with its average precision and the
point of a cutoff.

## Usage

``` r
plot_pr_auc(pr, cutoff = NULL)
```

## Arguments

- pr:

  list with `precision`, `recall`, `thresholds` and `score`, from
  `ClassifierExplainer$compute_pr_auc_curve()`

- cutoff:

  probability cutoff to mark; `NULL` for none

## Value

plotly figure

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
fig <- plot_pr_auc(pr = explainer$compute_pr_auc_curve(), cutoff = 0.5)
if (interactive()) fig
```
