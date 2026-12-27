# Build the header of the report

Builds the title and the key facts of the model for the HTML report.

## Usage

``` r
build_report_header(explainer, title, pos_label = NULL)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- title:

  title of the report

- pos_label:

  class (classifiers)

## Value

an htmltools tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
header <- rexplainerdashboard:::build_report_header(
  explainer = explainer,
  title = "Titanic survival"
)
```
