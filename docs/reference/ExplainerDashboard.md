# Build a full interactive Shiny dashboard for an explainer

The R/Shiny equivalent of Python's
`ExplainerDashboard(explainer, tabs=[...])`: assembles a `navbarPage` of
tabs (one per composite), with a single positive-class dropdown shared
across every tab (the R port's equivalent of the Python library's
`PosLabelConnector`). The dropdown's value is passed to the explainer's
methods, never stored in it, so several users can open the same app at
once.

## Usage

``` r
ExplainerDashboard(
  explainer,
  tabs = NULL,
  title = "Model Explainer",
  bootstrap = NULL,
  simple = FALSE
)
```

## Arguments

- explainer:

  a ClassifierExplainer/RegressionExplainer from
  [`build_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md)

- tabs:

  character vector of tab identifiers to include, in order. One or more
  of `"importances"`, `"model_summary"`, `"contributions"`, `"whatif"`,
  `"shap_dependence"`, `"interactions"`, `"decision_trees"`. Defaults to
  all tabs applicable to the explainer: `"model_summary"` needs `y`,
  `"interactions"` an xgboost, ranger or randomForest model and
  `"decision_trees"` a tree ensemble.

- title:

  dashboard title shown in the navbar

- bootstrap:

  a
  [`bslib::bs_theme()`](https://rstudio.github.io/bslib/reference/bs_theme.html)
  object; `NULL` for
  [`dashboard_theme()`](https://sedzinfo.github.io/rexplainerdashboard/reference/dashboard_theme.md)

- simple:

  one page with the main views instead of tabs (Python's `simple=True`)

## Value

a `shiny.appobj` - run it with
[`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html), or just
print/auto-print it
