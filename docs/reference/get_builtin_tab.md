# Get a built-in tab

Gets one of the tabs of the package as a tab of
[`build_tab()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_tab.md),
with its UI, server and report.

## Usage

``` r
get_builtin_tab(tab_id, explainer)
```

## Arguments

- tab_id:

  name of the tab, such as "importances"; "simple" for the page of
  `run_app(simple=TRUE)`

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

## Value

a list of class `dashboard_tab`, with the heading of the tab in the
report as `heading`

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
tab <- rexplainerdashboard:::get_builtin_tab(
  tab_id = "importances",
  explainer = explainer
)
tab$heading
#> [1] "Feature importances"
```
