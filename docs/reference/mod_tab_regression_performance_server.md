# Run the regression performance tab server

Runs the performance tab of a regression model.

## Usage

``` r
mod_tab_regression_performance_server(id, explainer, ...)
```

## Arguments

- id:

  module id

- explainer:

  a `RegressionExplainer`

- ...:

  not used; every tab server takes the same arguments

## Value

nothing useful; the modules of the tab fill its outputs

## Examples

``` r
explainer<-build_demo_explainer(type="regression")
shiny::testServer(app=mod_tab_regression_performance_server,args=list(explainer=explainer),
                  expr={
                    session$setInputs("residuals-vs"="actual","residuals-kind"="difference")
                    # the residuals plot, as plotly JSON
                    json<-output[["residuals-plot"]]
                  })
```
