# Build the dependence tab of the report

Builds the dependence tab of the HTML report: the SHAP summary and the
SHAP dependence plots.

## Usage

``` r
build_report_dependence(explainer, state = list(), pos_label = NULL, ...)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- state:

  selections of the tab: `summary_type`, `depth` and `summary_index` of
  the summary; `col` (one or more features), `color_col` ("None" for no
  color, `NULL` for the strongest interaction), `index`,
  `remove_outliers`, `cats_topx` and `cats_sort` of the dependence plots

- pos_label:

  class (classifiers)

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)

## Value

named list of plotly figures, one card each

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
state <- list(summary_type = "aggregate", col = c("Age", "Fare"))
cards <- rexplainerdashboard:::build_report_dependence(
  explainer = explainer,
  state = state
)
names(cards)
#> [1] "SHAP summary"            "SHAP dependence of Age"  "SHAP dependence of Fare"
```
