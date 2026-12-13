# Get the tabs of a dashboard

Gets the tabs of a dashboard from the `tabs` of
[`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md):
names of built-in tabs and tabs from
[`build_tab()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_tab.md).

## Usage

``` r
get_dashboard_tabs(tabs, explainer)
```

## Arguments

- tabs:

  character vector of tab names, a tab from
  [`build_tab()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_tab.md),
  a list of both, or `NULL` for the tabs that fit the explainer

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

## Value

list of tabs of class `dashboard_tab`

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
tabs <- rexplainerdashboard:::get_dashboard_tabs(
  tabs = c("importances", "whatif"),
  explainer = explainer
)
vapply(tabs, function(tab) tab$title, character(1))
#> [1] "Importances" "What if"    
```
