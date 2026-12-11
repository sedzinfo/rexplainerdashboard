# Run the trees tab server

Runs the trees tab: a click on the bar of a tree shows its decision path
and its diagram.

## Usage

``` r
mod_tab_trees_server(id, explainer, pos_label = NULL, ...)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of a tree model; other explainers get an empty tab

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

- ...:

  not used; every tab server takes the same arguments

## Value

nothing useful; the modules of the tab fill its outputs

## Examples

``` r
explainer<-build_demo_explainer(type="classifier",model="xgboost")
shiny::testServer(app=mod_tab_trees_server,args=list(explainer=explainer),expr={
  session$setInputs("index-index"=explainer$get_index(idx=3))
  # the decision path, as HTML
  html<-output[["path_table-table"]]
})
```
