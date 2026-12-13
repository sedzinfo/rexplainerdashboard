# Build the regression performance of the report

Builds the performance tab of a regression model for the HTML report:
the metrics, the predicted against observed values, the residuals and
the values against one feature.

## Usage

``` r
build_report_regression_performance(
  explainer,
  state = list(),
  pos_label = NULL,
  ...
)
```

## Arguments

- explainer:

  a `RegressionExplainer`

- state:

  selections of the tab: `log_x` and `log_y`; `residuals_vs` and
  `residuals_kind`; `col`, `display`, `winsor`, `points`, `cats_topx`
  and `cats_sort` of the plot against a feature

- pos_label:

  not used; every report function takes the same arguments

- ...:

  options of the tabs, see
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  this tab uses `show_metrics`

## Value

named list of plotly figures and data frames, one card each

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
cards <- rexplainerdashboard:::build_report_regression_performance(
  explainer = explainer,
  state = list(col = "Age")
)
names(cards)
#> [1] "Performance"                "Predicted against observed" "Residuals"                  "Against Age"               
```
