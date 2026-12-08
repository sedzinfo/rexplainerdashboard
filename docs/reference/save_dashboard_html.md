# Save a static HTML report of an explainer

The R counterpart of Python's
`ExplainerDashboard.to_html()`/`save_html()`: one HTML page with the
main views of the dashboard as plotly figures. Zoom and hover work;
there is no server, so there are no dropdowns or click links.

## Usage

``` r
save_dashboard_html(
  explainer,
  file,
  title = "Model Explainer",
  index = NULL,
  topx = 10,
  n_dependence = 4,
  cutoff = 0.5,
  pos_label = NULL,
  selfcontained = TRUE
)
```

## Arguments

- explainer:

  a ClassifierExplainer or RegressionExplainer

- file:

  path of the `.html` file to write

- title:

  page title

- index:

  row names whose contributions are shown; default: the rows with the
  lowest, the middle and the highest prediction

- topx:

  number of features in the importance and contribution plots

- n_dependence:

  number of dependence plots (most important features first)

- cutoff:

  probability cutoff of the classifier views

- pos_label:

  class to explain (classifiers); default: the explainer's own

- selfcontained:

  `TRUE`: one file with every script inside (about 4 MB, mostly
  plotly.js). `FALSE`: the scripts go to a folder `<file>_files` next to
  the file.

## Value

the path of the file, invisibly
