# Plot a confusion matrix

Plots a confusion matrix as a heatmap of counts or percentages.

## Usage

``` r
plot_confusion_matrix(cm, percentage = TRUE, labels = c("neg", "pos"))
```

## Arguments

- cm:

  square matrix with the predicted classes in rows and the observed
  classes in columns, as from
  `ClassifierExplainer$compute_confusion_matrix()`

- percentage:

  percentages of all rows instead of counts

- labels:

  names of the classes

## Value

plotly figure

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
cm<-explainer$compute_confusion_matrix(cutoff=0.5)
fig<-plot_confusion_matrix(cm=cm,percentage=TRUE,labels=rownames(cm))
if(interactive()) fig
```
