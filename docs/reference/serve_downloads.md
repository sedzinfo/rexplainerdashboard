# Serve the downloads

Serves the links of the Download menu: the report of all tabs and of
each tab, with the current selections.

## Usage

``` r
serve_downloads(output, tabs, states, explainer, pos_label, options, title)
```

## Arguments

- output:

  `output` of the dashboard server

- tabs:

  tabs with a report, from
  [`get_dashboard_tabs()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_dashboard_tabs.md)

- states:

  named list of the reactives that the tab servers return

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

- options:

  named list of the options of the tabs, from
  [`get_tab_options()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_tab_options.md)

- title:

  title of the dashboard

## Value

`NULL`, invisibly

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
tabs <- rexplainerdashboard:::get_dashboard_tabs(
  tabs = "importances",
  explainer = explainer
)
server <- function(input, output, session) {
  rexplainerdashboard:::serve_downloads(
    output = output, tabs = tabs, states = list(),
    explainer = explainer, pos_label = NULL,
    options = list(), title = "Titanic"
  )
}
shiny::testServer(app = server, expr = {
  # the path of the report
  file <- output$download_all
})
```
