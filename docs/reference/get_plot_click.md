# Get the last click on a plot

Gets the last click on the plotly plot of a source id.

## Usage

``` r
get_plot_click(source, session)
```

## Arguments

- source:

  plotly source id of the plot

- session:

  shiny session

## Value

data frame of the clicked point, or `NULL` before a click

## Details

Read it only once the plot has been drawn: plotly warns, after the
flush, about a click source whose plot does not exist yet, which is the
case for every plot on a tab that has not been opened.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_shap_summary_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(summary_type = "aggregate", depth = 5)
    json <- output$plot
    rexplainerdashboard:::get_plot_click(
      source = session$ns("plot"),
      session = session
    )
  }
)
```
