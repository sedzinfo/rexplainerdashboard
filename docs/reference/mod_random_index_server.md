# Run the row selector server

Runs the row selector and returns the chosen row name.

## Usage

``` r
mod_random_index_server(id, explainer)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

## Value

reactive of the row name

## Details

The dropdown gets its choices from the server, so it stays quick with
many rows. "Random" picks a row within the filters, or shows a notice
when no row matches.

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
shiny::testServer(app=mod_random_index_server,args=list(explainer=explainer),expr={
  session$setInputs(index="Palsson, Master. Gosta Leonard")
  session$returned()
})
```
