# Get the default tabs

Gets the tabs that fit an explainer, for when `tabs` is not given.

## Usage

``` r
get_default_tabs(explainer)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

## Value

character vector of tab ids

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
rexplainerdashboard:::get_default_tabs(explainer=explainer)
#> [1] "importances"     "model_summary"   "contributions"   "whatif"         
#> [5] "shap_dependence"
```
