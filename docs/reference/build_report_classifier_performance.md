# Build the classifier performance of the report

Builds the performance tab of a classifier for the HTML report: the
metrics, the confusion matrix and the curves at one cutoff.

## Usage

``` r
build_report_classifier_performance(
  explainer,
  state = list(),
  pos_label = NULL,
  ...
)
```

## Arguments

- explainer:

  a `ClassifierExplainer`

- state:

  selections of the tab: `cutoff`; `percentage`, `normalize` and
  `all_classes` of the confusion matrix; `binning`, `bin_size`,
  `quantiles` and `multiclass` of the calibration;
  `classification_percentage`; `lift_percentage` and `wizard` of the
  lift curve

- pos_label:

  class

- ...:

  options of the tabs, see [`run_app()`](run_app.md); this tab uses
  `cutoff` and `show_metrics`

## Value

named list of plotly figures and data frames, one card each

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
cards<-rexplainerdashboard:::build_report_classifier_performance(explainer=explainer,
                                                                 state=list(cutoff=0.4))
names(cards)
#> [1] "Performance at cutoff 0.4" "Confusion matrix"         
#> [3] "ROC curve"                 "Precision-recall curve"   
#> [5] "Calibration"               "Classification"           
#> [7] "Lift curve"                "Cumulative precision"     
```
