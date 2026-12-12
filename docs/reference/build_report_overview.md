# Build the overview page of the report

Builds the page of `run_app(simple=TRUE)` for the HTML report: the
performance, the SHAP summary and dependence, and one prediction.

## Usage

``` r
build_report_overview(explainer, state = list(), pos_label = NULL, ...)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- state:

  selections of the page: `cutoff`, `percentage` and `normalize`
  (classifiers); `log_x`, `log_y`, `residuals_vs` and `residuals_kind`
  (regression); those of
  [`build_report_dependence()`](build_report_dependence.md); `row`,
  `depth_contrib`, `sort` and `orientation` of the prediction

- pos_label:

  class (classifiers)

- ...:

  options of the tabs, see [`run_app()`](run_app.md); this page uses
  `cutoff` and `orientation`

## Value

named list of plotly figures and data frames, one card each

## Examples

``` r
explainer<-build_demo_explainer(type="regression")
cards<-rexplainerdashboard:::build_report_overview(explainer=explainer)
names(cards)
#> [1] "Predicted against observed"                   
#> [2] "Residuals"                                    
#> [3] "SHAP summary"                                 
#> [4] "SHAP dependence of PassengerClass"            
#> [5] "Prediction (row Nysveen, Mr. Johan Hansen)"   
#> [6] "Contributions (row Nysveen, Mr. Johan Hansen)"
```
