# Normalize the metrics to show

Turns the `show_metrics` argument into a named list of metric names and
functions.

## Usage

``` r
normalize_show_metrics(show_metrics, available)
```

## Arguments

- show_metrics:

  `NULL`, a character vector, or a list of metric names and functions

- available:

  names of the metrics of the explainer

## Value

named list: name shown -\> metric name or function; `NULL` for all
metrics

## Details

A name picks a metric of the explainer, and a name in the list renames
it, as in `list(AUC="roc_auc")`. A function is a metric of your own,
named by its name in the list or "custom_1", "custom_2" and so on.

## Examples

``` r
rexplainerdashboard:::normalize_show_metrics(show_metrics=list("f1",AUC="roc_auc",
                                                                function(y,p) mean(y==p)),
                                              available=c("accuracy","f1","roc_auc"))
#> $f1
#> [1] "f1"
#> 
#> $AUC
#> [1] "roc_auc"
#> 
#> $custom_1
#> function (y, p) 
#> mean(y == p)
#> <environment: 0x00000207e02111f8>
#> 
```
