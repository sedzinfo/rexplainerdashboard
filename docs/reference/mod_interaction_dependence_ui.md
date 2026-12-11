# Build the interaction dependence UI

Builds the UI of the SHAP interaction dependence plot: two features and
a plot.

## Usage

``` r
mod_interaction_dependence_ui(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of an xgboost, ranger or randomForest model

## Value

a shiny tag list

## Examples

``` r
explainer<-build_demo_explainer(type="classifier",model="xgboost")
ui<-bslib::page_fluid(mod_interaction_dependence_ui(id="dependence",explainer=explainer))
server<-function(input,output,session) {
  mod_interaction_dependence_server(id="dependence",explainer=explainer)
}
if(interactive()) shiny::shinyApp(ui=ui,server=server)
```
