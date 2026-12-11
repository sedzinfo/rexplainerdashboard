# Build the calibration UI

Builds the UI of the calibration plot: a slider of the bin size and a
plot.

## Usage

``` r
mod_precision_ui(id)
```

## Arguments

- id:

  module id

## Value

a shiny tag list

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
ui<-bslib::page_fluid(mod_precision_ui(id="precision"))
server<-function(input,output,session) {
  mod_precision_server(id="precision",explainer=explainer,cutoff=shiny::reactive(0.5))
}
if(interactive()) shiny::shinyApp(ui=ui,server=server)
```
