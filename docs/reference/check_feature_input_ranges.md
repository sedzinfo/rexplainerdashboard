# Check the ranges of the what-if inputs

Checks that `feature_input_ranges` gives numeric features a lowest and a
highest value, and stops with an error otherwise.

## Usage

``` r
check_feature_input_ranges(explainer, feature_input_ranges)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- feature_input_ranges:

  named list: numeric feature -\> its lowest and highest value

## Value

`NULL`, invisibly

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
rexplainerdashboard:::check_feature_input_ranges(explainer=explainer,
                                                 feature_input_ranges=list(Age=c(0,100)))
```
