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
  simple = FALSE,
  download = TRUE,
  logins = NULL,
  ...
)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer` from
  [`build_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md)

- tabs:

  tabs to show, in order: the names "importances", "model_summary",
  "contributions", "whatif", "shap_dependence", "interactions" and
  "decision_trees", and tabs of your own from
  [`build_tab()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_tab.md),
  in a list; `NULL` for the tabs that fit the explainer: "model_summary"
  needs `y`, "interactions" an xgboost, ranger or randomForest model (or
  interaction values from `set_shap_interaction_values()`), and
  "decision_trees" a tree model

- title:

  title in the navbar

- bootstrap:

  a
  [`bslib::bs_theme()`](https://rstudio.github.io/bslib/reference/bs_theme.html);
  `NULL` for
  [`get_dashboard_theme()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_dashboard_theme.md)

- simple:

  one page with the main views instead of tabs, as `simple=True` in
  Python

- download:

  `TRUE` for the Download menu in the navbar

- logins:

  `NULL` for none, or who may open the dashboard: one pair
  `c("username","password")` or a list of pairs

- ...:

  options of the tabs, by name, as the `**kwargs` of Python:

  - `cutoff`: start of the cutoff of a classifier (0.5)

  - `show_metrics`: the metrics of the performance tables, in order (see
    `compute_metrics()`)

  - `no_permutations`: `TRUE` for SHAP importances only

  - `orientation`: "horizontal" or "vertical" bars of the contributions

  - `feature_filters`: the rows that "Random" picks from (see
    `get_random_index()`)

  - `n_cols`, `input_features`, `hide_features`, `sort_features`,
    `fill_row_first`, `feature_input_ranges` and `round`: the inputs of
    the what-if tab (see
    [`mod_feature_input_ui()`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_feature_input_ui.md))

## Value

a Shiny app object; printing it runs the app, as does
[`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html)

## Details

The R counterpart of `ExplainerDashboard(explainer, tabs=[...])` in
Python. The class selector at the right of the navbar is passed to the
methods of the explainer, never stored in it, so several users can open
the same app at once.

The Download menu saves an HTML report of all tabs or of one tab, with
the current selections: the row, the cutoff, the features (see
[`save_dashboard_html()`](https://sedzinfo.github.io/rexplainerdashboard/reference/save_dashboard_html.md)).

With `logins`, the browser asks for a username and a password before the
dashboard opens (basic authentication, as `logins` in Python). Basic
authentication sends the password as plain text, so serve such a
dashboard over HTTPS.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
app <- run_app(
  explainer = explainer, title = "Titanic survival", cutoff = 0.4,
  hide_features = "No_of_siblings_plus_spouses_on_board"
)
if (interactive()) app
# a username and a password first
app <- run_app(
  explainer = explainer,
  logins = list(c("ann", "secret-1"), c("bob", "secret-2"))
)
```
