# Build the SHAP summary UI

Builds the UI of the SHAP summary: the summary type, the number of
features and a plot.

## Usage

``` r
mod_shap_summary_ui(id, explainer)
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
ui<-bslib::page_fluid(mod_shap_summary_ui(id="summary",explainer=explainer))
server<-function(input,output,session) {
  mod_shap_summary_server(id="summary",explainer=explainer)
}
if(interactive()) shiny::shinyApp(ui=ui,server=server)
```
