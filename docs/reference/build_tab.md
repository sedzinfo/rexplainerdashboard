# Build a tab of your own

Builds a tab for
[`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)
from a UI function, a server function and a function that puts the tab
in the HTML report.

## Usage

``` r
build_tab(title, ui, server = NULL, report = NULL, id = NULL)
```

## Arguments

- title:

  title of the tab in the navbar

- ui:

  function that builds the UI of the tab, such as
  [`mod_tab_importances_ui()`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_tab_importances_ui.md)

- server:

  function that runs the server of the tab, such as
  [`mod_tab_importances_server()`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_tab_importances_server.md);
  `NULL` for none

- report:

  function that builds the tab for the HTML report; `NULL` to leave the
  tab out of the report

- id:

  module id of the tab: a letter, then letters, digits and `_`; `NULL`
  to make it from the title

## Value

a list of class `dashboard_tab`

## Details

The R counterpart of a tab made of an `ExplainerComponent` in Python.
The dashboard calls `ui(id=,explainer=)` and
`server(id=,explainer=,pos_label=)`, where `pos_label` is a reactive of
the chosen class; functions with `...` also get the options of
[`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md).
The server can return a reactive of a list: the selections of the tab.
The Download menu passes them to `report(explainer=,state=,pos_label=)`,
where `pos_label` is the class itself. `report` returns plotly figures,
data frames or htmltools tags, alone or in a list: each one becomes a
card of the report, with its name in the list as the title.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- function(id, explainer) {
  plotly::plotlyOutput(shiny::NS(id, "plot"))
}
server <- function(id, explainer, pos_label) {
  shiny::moduleServer(id, function(input, output, session) {
    output$plot <- plotly::renderPlotly(
      explainer$plot_roc_auc(pos_label = pos_label())
    )
  })
}
report <- function(explainer, state, pos_label) {
  list("ROC curve" = explainer$plot_roc_auc(pos_label = pos_label))
}
tab <- build_tab(
  title = "ROC curve",
  ui = ui,
  server = server,
  report = report
)
app <- run_app(explainer = explainer, tabs = list("importances", tab))
if (interactive()) app
```
