# Plot a confusion matrix

Plots a confusion matrix as a heatmap of counts or percentages.

## Usage

``` r
plot_confusion_matrix(
  cm,
  percentage = TRUE,
  labels = c("neg", "pos"),
  normalize = c("all", "observed", "pred")
)
```

## Arguments

- cm:

  square matrix with the predicted classes in rows and the observed
  classes in columns, as from
  `ClassifierExplainer$compute_confusion_matrix()`

- percentage:

  show percentages instead of counts

- labels:

  names of the classes

- normalize:

  percentages of "all" rows, of each "observed" class or of each
  "pred"(icted) class

## Value

plotly figure

## Details

The colors follow the percentages of `normalize`: of all rows, of each
observed class (each column adds up to 100) or of each predicted class
(each row adds up to 100).

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
cm <- explainer$compute_confusion_matrix(cutoff = 0.5)
fig <- plot_confusion_matrix(
  cm = cm,
  percentage = TRUE,
  labels = rownames(cm),
  normalize = "observed"
)
if (interactive()) fig
```
