# Build the what-if inputs UI

Builds the UI of the what-if editor: an input per feature and a control
to load the values of a row.

## Usage

``` r
mod_feature_input_ui(id, explainer, n_cols = 3)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- n_cols:

  number of columns of inputs

## Value

a shiny tag list

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
ui<-bslib::page_fluid(mod_feature_input_ui(id="features",explainer=explainer,n_cols=3))
server<-function(input,output,session) {
  mod_feature_input_server(id="features",explainer=explainer)
}
if(interactive()) shiny::shinyApp(ui=ui,server=server)
```
