# Build a section of the report

Builds a section of the HTML report: a heading, an optional note and
table, and a grid of figures.

## Usage

``` r
build_report_section(heading, figures, table = NULL, note = NULL)
```

## Arguments

- heading:

  heading of the section

- figures:

  list of plotly figures

- table:

  data frame to show above the figures; `NULL` for none

- note:

  text under the heading; `NULL` for none

## Value

an htmltools tag

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
figures<-list(explainer$plot_importances(kind="shap"))
section<-rexplainerdashboard:::build_report_section(heading="Feature importances",
                                                    figures=figures)
```
