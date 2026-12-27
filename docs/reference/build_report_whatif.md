# Build the what-if tab of the report

Builds the what-if tab of the HTML report: the feature values, the
prediction, the contributions, the partial dependence and the
contributions table of an edited row.

## Usage

``` r
build_report_whatif(explainer, state = list(), pos_label = NULL, ...)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- state:

  selections of the tab: `X_row` (the edited row) or `index` (a stored
  row), and those of
  [`build_report_predictions()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_report_predictions.md)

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
X_row <- explainer$get_X_row(index = explainer$get_index(idx = 3))
X_row$Age <- 60
cards <- rexplainerdashboard:::build_report_whatif(
  explainer = explainer,
  state = list(X_row = X_row)
)
cards[["Feature values"]]
#>                                Feature  Value
#> 1                                  Age     60
#> 2                       PassengerClass      3
#> 3 No_of_siblings_plus_spouses_on_board      3
#> 4                                 Fare 21.075
#> 5                                  Sex   male
```
