# Build the predictions of the report

Builds the predictions tab of the HTML report: for each row, the
prediction, the contributions, the partial dependence and the
contributions table.

## Usage

``` r
build_report_predictions(explainer, state = list(), pos_label = NULL, ...)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- state:

  selections of the tab: `index` (one or more rows); `depth`, `sort` and
  `orientation` of the contributions; `pdp_col`, `sample`, `gridpoints`,
  `n_ice`, `drop_na` and `pdp_sort` of the partial dependence

- pos_label:

  class (classifiers)

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  this tab uses `orientation`

## Value

named list of plotly figures and data frames, one card each

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
state <- list(index = explainer$get_index(idx = 3), depth = 5)
cards <- rexplainerdashboard:::build_report_predictions(
  explainer = explainer,
  state = state
)
names(cards)
#> [1] "Prediction (row Palsson, Master. Gosta Leonard)"                "Contributions (row Palsson, Master. Gosta Leonard)"             "Partial dependence of Sex (row Palsson, Master. Gosta Leonard)"
#> [4] "Contributions table (row Palsson, Master. Gosta Leonard)"      
```
