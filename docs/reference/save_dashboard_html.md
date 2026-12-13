# Save a dashboard as HTML

Saves the tabs of a dashboard as one HTML page of plotly figures and
tables.

## Usage

``` r
save_dashboard_html(
  explainer,
  file,
  title = "Model Explainer",
  tabs = NULL,
  index = NULL,
  topx = 10,
  n_dependence = 4,
  cutoff = 0.5,
  pos_label = NULL,
  selfcontained = TRUE,
  ...
)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- file:

  path of the `.html` file to write

- title:

  title of the page

- tabs:

  tabs to save, as the `tabs` of
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md);
  `NULL` for the tabs that fit the explainer

- index:

  row names whose predictions are shown; `NULL` for the rows with the
  lowest, the middle and the highest prediction

- topx:

  number of features in the importance, summary and contribution plots

- n_dependence:

  number of dependence plots, most important features first

- cutoff:

  probability cutoff of the classifier views

- pos_label:

  class to explain (classifiers); `NULL` for the explainer's own

- selfcontained:

  `TRUE`: one file with every script inside (about 4 MB, mostly
  plotly.js); `FALSE`: the scripts go to a folder `<file>_files` next to
  the file

- ...:

  options of the tabs, as in
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md),
  such as `show_metrics` or `no_permutations`

## Value

the path of the file, invisibly

## Details

The R counterpart of `to_html()` and `save_html()` in Python, and the
page that the Download menu of
[`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)
saves. Zoom and hover work; without a server there are no dropdowns or
click links. Each tab is a section: the importances and the feature
descriptions; the performance; the predictions of the rows of `index`;
what if, for the first of them; the SHAP summary and the dependence of
the `n_dependence` most important features; the interactions of the most
important feature; the trees, for the first row of `index` and the first
tree. A tab of your own from
[`build_tab()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_tab.md)
gets an empty list as its selections.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
file <- tempfile(fileext = ".html")
save_dashboard_html(
  explainer = explainer, file = file, title = "Titanic survival",
  tabs = c("importances", "model_summary"), selfcontained = FALSE
)
file.exists(file)
#> [1] TRUE
```
