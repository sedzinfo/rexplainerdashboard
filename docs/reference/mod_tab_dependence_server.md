# Run the dependence tab server

Runs the dependence tab: a click in the SHAP summary shows that feature
in the dependence plot.

## Usage

``` r
mod_tab_dependence_server(id, explainer, pos_label = NULL, ...)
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
shiny::testServer(app=mod_tab_dependence_server,args=list(explainer=explainer),expr={
  session$setInputs("summary-summary_type"="detailed","summary-depth"=5,"dependence-col"="Age",
                    "dependence-color_col"="Sex")
  # the dependence plot, as plotly JSON
  json<-output[["dependence-plot"]]
})
```
