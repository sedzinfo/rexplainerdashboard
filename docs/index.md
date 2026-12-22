# rexplainerdashboard

## What it does

Turns a fitted model into an interactive Shiny dashboard that explains
it: which features matter, how each feature moves the predictions, how
good the model is, why one prediction came out as it did, and what
happens when you change a value. It is an R port of the Python
[explainerdashboard](https://github.com/oegedijk/explainerdashboard)
library, built on shiny, plotly, shapviz, treeshap and kernelshap.

## Features

Each tab of the dashboard is a Shiny module:

- 📊 **Importances**: the mean absolute SHAP value and the permutation
  importance of each feature
- 🎯 **Performance**: metrics at a cutoff, confusion matrix, ROC,
  precision-recall, calibration and lift curves for classifiers;
  predicted against observed values and residuals for regression
- 🔎 **Predictions**: one observation: its prediction, the contribution
  of each feature and the partial dependence
- 🎛️ **What if**: change the feature values and see the prediction and
  the contributions follow
- 📈 **Dependence**: the SHAP values of every feature; click one to see
  its dependence plot
- 🔗 **Interactions**: SHAP interaction values (xgboost, ranger and
  randomForest models)
- 🌳 **Trees**: the prediction of each tree, the decision path and the
  tree diagram (tree models)

`run_app(simple=TRUE)` puts the main views on one page. The Download
menu of the dashboard, and
[`save_dashboard_html()`](https://sedzinfo.github.io/rexplainerdashboard/reference/save_dashboard_html.md),
write the tabs to one HTML file that opens without R. Every view is also
an `explainer$plot_*()` method for the console, RStudio or Quarto.

## Installation

### 1. Install R

Download R from [CRAN](https://cran.r-project.org/), for Windows, macOS
or Linux, and run the installer.

### 2. Install RStudio or Positron

An editor makes R easier to use. It is optional, and both are free, from
Posit:

- [RStudio Desktop](https://posit.co/download/rstudio-desktop/)
- [Positron](https://positron.posit.co/download.html), which also runs
  Python

### 3. Install rexplainerdashboard

Run one of these in RStudio, Positron or the R console. Each one also
installs the packages rexplainerdashboard needs. The package of your
model is installed separately: xgboost (version 3 or later), lightgbm,
ranger or randomForest.

#### From GitHub

[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"pak"``)`` ``# once`` ``pak``::`[`pak`](https://pak.r-lib.org/reference/pak.html)`(``"sedzinfo/rexplainerdashboard"``)`

While the repository is private, this needs a GitHub token with access
to it: run
[`usethis::create_github_token()`](https://usethis.r-lib.org/reference/github-token.html)
and then
[`gitcreds::gitcreds_set()`](https://gitcreds.r-lib.org/reference/gitcreds_get.html)
once.

#### From a clone of the repository

**1. Install [Git](https://git-scm.com/downloads)**, once per computer.

**2. Clone the repository:**

``` bash
git clone https://github.com/sedzinfo/rexplainerdashboard.git
```

**3. Install the package from the clone:**

[`install.packages`](https://rdrr.io/r/utils/install.packages.html)`(``"pak"``)`` ``# once`` ``pak``::`[`local_install`](https://pak.r-lib.org/reference/local_install.html)`(``root``=``"path/to/rexplainerdashboard"``)`

To update it later, run `git pull` in the clone, and install again.

## Usage

[`library`](https://rdrr.io/r/base/library.html)`(`[`rexplainerdashboard`](https://sedzinfo.github.io/rexplainerdashboard/)`)`` `[`library`](https://rdrr.io/r/base/library.html)`(`[`xgboost`](https://github.com/dmlc/xgboost)`)`` `` ``d``<-`[`get_titanic_survival`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_titanic_survival.md)`(``)`` ``model``<-`[`xgb.train`](https://rdrr.io/pkg/xgboost/man/xgb.train.html)`(``params``=`[`list`](https://rdrr.io/r/base/list.html)`(``objective``=``"binary:logistic"``,max_depth``=``3``,eta``=``0.3``)``,`` `` data``=`[`xgb.DMatrix`](https://rdrr.io/pkg/xgboost/man/xgb.DMatrix.html)`(``data``=`[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``d``$``X_train``)``,label``=``d``$``y_train``)``,nrounds``=``50``)`` ``explainer``<-`[`build_explainer`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md)`(``model``=``model``,X``=``d``$``X_test``,y``=``d``$``y_test``,type``=``"classifier"``,`` `` labels``=`[`c`](https://rdrr.io/r/base/c.html)`(``"Not survived"``,``"Survived"``)``,cats``=`[`c`](https://rdrr.io/r/base/c.html)`(``"Sex"``,``"Deck"``,``"Embarked"``)``,`` `` descriptions``=``feature_descriptions``,target``=``"Survival"``,`` `` index_name``=``"Passenger"``)`` ``explainer``$``calculate_properties``(``)`` `[`run_app`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)`(``explainer``=``explainer``,title``=``"Titanic Survival Classifier"``)`

`cats` turns one-hot columns (`Sex_female`, `Sex_male`, …) back into one
feature each. `y` is optional: without it the dashboard leaves out the
Performance tab.

To try the dashboard without a model of your own:

[`run_app`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)`(``explainer``=`[`build_demo_explainer`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_demo_explainer.md)`(``type``=``"classifier"``,model``=``"xgboost"``)``)`

Every function has a help page with examples, such as
[`?run_app`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)
and
[`?plot_dependence`](https://sedzinfo.github.io/rexplainerdashboard/reference/plot_dependence.md);
[`help(package="rexplainerdashboard")`](https://sedzinfo.github.io/rexplainerdashboard/reference)
lists them all.

Other ways to use the same explainer:

`# the main views on one page`` `[`run_app`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)`(``explainer``=``explainer``,simple``=``TRUE``)`` ``# the main views in one HTML file, which opens without R`` `[`save_dashboard_html`](https://sedzinfo.github.io/rexplainerdashboard/reference/save_dashboard_html.md)`(``explainer``=``explainer``,file``=``"titanic-report.html"``)`` ``# any view in the console, RStudio or Quarto`` ``explainer``$``plot_dependence``(``col``=``"Age"``,color_col``=``"Sex"``)`` ``explainer``$``plot_contributions``(``index``=``"Palsson, Master. Gosta Leonard"``,pos_label``=``"Not survived"``)`` ``# the demo apps`` ``shiny``::`[`runApp`](https://rdrr.io/pkg/shiny/man/runApp.html)`(``appDir``=`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"examples"``,``"classifier"``,package``=``"rexplainerdashboard"``)``)`` ``shiny``::`[`runApp`](https://rdrr.io/pkg/shiny/man/runApp.html)`(``appDir``=`[`system.file`](https://rdrr.io/r/base/system.file.html)`(``"examples"``,``"regression"``,package``=``"rexplainerdashboard"``)``)`

A step-by-step walk through one model:
[`vignette(topic="rexplainerdashboard")`](https://sedzinfo.github.io/rexplainerdashboard/articles/rexplainerdashboard.md).

The options of the tabs go to
[`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)
by name: the cutoff to start with, the metrics to show, the what-if
inputs and more (see
[`?run_app`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)).
`logins` asks for a username and a password first; serve such a
dashboard over HTTPS.

[`run_app`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)`(``explainer``=``explainer``,cutoff``=``0.4``,show_metrics``=`[`c`](https://rdrr.io/r/base/c.html)`(``"accuracy"``,``"f1"``)``,hide_features``=``"Deck"``,`` `` logins``=`[`list`](https://rdrr.io/r/base/list.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"ann"``,``"a-long-password"``)``)``)`

A tab of your own sits next to the built-in tabs:

`roc_ui``<-``function``(``id``,``explainer``)`` ``{`` `` ``plotly``::`[`plotlyOutput`](https://rdrr.io/pkg/plotly/man/plotly-shiny.html)`(``outputId``=``shiny``::`[`NS`](https://rdrr.io/pkg/shiny/man/NS.html)`(``namespace``=``id``,id``=``"plot"``)``)`` ``}`` ``roc_server``<-``function``(``id``,``explainer``,``pos_label``)`` ``{`` `` ``shiny``::`[`moduleServer`](https://rdrr.io/pkg/shiny/man/moduleServer.html)`(``id``=``id``,module``=``function``(``input``,``output``,``session``)`` ``{`` `` ``output``$``plot``<-``plotly``::`[`renderPlotly`](https://rdrr.io/pkg/plotly/man/plotly-shiny.html)`(``expr``=``explainer``$``plot_roc_auc``(``pos_label``=``pos_label``(``)``)``)`` `` ``}``)`` ``}`` ``roc_tab``<-`[`build_tab`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_tab.md)`(``title``=``"ROC curve"``,ui``=``roc_ui``,server``=``roc_server``)`` `[`run_app`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)`(``explainer``=``explainer``,tabs``=`[`list`](https://rdrr.io/r/base/list.html)`(``"importances"``,``roc_tab``)``)`

The views are Shiny modules, so a dashboard with only the parts you need
is a few lines. Pass the same `pos_label` to every module that should
follow the class selector:

[`library`](https://rdrr.io/r/base/library.html)`(`[`shiny`](https://shiny.posit.co/)`)`` ``ui``<-`[`fluidPage`](https://rdrr.io/pkg/shiny/man/fluidPage.html)`(`[`titlePanel`](https://rdrr.io/pkg/shiny/man/titlePanel.html)`(``title``=``"Titanic: what drives survival?"``)``,`` `` `[`mod_pos_label_ui`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_pos_label_ui.md)`(``id``=``"pos"``,explainer``=``explainer``)``,`` `` `[`fluidRow`](https://rdrr.io/pkg/shiny/man/fluidPage.html)`(`[`column`](https://rdrr.io/pkg/shiny/man/column.html)`(``width``=``6``,`[`mod_importances_ui`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_importances_ui.md)`(``id``=``"imp"``,explainer``=``explainer``)``)``,`` `` `[`column`](https://rdrr.io/pkg/shiny/man/column.html)`(``width``=``6``,`[`mod_shap_dependence_ui`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_shap_dependence_ui.md)`(``id``=``"dep"``,explainer``=``explainer``)``)``)``)`` ``server``<-``function``(``input``,``output``,``session``)`` ``{`` `` ``pos_label``<-`[`mod_pos_label_server`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_pos_label_server.md)`(``id``=``"pos"``,explainer``=``explainer``)`` `` `[`mod_importances_server`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_importances_server.md)`(``id``=``"imp"``,explainer``=``explainer``,pos_label``=``pos_label``)`` `` ``result``<-`[`mod_shap_dependence_server`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_shap_dependence_server.md)`(``id``=``"dep"``,explainer``=``explainer``,pos_label``=``pos_label``)`` `` `[`return`](https://rdrr.io/r/base/function.html)`(``result``)`` ``}`` `[`shinyApp`](https://rdrr.io/pkg/shiny/man/shinyApp.html)`(``ui``=``ui``,server``=``server``)`

## Screenshots

![Importances
tab](reference/figures/rexplainerdashboard1.png)![Performance
tab](reference/figures/rexplainerdashboard2.png)![Predictions
tab](reference/figures/rexplainerdashboard3.png)![What if
tab](reference/figures/rexplainerdashboard4.png)![Dependence
tab](reference/figures/rexplainerdashboard5.png)![Interactions
tab](reference/figures/rexplainerdashboard6.png)![Trees
tab](reference/figures/rexplainerdashboard7.png)![One-page
overview](reference/figures/rexplainerdashboard8.png)

## Supported models

| Model | SHAP values | SHAP scale (classifiers) | Trees tab | Interactions tab |
|----|----|----|----|----|
| `xgboost` (binary, multiclass, regression) | native | log-odds | yes | yes |
| `lightgbm` | native | log-odds | yes | no |
| `ranger` (`probability=TRUE` for classifiers) | `treeshap` | probability | yes | yes (binary, regression) |
| `randomForest` | `treeshap` | probability | yes | yes (binary, regression) |
| `lm`, gaussian `glm` | exact linear SHAP | \- | no | no |
| any other model (`glm` binomial, …) | `kernelshap` (slower) | probability | no | no |

Multiclass forests use kernel SHAP. `shap="kernel"` gives
probability-scale SHAP values for a booster too, and
`predict_fn=function(model,X)` adds a model class that
[`predict_model()`](https://sedzinfo.github.io/rexplainerdashboard/reference/predict_model.md)
does not know. The plot axes say which scale the SHAP values are on.

## Differences from the Python original

- [`build_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md)
  picks the explainer class from the model; Python changes the class of
  the object at run time.
- The SHAP values come from R’s shapviz, treeshap and kernelshap. For
  xgboost and lightgbm they are on the log-odds scale; Python gives
  probabilities by default.
- The positive class is passed to every view, never stored in the
  explainer, so one app can serve several users at once.
- The tree diagram is an interactive network (visNetwork); there is no R
  version of dtreeviz.
- A misspelled option of
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)
  stops with an error; Python ignores it.
- Not ported: ExplainerHub, the command-line tool with its YAML
  configuration, and InlineExplainer (the `explainer$plot_*()` methods
  do its job).

## Acknowledgments

The design, the titanic demo data and the feature descriptions come from
the Python
[explainerdashboard](https://github.com/oegedijk/explainerdashboard) by
Oege Dijk, released under the MIT license (see `inst/COPYRIGHTS`).

------------------------------------------------------------------------

![Stars](https://img.shields.io/github/stars/sedzinfo/rexplainerdashboard)![Watchers](https://img.shields.io/github/watchers/sedzinfo/rexplainerdashboard)![Repo
Size](https://img.shields.io/github/repo-size/sedzinfo/rexplainerdashboard)![Open
Issues](https://img.shields.io/github/issues/sedzinfo/rexplainerdashboard)![Forks](https://img.shields.io/github/forks/sedzinfo/rexplainerdashboard)![Last
Commit](https://img.shields.io/github/last-commit/sedzinfo/rexplainerdashboard)![Contributors](https://img.shields.io/github/contributors/sedzinfo/rexplainerdashboard)![License](https://img.shields.io/github/license/sedzinfo/rexplainerdashboard)![Workflow
Status](https://img.shields.io/github/actions/workflow/status/sedzinfo/rexplainerdashboard/build-tarball.yml)![R-CMD-check](https://github.com/sedzinfo/rexplainerdashboard/actions/workflows/R-CMD-check.yaml/badge.svg)
