# Save a dashboard as HTML

Saves the main views of an explainer as plotly figures in one HTML page.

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

  a `ClassifierExplainer` or `RegressionExplainer`

- file:

  path of the `.html` file to write

- title:

  title of the page

- index:

  row names whose contributions are shown; `NULL` for the rows with the
  lowest, the middle and the highest prediction

- topx:

  number of features in the importance and contribution plots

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

## Value

the path of the file, invisibly

## Details

The R counterpart of `to_html()` and `save_html()` in Python. Zoom and
hover work; without a server there are no dropdowns or click links.

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
file<-tempfile(fileext=".html")
save_dashboard_html(explainer=explainer,file=file,title="Titanic survival",selfcontained=FALSE)
file.exists(file)
#> [1] TRUE
```
