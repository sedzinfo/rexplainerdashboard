# Get the selections of a saved report

Gets the selections of every built-in tab for
[`save_dashboard_html()`](https://sedzinfo.github.io/rexplainerdashboard/reference/save_dashboard_html.md):
the rows, the number of features and the dependence plots.

## Usage

``` r
get_report_states(
  explainer,
  index,
  topx = 10,
  n_dependence = 4,
  pos_label = NULL
)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- index:

  row names whose predictions are shown

- topx:

  number of features in the importance, summary and contribution plots

- n_dependence:

  number of dependence plots, most important features first

- pos_label:

  class (classifiers)

## Value

named list with the selections of each tab, by tab id

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
index <- rexplainerdashboard:::get_report_rows(explainer = explainer)
str(rexplainerdashboard:::get_report_states(
  explainer = explainer,
  index = index
))
#> List of 8
#>  $ importances    :List of 1
#>   ..$ depth: num 10
#>  $ model_summary  : list()
#>  $ contributions  :List of 2
#>   ..$ index: chr [1:3] "Sage, Mr. George John Jr" "Hood, Mr. Ambrose Jr" "Burns, Miss. Elizabeth Margaret"
#>   ..$ depth: num 10
#>  $ whatif         :List of 2
#>   ..$ index: chr "Sage, Mr. George John Jr"
#>   ..$ depth: num 10
#>  $ shap_dependence:List of 3
#>   ..$ summary_type: chr "detailed"
#>   ..$ depth       : num 10
#>   ..$ col         : chr [1:4] "Sex" "PassengerClass" "No_of_siblings_plus_spouses_on_board" "Fare"
#>  $ interactions   :List of 1
#>   ..$ depth: num 10
#>  $ decision_trees :List of 1
#>   ..$ index: chr "Sage, Mr. George John Jr"
#>  $ simple         :List of 3
#>   ..$ row          : chr "Sage, Mr. George John Jr"
#>   ..$ depth        : num 10
#>   ..$ depth_contrib: num 10
```
