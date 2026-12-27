# Build the importances of the report

Builds the importances tab of the HTML report: the SHAP and permutation
importances and the feature descriptions.

## Usage

``` r
build_report_importances(explainer, state = list(), pos_label = NULL, ...)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- state:

  selections of the tab: `depth`, and `sort` of the descriptions

- pos_label:

  class (classifiers)

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  this tab uses `no_permutations`

## Value

named list of plotly figures and data frames, one card each

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
cards <- rexplainerdashboard:::build_report_importances(
  explainer = explainer,
  state = list(depth = 4)
)
names(cards)
#> [1] "SHAP importances"        "Permutation importances" "Feature descriptions"   
```
