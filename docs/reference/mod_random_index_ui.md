# Build the row selector UI

Builds the UI of the row selector: a dropdown of row names, a "Random"
button and filters.

## Usage

``` r
mod_random_index_ui(id, explainer, label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- label:

  label of the dropdown; `NULL` for the `index_name` of the explainer

## Value

a shiny tag list

## Details

The filters are a multiselect of the observed classes for a classifier,
and a range of the observed values for regression.

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
ui<-bslib::page_fluid(mod_random_index_ui(id="index",explainer=explainer))
server<-function(input,output,session) {
  mod_random_index_server(id="index",explainer=explainer)
}
if(interactive()) shiny::shinyApp(ui=ui,server=server)
```
