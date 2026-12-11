# Build the values against a feature UI

Builds the UI of the plot of the observed, predicted or residual values
against a feature.

## Usage

``` r
mod_regression_vs_col_ui(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  a `RegressionExplainer`

## Value

a shiny tag list

## Examples

``` r
explainer<-build_demo_explainer(type="regression")
ui<-bslib::page_fluid(mod_regression_vs_col_ui(id="vscol",explainer=explainer))
server<-function(input,output,session) {
  mod_regression_vs_col_server(id="vscol",explainer=explainer)
}
if(interactive()) shiny::shinyApp(ui=ui,server=server)
```
