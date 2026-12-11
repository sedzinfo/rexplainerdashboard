# Build the what-if tab UI

Builds the UI of the what-if tab: a row to start from, the feature
values to change, the prediction, the contributions and the partial
dependence.

## Usage

``` r
mod_tab_whatif_ui(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

## Value

a shiny tag list

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
tab<-mod_tab_whatif_ui(id="whatif",explainer=explainer)
ui<-bslib::page_fluid(theme=get_dashboard_theme(),tab)
server<-function(input,output,session) {
  mod_tab_whatif_server(id="whatif",explainer=explainer)
}
if(interactive()) shiny::shinyApp(ui=ui,server=server)
```
