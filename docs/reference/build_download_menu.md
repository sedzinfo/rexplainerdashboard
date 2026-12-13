# Build the Download menu

Builds the Download menu of the navbar: the report of all tabs and of
each tab; a single link for a dashboard of one page.

## Usage

``` r
build_download_menu(tabs)
```

## Arguments

- tabs:

  tabs with a report, from
  [`get_dashboard_tabs()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_dashboard_tabs.md)

## Value

a bslib nav item or nav menu

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
tabs <- rexplainerdashboard:::get_dashboard_tabs(
  tabs = c("importances", "whatif"),
  explainer = explainer
)
menu <- rexplainerdashboard:::build_download_menu(tabs = tabs)
```
