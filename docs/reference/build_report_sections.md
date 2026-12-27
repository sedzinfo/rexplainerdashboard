# Build the sections of the report

Builds one section of the HTML report for each tab that has a report
function.

## Usage

``` r
build_report_sections(
  tabs,
  states,
  explainer,
  pos_label = NULL,
  options = list(),
  progress = FALSE
)
```

## Arguments

- tabs:

  tabs, from
  [`get_dashboard_tabs()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_dashboard_tabs.md)

- states:

  named list of the selections of the tabs, by tab id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- pos_label:

  class (classifiers)

- options:

  named list of the options of the tabs, from
  [`get_tab_options()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_tab_options.md)

- progress:

  `TRUE` to move the progress bar of the dashboard after each tab

## Value

list of htmltools tags

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
tabs <- rexplainerdashboard:::get_dashboard_tabs(
  tabs = "importances",
  explainer = explainer
)
sections <- rexplainerdashboard:::build_report_sections(
  tabs = tabs, states = list(),
  explainer = explainer
)
```
