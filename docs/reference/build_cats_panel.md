# Build a panel for categorical features

Builds a panel that is shown only while a categorical feature is chosen.

## Usage

``` r
build_cats_panel(ns, explainer, inputs, ...)
```

## Arguments

- ns:

  namespace function of the module

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- inputs:

  ids of the feature dropdowns that show the panel, without the
  namespace

- ...:

  content of the panel

## Value

a
[`shiny::conditionalPanel()`](https://rdrr.io/pkg/shiny/man/conditionalPanel.html)

## Details

The browser shows or hides the panel at once, without asking the server.

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
rexplainerdashboard:::build_cats_panel(ns=shiny::NS("dependence"),explainer=explainer,
                                       inputs="col",shiny::p("Sex is chosen"))
#> <div class="shiny-panel-conditional" data-display-if="[&quot;Sex&quot;].indexOf(input.col)&gt;=0" data-ns-prefix="dependence-">
#>   <p>Sex is chosen</p>
#> </div>
```
