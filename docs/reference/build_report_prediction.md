# Build the cards of one prediction

Builds the cards of one row for the HTML report: the prediction, the
contributions, the partial dependence and the contributions table.

## Usage

``` r
build_report_prediction(
  explainer,
  state,
  pos_label,
  options,
  index = NULL,
  X_row = NULL,
  label = NULL
)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- state:

  selections of the tab, see
  [`build_report_predictions()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_report_predictions.md)

- pos_label:

  class (classifiers)

- options:

  named list of the options of the tabs, from
  [`get_tab_options()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_tab_options.md)

- index:

  row name; or give `X_row`

- X_row:

  data frame with one row of encoded features

- label:

  text after the title of each card, such as the row name; `NULL` for
  none

## Value

named list of plotly figures and data frames, one card each

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
cards <- rexplainerdashboard:::build_report_prediction(
  explainer = explainer, state = list(),
  pos_label = NULL, options = list(),
  index = explainer$get_index(idx = 2)
)
names(cards)
#> [1] "Prediction"                           "Contributions"                        "Partial dependence of PassengerClass" "Contributions table"                 
```
