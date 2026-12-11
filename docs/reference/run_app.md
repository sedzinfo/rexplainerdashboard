# Run the explainer dashboard

Builds the Shiny app of the dashboard, which runs when printed: one tab
per view and one class selector for every tab.

## Usage

``` r
run_app(
  explainer,
  tabs = NULL,
  title = "Model Explainer",
  bootstrap = NULL,
  simple = FALSE
)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer` from
  [`build_explainer()`](build_explainer.md)

- tabs:

  tabs to show, in order: "importances", "model_summary",
  "contributions", "whatif", "shap_dependence", "interactions" and
  "decision_trees"; `NULL` for the tabs that fit the explainer:
  "model_summary" needs `y`, "interactions" an xgboost, ranger or
  randomForest model, and "decision_trees" a tree model

- title:

  title in the navbar

- bootstrap:

  a
  [`bslib::bs_theme()`](https://rstudio.github.io/bslib/reference/bs_theme.html);
  `NULL` for [`get_dashboard_theme()`](get_dashboard_theme.md)

- simple:

  one page with the main views instead of tabs, as `simple=True` in
  Python

## Value

a Shiny app object; printing it runs the app, as does
[`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html)

## Details

The R counterpart of `ExplainerDashboard(explainer, tabs=[...])` in
Python. The class selector at the right of the navbar is passed to the
methods of the explainer, never stored in it, so several users can open
the same app at once.

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
app<-run_app(explainer=explainer,title="Titanic survival")
if(interactive()) app
```
