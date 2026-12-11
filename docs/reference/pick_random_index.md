# Pick a random row within the filters

Picks a random row name within the filters of the row selector.

## Usage

``` r
pick_random_index(explainer, filter_labels = NULL, filter_y = NULL)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- filter_labels:

  observed labels to choose from (classifiers)

- filter_y:

  lowest and highest observed value (regression)

## Value

row name

## Details

The filters are the observed labels for a classifier and a range of
observed values for regression. When no row matches, it stops with an
error.

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
rexplainerdashboard:::pick_random_index(explainer=explainer,filter_labels="Survived")
#> [1] "Andrews, Miss. Kornelia Theodosia"
```
