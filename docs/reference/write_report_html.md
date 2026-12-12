# Write the report

Writes the HTML report: the title, the key facts of the model and the
sections.

## Usage

``` r
write_report_html(
  sections,
  file,
  title,
  explainer,
  pos_label = NULL,
  selfcontained = TRUE
)
```

## Arguments

- sections:

  list of sections, from
  [`build_report_sections()`](build_report_sections.md)

- file:

  path of the `.html` file to write

- title:

  title of the report

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- pos_label:

  class (classifiers)

- selfcontained:

  `TRUE`: one file with every script inside; `FALSE`: the scripts go to
  a folder `<file>_files` next to the file

## Value

the path of the file, invisibly

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
sections<-list(rexplainerdashboard:::build_report_section(heading="ROC",
                                                          content=explainer$plot_roc_auc()))
file<-tempfile(fileext=".html")
rexplainerdashboard:::write_report_html(sections=sections,file=file,title="Titanic",
                                        explainer=explainer,selfcontained=FALSE)
```
