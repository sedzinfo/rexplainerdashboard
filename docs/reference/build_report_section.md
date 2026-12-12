# Build a section of the report

Builds a section of the HTML report: a heading and a grid of cards.

## Usage

``` r
build_report_section(heading, content)
```

## Arguments

- heading:

  heading of the section

- content:

  what a report function returns: plotly figures, data frames,
  htmlwidgets or htmltools tags, alone or in a list; the names of the
  list are the titles of the cards

## Value

an htmltools tag

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
content<-list("SHAP importances"=explainer$plot_importances(kind="shap"))
section<-rexplainerdashboard:::build_report_section(heading="Feature importances",
                                                    content=content)
```
