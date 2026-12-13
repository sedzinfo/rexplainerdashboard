# Build the interactions tab of the report

Builds the interactions tab of the HTML report: the interaction summary
of one feature and the interaction dependence of one pair, both ways.

## Usage

``` r
build_report_interactions(explainer, state = list(), pos_label = NULL, ...)
```

## Arguments

- explainer:

  an explainer with SHAP interaction values

- state:

  selections of the tab: `summary_col`, `summary_type`, `depth` and
  `summary_index` of the summary; `col`, `interact_col`, `index`,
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
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
cards <- rexplainerdashboard:::build_report_interactions(
  explainer = explainer,
  state = list(summary_col = "Sex")
)
names(cards)
#> [1] "Interactions of Sex"                    "Interaction of Sex with PassengerClass" "Interaction of PassengerClass with Sex"
```
