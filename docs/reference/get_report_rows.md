# Get the rows of the report

Gets the rows with the lowest, the middle and the highest prediction,
for the report.

## Usage

``` r
get_report_rows(explainer, pos_label = NULL)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- pos_label:

  class (classifiers)

## Value

row names

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
rexplainerdashboard:::get_report_rows(explainer=explainer)
#> [1] "Sage, Mr. George John Jr"        "Hood, Mr. Ambrose Jr"           
#> [3] "Burns, Miss. Elizabeth Margaret"
```
