# Run the importances tab server

Runs the importances tab: the feature importances and the feature
descriptions.

## Usage

``` r
mod_tab_importances_server(id, explainer, pos_label = NULL, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

- ...:

  not used; every tab server takes the same arguments

## Value

nothing useful; the modules of the tab fill its outputs

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
shiny::testServer(app=mod_tab_importances_server,args=list(explainer=explainer),expr={
  session$setInputs("importances-kind"="shap","importances-depth"=5,"descriptions-sort"="shap")
  # the plot, as plotly JSON
  json<-output[["importances-plot"]]
})
```
