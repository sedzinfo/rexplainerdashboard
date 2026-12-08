# rexplainerdashboard (R/Shiny port)

An R/Shiny port of the Python
[`explainerdashboard`](https://github.com/oegedijk/explainerdashboard)
library: wrap a fitted classifier or regression model plus its data, and
get an interactive Shiny dashboard of feature importances, SHAP
contributions, dependence and interactions, performance metrics,
individual predictions, what-if analysis, and decision-tree views -
built on `shiny`, `plotly`, `shapviz`, `treeshap`, `kernelshap` and
`visNetwork`.

The Python library is by Oege Dijk (MIT license); this port follows its
design and bundles its titanic demo data and feature descriptions (see
`inst/COPYRIGHTS`).

This is a redesign, not a line-by-line translation. Python idioms with
no R equivalent (runtime model-class morphing, `dtreeviz` SVG rendering,
Dash’s per-element broadcast “Connectors”) were rebuilt using native
R/Shiny patterns - see “Design differences from the Python original”
below.

## Install

``` r
# from this directory:
devtools::install(".")
# or, to hack on it:
devtools::load_all(".")
```

Dependencies:
`install.packages(c("shiny", "R6", "plotly", "shapviz", "treeshap", "kernelshap", "visNetwork"))`,
plus whichever model package you use: `xgboost` (version 3 or later),
`lightgbm`, `ranger` or `randomForest`.

## Quickstart

``` r
library(rexplainerdashboard)
library(xgboost)

d<-titanic_survive()
model<-xgb.train(params=list(objective="binary:logistic",max_depth=3,eta=0.3),
                 data=xgb.DMatrix(as.matrix(d$X_train),label=d$y_train),nrounds=50)

explainer<-build_explainer(
  model,
  d$X_test,
  d$y_test,
  type="classifier",
  labels=c("Not survived","Survived"),
  cats=c("Sex","Deck","Embarked"), # one-hot Sex_*/Deck_*/Embarked_* shown as one feature each
  descriptions=feature_descriptions,
  target="Survival",
  index_name="Passenger"
)
explainer$calculate_properties() # compute predictions, SHAP values and importances once, up front

ExplainerDashboard(explainer,title="Titanic Survival Classifier")
ExplainerDashboard(explainer,simple=TRUE) # the main views on one page
```

`cats` takes plain prefixes (as above) or named groups,
`list(Gender = c("Sex_female", "Sex_male"))`. `y` is optional: without
it the dashboard leaves out the performance tab.

Demo apps:

``` r
shiny::runApp(system.file("examples","classifier",package="rexplainerdashboard"))
shiny::runApp(system.file("examples","regression",package="rexplainerdashboard"))
```

## In the console, RStudio or Quarto

A step-by-step walk through one model:
[`vignette("rexplainerdashboard")`](articles/rexplainerdashboard.md).

Every view of the dashboard is also a method that returns a plotly
figure:

``` r
explainer$plot_importances() # or kind = "permutation"
explainer$plot_shap_summary(topx=8)
explainer$plot_dependence("Age",color_col="Sex")
explainer$plot_contributions(index="Palsson, Master. Gosta Leonard",topx=6)
explainer$plot_pdp("Fare")
explainer$plot_interactions("Sex") # xgboost, ranger, randomForest
explainer$plot_roc_auc(cutoff=0.4) # classifiers: also plot_pr_auc(),
# plot_confusion_matrix(), plot_lift_curve(), ...
explainer$plot_contributions(index="Palsson, Master. Gosta Leonard",pos_label="Not survived")
```

The last line explains another class without changing the explainer.
`save_dashboard_html(explainer, "report.html")` writes the main views to
one static HTML file that opens without R. The numbers behind the plots
come from methods such as `get_contrib_df()`, `get_importances_df()`,
`pdp_df()`, `metrics()` and
[`get_decisionpath_df()`](reference/get_decisionpath_df.md).

## Your own layout

Python hides parts of a dashboard with `hide_*` flags. Here every widget
is an exported Shiny module (`mod_*_ui()`/`mod_*_server()`), so a
dashboard with only the parts you want is a few lines; pass the same
`pos_label` reactive to every module that should follow the class
dropdown:

``` r
library(shiny)
ui<-fluidPage(titlePanel("Titanic: what drives survival?"),mod_pos_label_ui("pos",explainer),
              fluidRow(column(6,mod_importances_ui("imp",explainer)),
                       column(6,mod_shap_dependence_ui("dep",explainer))),
              fluidRow(column(4,mod_random_index_ui("idx",explainer)),
                       column(8,mod_contributions_graph_ui("contrib",explainer))))
server<-function(input,output,session) {
  pos_label<-mod_pos_label_server("pos",explainer)
  mod_importances_server("imp",explainer,pos_label=pos_label)
  mod_shap_dependence_server("dep",explainer,pos_label=pos_label)
  index<-mod_random_index_server("idx",explainer)
  result<-mod_contributions_graph_server("contrib",explainer,index=index,pos_label=pos_label)
  return(result)
}
shinyApp(ui,server)
```

Whole tabs come as `composite_*_ui()`/`composite_*_server()` pairs, and
`ExplainerDashboard(tabs = c("importances", "contributions"))` picks
tabs.

## Supported models

| Model                                           | SHAP backend           | SHAP scale (classifiers) | Decision trees tab | Interactions tab        |
|-------------------------------------------------|------------------------|--------------------------|--------------------|-------------------------|
| `xgboost` (binary, multiclass, regression)      | native (`predcontrib`) | log-odds                 | yes                | yes                     |
| `lightgbm`                                      | native                 | log-odds                 | yes                | no                      |
| `ranger` (`probability = TRUE` for classifiers) | `treeshap`             | probability              | yes                | yes (binary/regression) |
| `randomForest`                                  | `treeshap`             | probability              | yes                | yes (binary/regression) |
| `lm`, gaussian `glm`                            | exact linear SHAP      | \-                       | no                 | no                      |
| anything else (`glm` binomial, …)               | `kernelshap` (slower)  | probability              | no                 | no                      |

Multiclass forests use kernel SHAP (treeshap explains one output only).
Pass `shap = "kernel"` to get probability-scale SHAP values for a
booster, and `predict_fn = function(model, X)` for a model class
[`predict_model()`](reference/predict_model.md) does not know. Plot axes
say which scale the SHAP values are on (`explainer$model_output`).

## Package layout

| File                                                   | What it contains                                                                                                              |
|--------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------|
| `explainer-base.R` / `-classifier.R` / `-regression.R` | R6 explainer classes: lazily cached predictions, SHAP values, importances, contributions, PDP, metrics, `plot_*()` methods    |
| `explainer-shap.R`                                     | [`predict_model()`](reference/predict_model.md) and the SHAP backend dispatch ([`compute_shap()`](reference/compute_shap.md)) |
| `explainer-trees.R`                                    | per-tree predictions and one node table per tree for all four tree backends (decision paths, tree diagrams)                   |
| `build_explainer.R`                                    | factory function that picks the right R6 subclass                                                                             |
| `plots.R`                                              | pure `data.frame -> plotly figure` functions, no explainer/Shiny coupling                                                     |
| `utils.R`                                              | one-hot groups (`cats`), class handling, small helpers                                                                        |
| `datasets.R`                                           | bundled titanic demo data                                                                                                     |
| `mod_*.R`                                              | Shiny modules (one UI/server pair per dashboard widget)                                                                       |
| `composites.R`                                         | tab-level assemblies combining several modules                                                                                |
| `explainer_dashboard.R`                                | [`ExplainerDashboard()`](reference/ExplainerDashboard.md): assembles the full app                                             |

## Design differences from the Python original

- **Model dispatch**: Python mutates `self.__class__` at runtime after
  inspecting the fitted model. `build_explainer(model, X, y, type=)`
  picks the right R6 subclass at construction time instead.
- **SHAP backend**: mirrors Python’s `guess_shap()` table, built on R’s
  SHAP packages (`shapviz`, `treeshap`, `kernelshap`) rather than
  `shap`. Boosters’ SHAP values are on the log-odds scale (Python
  defaults to probabilities via an interventional explainer).
- **Cross-component “Connectors”**: Python’s
  `PosLabelConnector`/`CutoffConnector`/
  `IndexConnector`/`HighlightConnector` broadcast one Dash element’s
  value to N others. In this port that collapses to a plain Shiny
  [`reactive()`](https://rdrr.io/pkg/shiny/man/reactive.html) passed as
  an explicit argument into each module’s server function.
- **Positive class**: one dropdown for the whole dashboard. Its value is
  passed to the explainer’s methods (`pos_label =`), never stored in the
  explainer, so one app can serve several users at once.
- **Click-to-select** (SHAP summary -\> dependence plot; interaction
  summary -\> interaction dependence; tree bar -\> highlighted tree)
  uses `plotly::event_data("plotly_click", source=)` reading a
  `customdata` payload, rather than parsing rendered hover text.
- **One index selector per tab**, not one per component.
- **Decision-tree diagrams**: there’s no R port of `dtreeviz`. Per-tree
  prediction bar charts and decision paths work for xgboost, lightgbm,
  ranger and randomForest; the single-tree diagram is an interactive
  `visNetwork` node-link tree instead of a dtreeviz-style annotated
  split plot.

## What’s ported vs. not

| Python feature                                             | Status                                                                                      |
|------------------------------------------------------------|---------------------------------------------------------------------------------------------|
| Classifier (binary and multiclass) + regression explainers | Ported                                                                                      |
| Feature importances (SHAP + permutation)                   | Ported                                                                                      |
| Classification/regression performance tabs                 | Ported (multiclass: class vs rest, plus a k x k confusion matrix)                           |
| SHAP summary/dependence (with click-linked selection)      | Ported                                                                                      |
| SHAP interactions tab                                      | Ported (xgboost, ranger, randomForest)                                                      |
| Individual predictions tab (SHAP waterfall + table + PDP)  | Ported                                                                                      |
| What-if tab (manual feature editor -\> live re-prediction) | Ported                                                                                      |
| Decision trees tab (tree-ensemble models)                  | Ported, tree diagram approximated (see above)                                               |
| `simple=True` single-page dashboard                        | Ported (`simple = TRUE`)                                                                    |
| Notebook use (`InlineExplainer`, `explainer.plot_*()`)     | Ported as `explainer$plot_*()` methods                                                      |
| Static `to_html()` export                                  | Ported as [`save_dashboard_html()`](reference/save_dashboard_html.md) (one file, no server) |
| Per-component `hide_*` options                             | Replaced by building your own layout from the modules (see above)                           |
| `ExplainerHub` (multi-dashboard portal + login)            | Not ported                                                                                  |
| `explainerdashboard`/`explainerhub` CLI + YAML config      | Not ported                                                                                  |

## Tests

``` r
devtools::test(".")
```

The tests cover every model backend above (each skipped when its package
is not installed), the plots, and every tab’s server function via
[`shiny::testServer()`](https://rdrr.io/pkg/shiny/man/testServer.html).
