# Build the SHAP dependence UI

Builds the UI of the SHAP dependence plot: a feature, a feature for the
color and a plot.

## Usage

``` r
mod_shap_dependence_ui(id, explainer)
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
ui<-bslib::page_fluid(mod_shap_dependence_ui(id="dependence",explainer=explainer))
server<-function(input,output,session) {
  mod_shap_dependence_server(id="dependence",explainer=explainer)
}
if(interactive()) shiny::shinyApp(ui=ui,server=server)
```
