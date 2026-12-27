# Render a dashboard table

Renders a table in Shiny with the look of the dashboard: striped,
compact and as wide as its card.

## Usage

``` r
render_table(expr, env = parent.frame(), quoted = FALSE, html = FALSE)
```

## Arguments

- expr:

  expression that gives a data frame

- env:

  environment to evaluate `expr` in

- quoted:

  `expr` is already quoted

- html:

  `TRUE` when the cells hold HTML, escaped by the caller, so it is not
  escaped again

## Value

a render function for
[`shiny::tableOutput()`](https://rdrr.io/pkg/shiny/man/renderTable.html)

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(shiny::tableOutput(outputId = "table"))
server <- function(input, output, session) {
  output$table <- rexplainerdashboard:::render_table(
    expr = explainer$report_metrics(cutoff = 0.5)
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
