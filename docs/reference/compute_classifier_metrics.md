# Compute the metrics of a classifier

Computes the accuracy, precision, recall, F1, ROC AUC, PR AUC and log
loss of the predicted probabilities of one class.

## Usage

``` r
compute_classifier_metrics(y, p, cutoff = 0.5)
```

## Arguments

- y:

  observed classes, 0 or 1

- p:

  predicted probabilities of class 1

- cutoff:

  probability cutoff for a positive prediction

## Value

named list: accuracy, precision, recall, f1, roc_auc, pr_auc and
log_loss

## Details

A row is predicted positive when its probability is at least `cutoff`.
Precision, recall and F1 are `NA` when they divide by zero.

## Examples

``` r
rexplainerdashboard:::compute_classifier_metrics(
  y = c(0, 0, 1, 1),
  p = c(0.1, 0.6, 0.4, 0.9),
  cutoff = 0.5
)
#> $accuracy
#> [1] 0.5
#> 
#> $precision
#> [1] 0.5
#> 
#> $recall
#> [1] 0.5
#> 
#> $f1
#> [1] 0.5
#> 
#> $roc_auc
#> [1] 0.75
#> 
#> $pr_auc
#> [1] 0.8333333
#> 
#> $log_loss
#> [1] 0.5108256
#> 
```
