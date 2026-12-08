# Confusion matrix heatmap

Confusion matrix heatmap

## Usage

``` r
plotly_confusion_matrix(cm, percentage = TRUE, labels = c("neg", "pos"))
```

## Arguments

- cm:

  a square matrix (predicted x actual) as produced by
  `ClassifierExplainer$confusion_matrix()`

- percentage:

  show percentages of all rows instead of counts

- labels:

  names of the classes
