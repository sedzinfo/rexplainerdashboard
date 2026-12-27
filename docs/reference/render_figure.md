# Render a dashboard figure

Renders a plotly figure in Shiny with the look of the dashboard.

## Usage

``` r
render_figure(expr, env = parent.frame(), quoted = FALSE)
```

## Arguments

- expr:

  expression that gives a plotly figure

- env:

  environment to evaluate `expr` in

- quoted:

  `expr` is already quoted

## Value

a render function for
[`plotly::plotlyOutput()`](https://rdrr.io/pkg/plotly/man/plotly-shiny.html)

## Details

The counterpart of
[`plotly::renderPlotly()`](https://rdrr.io/pkg/plotly/man/plotly-shiny.html):
the figure goes through
[`style_dashboard_figure()`](https://sedzinfo.github.io/rexplainerdashboard/reference/style_dashboard_figure.md)
first.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
ui <- bslib::page_fluid(plotly::plotlyOutput(outputId = "plot"))
server <- function(input, output, session) {
  output$plot <- rexplainerdashboard:::render_figure(
    explainer$plot_importances(kind = "shap")
  )
}
if (interactive()) shiny::shinyApp(ui = ui, server = server)
```
