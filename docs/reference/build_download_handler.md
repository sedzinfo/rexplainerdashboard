# Build a download of the report

Builds the download handler that writes the HTML report of some tabs,
with the current selections of the dashboard.

## Usage

``` r
build_download_handler(
  tabs,
  states,
  explainer,
  pos_label,
  options,
  title,
  filename
)
```

## Arguments

- tabs:

  tabs to write, from [`get_dashboard_tabs()`](get_dashboard_tabs.md)

- states:

  named list of the reactives that the tab servers return

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

- options:

  named list of the options of the tabs, from
  [`get_tab_options()`](get_tab_options.md)

- title:

  title of the report

- filename:

  name of the downloaded file

## Value

a shiny download handler

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
tabs<-rexplainerdashboard:::get_dashboard_tabs(tabs="importances",explainer=explainer)
handler<-rexplainerdashboard:::build_download_handler(tabs=tabs,states=list(),
                                                      explainer=explainer,pos_label=NULL,
                                                      options=list(),title="Titanic",
                                                      filename="importances.html")
```
