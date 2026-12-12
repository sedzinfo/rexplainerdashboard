# rexplainerdashboard: what is missing and what has to be done

Started 2026-11-29. How this list was made: every file in `R/`, `tests/`
and `inst/` was read; the test suite and `R CMD check` were run; each
bug below was reproduced with a probe script on the bundled titanic data
(xgboost 3.2, lightgbm 4.7, randomForest 4.7, ranger 0.18, shapviz 0.10,
treeshap 0.4), not only found by reading. A copy of the package as it
was before any change is in
`/mnt/WD4/Dropbox/Documents/workspace/code/explainerdashboard-before-2026-11-29.tar.gz`
for comparing or restoring (made before the package was renamed).

`[x]` = done (and covered by a test unless noted), `[ ]` = still to do.

## Status

- `R CMD check --no-manual` with tests, the vignette and the examples of
  all 255 help pages: **Status: OK** (0 errors, 0 warnings, 0 notes;
  2026-12-12, on Windows, after section 8; 194 pages on 2026-12-08). At
  the start: 3 warnings, 2 notes, and
  [`devtools::test()`](https://devtools.r-lib.org/reference/test.html)
  could not start.
- Tests: 425 expectations in 38 tests, 10 files (24 expectations at the
  start), all passing, none skipped (xgboost, lightgbm, ranger and
  randomForest are installed here).
- Browser check (headless Chrome via chromote): all 7 tabs of the
  classifier demo, all 7 of the regression demo and the `simple = TRUE`
  page render with no Shiny errors, no JavaScript errors and no server
  warnings. Clicking works: a bar of the SHAP summary switches the
  dependence plot to that feature, a bar of the tree chart highlights
  that tree and changes the decision path.
- The same browser check for dashboards of a multiclass xgboost, a
  ranger, a lightgbm and a binomial glm (kernel SHAP) model: every tab
  renders, no errors or warnings; each shows only the tabs its model
  supports.
- A layout built from the modules (README “Your own layout”) renders.
- The two example apps, run from an installed copy exactly as the README
  says (`shiny::runApp(system.file("examples", ...))`), render every
  tab.
- Fixed on the way: plotly’s “event not registered” warnings at start-up
  (clicks are read only after a plot is drawn).
- 2026-12-12, after section 8: 734 expectations in 73 tests, 13 files,
  all passing, none skipped. Headless Chrome on Windows, xgboost
  classifier demo with the options `cutoff = 0.4` and
  `orientation = "vertical"`: all 7 tabs render at 1400 px and at 390 px
  (phone, no sideways scrolling), no Shiny or JavaScript errors; the
  options reach the page; the share slider moves the cutoff slider;
  every Download link has an address, and “All tabs” downloads in 3 s
  (4.8 MB) with the current cutoff; on the phone the menu folds and
  Download is in it. The report draws all 26 plots and the tree diagram
  at both widths. Logins: 401 without a login and with a wrong password,
  the page with the right one; the WebSocket is accepted with the cookie
  only (as Safari) and closed without login or cookie.
- Found by that check, fixed and tested: on Windows the self-contained
  report drew no plots
  ([`readLines()`](https://rdrr.io/r/base/readLines.html) stopped a line
  of plotly.js at the byte 0x1A; the scripts are now read and written as
  bytes), and the classification plot was 700 px wide in the report
  (`width = 0.3` in `plot_ly()` is the width of the figure, not of the
  bars). The earlier report checks ran on Linux, where the byte does no
  harm.

## 1. Packaging

P1. `LICENSE` file was missing (`MIT + file LICENSE`). Added the CRAN
two-line file (see section 5 about the copyright line).

P2. `DALEX` and `shinyjs` were in Imports but never used (`DALEX` not
being installed stopped
[`devtools::test()`](https://devtools.r-lib.org/reference/test.html)).
Removed; `bslib` moved to Suggests.

P3. NAMESPACE was hand-written with `exportPattern()`, exporting
internal helpers (`%||%` masked base R’s own) and ~120 objects had no
help page. Now NAMESPACE and `man/` come from roxygen2
([`roxygen2::roxygenise()`](https://roxygen2.r-lib.org/reference/roxygenize.html));
only documented functions are exported.

P4. `R6` was not imported, `read.csv`/`ave` were called without
`utils::`/`stats::`.

P5. Suggests says `xgboost (>= 3.0.0)` (inclusive `iterationrange`,
matrix output for multiclass).

P6. `inst/demo` clashed with R’s `demo/`, the headers pointed to
`r/explainerdashboard`, and sourcing them did not start the app. Now
`inst/examples/classifier/app.R` and `inst/examples/regression/app.R`,
run with
`shiny::runApp(system.file("examples", "classifier", package = "rexplainerdashboard"))`.

P7. `.Rbuildignore` added (excludes this file).

## 2. Bugs (all reproduced first, all fixed and tested)

B1. The “Positive class” dropdown never reached SHAP: contributions,
SHAP summary and dependence stayed those of the last class. Binary
models now use the mirror image for the other class (baseline `-b`
log-odds, `1-b` probability); multiclass models use the per-class SHAP
values.

B2. Every render did `explainer$pos_label <- ...` on the shared object
(not safe with several users). All methods take `pos_label =`; the
modules pass it and never change the explainer.

B3. What-if rows got wrong SHAP for randomForest, ranger, lm/glm and
kernel models (computed against the single edited row; randomForest:
baseline = the row’s own prediction, all contributions 0). Now explained
against the explainer’s background data; an edited row gives the same
values as the stored row.

B4. PDP of a one-hot group matched “male” to both `Sex_female` and
`Sex_male`. One function
([`get_cat_level_cols()`](reference/get_cat_level_cols.md)) now maps
levels to columns everywhere.

B5. Waterfall: the “prediction” bar had height 0 and with fewer features
shown the bars did not add up. Now an “other features (n)” bar and a
real prediction bar; the table has “Other features combined” and “Final
prediction”.

B6. Lift curve baseline ran from 200 down to 1. Now a cumulative-gains
chart (model, random, perfect model, cutoff line) as in the Python
version.

B7. randomForest per-tree predictions compared votes with the display
labels (always 0 with `labels =`).

B8. ranger: per-tree predictions crashed for probability forests; a
classification forest without `probability = TRUE` gave class codes as
“probabilities” (now refused with a clear message).

B9. Decision paths and diagrams existed only for xgboost and
randomForest. All four backends now share one node table
([`get_tree_table()`](reference/get_tree_table.md)); ranger and lightgbm
paths work.

B10. xgboost multiclass failed at construction (probability matrix
flattened).

B11. xgboost decision path ignored the tree’s `Missing` branch.

B12. [`get_n_trees()`](reference/get_n_trees.md) counted trees, not
boosting rounds.

B13. Permutation importance shuffled one-hot columns one by one and was
not reproducible. Groups are now shuffled as one feature, with a seed
(the user’s random stream is restored), 5 repeats, R-squared for
regression (as Python).

B14. The -999 missing-value fill was drawn as data. Now left out of
dependence plots, gray in the SHAP summary, shown as “missing” in
tables, and left out of the what-if default (median).

B15. “Random” with an empty filter raised an error in the observer; now
a notice.

B16. The Decision Trees tab ignored the positive class.

B17. A classifier without `y` broke; now predictions and SHAP work,
metrics say they need `y`, and the dashboard leaves out the performance
tab.

B18. The SHAP scale was not stated. New field `model_output` (“logodds”,
“probability”, “raw”); axis titles say “SHAP value (log-odds)” etc.

Minor:

m1. SHAP summary jitter is now fixed (no random numbers, points stay
put).

m2. Importance bars show the feature description on hover.

m3. ROC/PR curves computed in one pass (20 000 rows: 0.003 s).

m4. Index dropdowns use server-side selectize.

m5. Dead code removed.

m6. A row with no one-hot column set shows as NA (kept; it is what the
data says: one test passenger has all Sex columns 0).

m7. Linear SHAP now stops with a clear message when coefficients do not
match columns (use `shap = "kernel"`), instead of dropping features
silently.

m8. No named helper defined inside another function any more.

m9. Multiclass randomForest/ranger use kernel SHAP (treeshap explains
one output only); `shap_method` says so.

m10. Large data (checked with 20 730 rows, xgboost): SHAP 0.5 s,
permutation importance 0.4 s, metrics 0.01 s. The detailed SHAP summary
sent 25 MB of plot data to the browser; it now draws at most 2 000
evenly spaced rows (dependence plots 5 000), always keeping a
highlighted row (Python’s `plot_sample`). SHAP interaction values took
20 s; now computed for at most `explainer$interaction_rows` (2 000) rows
with a vectorised merge: 1.9 s.

m11. What-if speed with forests: each edit rebuilt treeshap’s model of
the forest (0.43 s per row for 500 trees and 2 000 rows); it is now
built once, and the last edited row is remembered (the chart and the
table ask for the same row): 0.07 s.

## 3. Missing compared with the Python library

F1. `plot_*()` methods on the explainer for the console, RStudio,
Quarto: [`plot_importances()`](reference/plot_importances.md),
[`plot_shap_summary()`](reference/plot_shap_summary.md),
[`plot_dependence()`](reference/plot_dependence.md),
[`plot_contributions()`](reference/plot_contributions.md),
[`plot_pdp()`](reference/plot_pdp.md), `plot_interactions()`,
`plot_interaction_dependence()`, classifier
[`plot_roc_auc()`](reference/plot_roc_auc.md),
[`plot_pr_auc()`](reference/plot_pr_auc.md),
[`plot_confusion_matrix()`](reference/plot_confusion_matrix.md),
[`plot_precision()`](reference/plot_precision.md),
[`plot_lift_curve()`](reference/plot_lift_curve.md),
[`plot_cumulative_precision()`](reference/plot_cumulative_precision.md),
[`plot_classification()`](reference/plot_classification.md), regression
[`plot_predicted_vs_actual()`](reference/plot_predicted_vs_actual.md),
[`plot_residuals()`](reference/plot_residuals.md),
[`plot_y_vs_feature()`](reference/plot_y_vs_feature.md).

F2. `cats` as plain prefixes: `cats = c("Sex", "Deck", "Embarked")`.

F3. “Feature Interactions” tab (xgboost, ranger, randomForest): mean
\|interaction\| bars or dots per feature, click to show the pair’s
interaction dependence plot.

F4. `run_app(explainer, simple = TRUE)`: one page.

F5. Static HTML report: `save_dashboard_html(explainer, "report.html")`:
importances, performance (metrics table and plots), SHAP summary and
dependence, three example predictions. One self-contained file (~4.5 MB,
scripts inlined with htmltools, no pandoc) or `selfcontained = FALSE`
for a file plus a scripts folder. Checked in Chrome: 14 plots, no JS
errors.

F6. Multiclass SHAP (xgboost, lightgbm; forests via kernel SHAP),
decision paths per class, and a k x k confusion matrix
(`binary = FALSE`; an “All classes” checkbox in the dashboard for
multiclass models).

F7. Dashboard without `y` (no performance tab, no label filter, no
permutation importances).

F8. Show/hide options per component: instead of Python’s dozens of
`hide_*` flags, the README shows how to build a layout from the exported
modules (example tested with
[`shiny::testServer()`](https://rdrr.io/pkg/shiny/man/testServer.html));
`tabs =` picks tabs.

F9. lightgbm decision paths.

Not planned: ExplainerHub and the CLI/YAML config. In R a dashboard is
deployed as a Shiny app; a hub would need its own design.

## 4. Tests and documentation

T1. Tests for every bug above, all backends, the plots, and every tab’s
server
([`shiny::testServer()`](https://rdrr.io/pkg/shiny/man/testServer.html)),
in `tests/testthat/`.

T2. README rewritten for the current state (install, quickstart, console
use, supported models table, ported vs not); its code examples were run.
NEWS.md added.

T3. Vignette `vignettes/rexplainerdashboard.Rmd` (“Explaining a model
with rexplainerdashboard”): metrics, importances, one passenger for both
classes, what-if, PDP, decision path, dashboard and report. Text outputs
are run; plot and app chunks are shown, not run (keeps the page at 27 KB
instead of ~4 MB of plotly). Built by `R CMD check` (Status OK).

## 5. Decisions

Credit for the Python original (asked for 2026-11-30): Oege Dijk is in
DESCRIPTION as copyright holder (`role = "cph"`, with a comment on what
comes from his library), `Copyright: See file inst/COPYRIGHTS`, and
`inst/COPYRIGHTS` carries his MIT notice (“Copyright (c) 2019 Oege
Dijk”, text checked against the Python repository) and lists the bundled
files (titanic CSVs, feature descriptions, one-hot groups). README and
the dataset help pages credit him. `LICENSE` keeps your name for the R
code.

Code style (asked for 2026-11-30): the whole package (R/, tests, example
apps, README and vignette code) is in the style of styling.md: compact
spacing, `if(`/`for(` with a one-statement body on the next line, an
explicit [`return()`](https://rdrr.io/r/base/function.html) at the end
of every named function (280 added), lines of at most 100 characters
with continued lines under their bracket, `%>%` chains (no `|>`; `%>%`
imported from plotly), the `####` banner of rwf above every function.
Repeated UI pieces became helpers
([`build_two_columns()`](reference/build_two_columns.md),
[`build_features_input()`](reference/build_features_input.md),
[`build_feature_select()`](reference/build_feature_select.md),
[`build_widget_column()`](reference/build_widget_column.md)); long
strings were cut at full stops; long nested or inline-if expressions
were named once. Checked: every layout step parses to the same code as
before; 425 test expectations pass; `R CMD check` Status OK; both demo
apps render every tab in Chrome and clicking still works. The tools are
in `dev/` (see `dev/README.md`), so code added later can be restyled the
same way. Two choices to look at: R6 classes and lists of methods use a
two-space indent instead of lining up under `R6Class(` (that would push
method bodies past column 60); a few error messages were shortened to
fit 100 characters.

`generate_package.R` (asked for 2026-11-30), like the one in snp and
your other packages: document, test, reinstall (with the vignette),
load, pkgdown site in `docs/` (`_pkgdown.yml`: Bootstrap 5, flatly, no
URL yet), PDF manual, source tarball. Run once outside RStudio: every
step worked; the package is installed in your R library, loads with
[`library(rexplainerdashboard)`](https://rdrr.io/r/base/library.html),
has 125 help topics, the vignette and both example apps. `.Rbuildignore`
now keeps the script, site, PDF and tarball out of the package, as in
snp. pkgdown also turned TODO.md into a page of the site
(`docs/TODO.html`).

Aesthetics of the dashboard (asked for 2026-11-30), following the
dataviz guide: Bootstrap 5 with flatly
([`get_dashboard_theme()`](reference/get_dashboard_theme.md)), every
view in a card with a title and a one-line note, the class selector in
the navbar, shorter tab names so it fits; plot colors from the validated
palette (checked with its validator: the 3 scatter colors and the blue
ramp pass), solid hairline grid, 2px lines, 8px markers, gray reference
lines, labels only on totals; a horizontal waterfall; a large
probability instead of the 2-slice pie; striped compact tables;
dependence colors capped at 3 categories plus “other”. Checked: tests,
`R CMD check` Status OK, every tab in Chrome without errors, clicking
still links the plots. Not done: a dark mode, rounded bar ends
(plotly.js 2.25 here has no `barcornerradius`).

Under git since 2026-12-08 (sedzinfo/rexplainerdashboard, private).

Version: NEWS.md lists all changes under 0.1.0, the version in
DESCRIPTION (never released); bump it when you release.

roxygen2 8 replaced `RoxygenNote: 7.3.2` in DESCRIPTION by
`Config/roxygen2/version: 8.1.1`.

## 6. AGENTS.md (sedzinfo) rules

Checked on 2026-12-08 against `~/GitHub/sedzinfo/AGENTS.md`.

Compact spacing, `if(`, banners of 90 `#`, explicit
[`return()`](https://rdrr.io/r/base/function.html), double quotes,
`TRUE`/`FALSE`, two-space indent, long calls aligned under the first
argument, `pkg::fun()` calls.

`for (` with a space (36 lines; the restyle tools in `dev/` now write it
so).

American spelling (color, gray, normalize, visualizations).

Oege Dijk as `c("ctb","cph")` in DESCRIPTION, and an
`## Acknowledgments` section in the README.

Function arguments named in the examples of the README, the vignette and
the example apps.

README in the standard layout (What it does, Features, Installation in
three steps with pak, Usage, Screenshots, badges) and 8 screenshots,
3840 x 2160, in `man/figures/` (left out of the package build, as in
golemworldbank).

`.gitignore` with `.RData` and `.Rhistory`.

Function names start with a verb (2026-12-08, the user’s request: “this
is the cheapest moment”): [`run_app()`](reference/run_app.md) (was
`ExplainerDashboard()`), `plot_*()` (were `plotly_*()`),
[`get_n_trees()`](reference/get_n_trees.md),
[`get_dashboard_theme()`](reference/get_dashboard_theme.md),
[`get_titanic_survival()`](reference/get_titanic_survival.md),
[`get_titanic_fare()`](reference/get_titanic_fare.md),
[`get_titanic_embarked()`](reference/get_titanic_embarked.md),
[`get_titanic_names()`](reference/get_titanic_names.md), the tab modules
`mod_tab_*()` (were `composite_*()`), and verbs for the internal helpers
and the R6 methods (`compute_metrics()`, `report_metrics()`,
`compute_pdp_df()`, `compute_confusion_matrix()`,
`get_prediction_result_df()`, …). The map of old to new names: 95
functions and 32 methods, renamed with R’s parser so only code names
changed. The R6 classes, the `mod_*` modules, the data objects and the
tab ids kept their names.

Full roxygen for every function, internal ones too: `@title`,
`@description`, `@param`, `@return`, `@examples` that run, `@export` or
`@keywords internal`, and `@importFrom` for the `pkg::fun()` calls
(generated from the code). 194 help pages; the examples run in
`R CMD check` (about 10 s in all). New
[`build_demo_explainer()`](reference/build_demo_explainer.md) builds a
small titanic explainer in one line (glm, lm, or a tree model), so every
example is short; examples that need xgboost, lightgbm, ranger or
randomForest use `@examplesIf`. The plain notes above the functions
became their descriptions and details, nothing left out; the grouped
pages (`composites`, `mod_shap`, `plots`, …) became plain comments.

Private R6 methods have plain comments (what, arguments, return) instead
of roxygen: roxygen stops with “can’t find matching R6 method” on `#'`
above a private method.

[`plot_y_vs_feature()`](reference/plot_y_vs_feature.md) on a category
with missing values: plotly warns “Ignoring 1 observations” when the
plot is drawn (the passenger of the titanic data without a sex). Leave
the rows out, or show them as “missing”? 2026-12-12: no warning any
more; the row is left out of the plot (79 of 80 rows), and
`cats_notencoded=list(Sex="missing")` shows it as a category of its own
(Python labels such rows “NOT_ENCODED” by default).

Golem layout for the dashboard (`app_ui.R`, `app_server.R`, `run_app.R`,
one `mod_*.R` per tab, `fct_*.R`, `utils_helpers.R`)? The package builds
dashboards for any model rather than being one app; decide whether the
rule applies.

Deleted on 2026-11-29 although AGENTS.md says to list such code instead:
the unused helpers `preds_to_margin()`, `noncat_cols()`, `is_cat_col()`,
`hideable()`, `winsorize()`, `round_df_numeric()` and `.safe_names()`.
They are in the backup tarball; restore them if you want them back.
2026-12-12: the tarball is on the Linux disk only, not on the Windows
PC; the `winsor` option of
[`plot_y_vs_feature()`](reference/plot_y_vs_feature.md) now does what
`winsorize()` did.

README line of links (live app, Help pages) and the R-universe, Workflow
Status and R-CMD-check badges: none of these exists yet (the repository
is private, so it has no GitHub Pages site and no R-universe build).

## 7. Found on 2026-12-09

Factor columns. A model fitted on a data frame with factors (`Sex`,
`Embarked`) instead of one-hot columns works for SHAP, importances,
contributions, the dependence and summary plots and what-if (checked
with glm, ranger and randomForest), but the partial dependence plot of a
factor fails: “(unordered) factors are not allowed”, from
[`quantile()`](https://rdrr.io/r/stats/quantile.html) in
`compute_pdp_df()`. The PDP starts at the most important feature, so
with such data the Predictions and What if tabs can open on that error.
Dependence plots also show a factor as dots instead of the box plots of
one-hot groups. Fix: treat factor and character columns as categories
wherever `cats` is checked, and keep the levels when
[`set_feature_value()`](reference/set_feature_value.md) sets a value.
2026-12-12: still so (glm on factors `Sex` and `Embarked`): the PDP of a
factor stops with that error, the dependence plot draws dots, and
[`set_feature_value()`](reference/set_feature_value.md) turns a factor
into character without its levels.

Phones (AGENTS.md: “Sites and apps work on phones too”), checked at 390
x 844 in headless Chrome. The cards stack and the navbar folds into a
menu, but long feature names (`No_of_siblings_plus_spouses_on_board`)
take most of the width of the bar charts, so the bars are squeezed and
the axis title is cut off; the feature descriptions table and the
classification plot are wider than the screen; the notes “show it on the
right” are wrong when the cards stack. 2026-12-12: fixed since: the page
no longer scrolls sideways, the classification plot fits, and the notes
no longer say “on the right”. Still: long names take about two thirds of
the bar charts, and the feature descriptions table is wider than its
card.

## 8. Missing compared with Python 0.5.8 (found 2026-12-12)

The public API of the Python library (0.5.8, read from its source on
GitHub) compared with this package, function by function and control by
control. Left out on purpose, as before: ExplainerHub, the CLI, the YAML
config, and InlineExplainer (the `explainer$plot_*()` methods do its
job). Kept as decided: the large number instead of the pie chart, three
colors plus “other” instead of `max_cat_colors`, and evenly spaced rows
instead of `plot_sample`. F29-F39 came from comparing the controls of
every component.

Dashboard:

F10. A Download menu in the navbar (“All tabs” or one tab) that saves
the HTML report of the current selections (row, cutoff, features), as
the download of the Python header. `run_app(download=FALSE)` hides it.
Done 2026-12-12: every tab server returns a reactive of its selections;
a dashboard of one page (`simple=TRUE`) gets one “Download” link. Tests
in test-dashboard.R.

F11. The HTML report covers every tab: also What if, Interactions and
Trees, the feature descriptions, the prediction table and the
contributions table (Python’s `save_html()`). Done 2026-12-12: one
report function per tab (`build_report_*()`), each view a card with a
title; `save_dashboard_html(tabs=,...)` takes the tabs and the options
of [`run_app()`](reference/run_app.md). The trees get the tree diagram
too (new [`plot_decision_tree()`](reference/plot_decision_tree.md)). The
page works on phones (one column, tables scroll). Tests in test-export.R
and test-dashboard.R.

F12. `run_app(logins=)`: a username and a password before the dashboard
opens (Python’s `logins`, basic authentication). Done 2026-12-12: one
pair or a list of pairs. The page answers 401 until the browser sends a
login; the server closes a session without one. The page sets a cookie
with a random secret of the run, which the server also accepts, because
Safari does not send the login with the WebSocket. Tests in
test-dashboard.R; serve such a dashboard over HTTPS.

F13. Tabs of your own: `run_app(tabs=)` takes tabs made with
[`build_tab()`](reference/build_tab.md) next to the built-in names
(Python takes ExplainerComponent tabs). Done 2026-12-12:
`build_tab(title,ui,server,report,id)`; a function with `...` also gets
the options. Tests in test-dashboard.R.

F14. Options for the tabs: `run_app(...)` passes named options on to the
tabs, as Python passes `**kwargs` on to its components (used by F18-F19,
F23, F36-F37). Done 2026-12-12: `cutoff`, `show_metrics`,
`no_permutations`, `orientation`, `feature_filters` and the what-if
options; a misspelled option stops with the list of options (Python
ignores it). Tests in test-dashboard.R.

Picking an observation:

F15. “Random” filters: classifiers by predicted probability or
percentile, regression by predicted or observed value and by residual or
absolute residual. Done 2026-12-12. Tests in test-dashboard.R.

F16. `feature_filters` in `get_random_index()` and
[`mod_random_index_server()`](reference/mod_random_index_server.md):
ranges of numbers and sets of categories (Python 0.5.7). Done
2026-12-12; a list or a reactive. Tests in test-explainer-extras.R and
test-dashboard.R.

F17. A percentile slider next to the cutoff: label the top x% as
positive (Python’s CutoffPercentileComponent). Done 2026-12-12: the two
sliders follow each other (`mod_cutoff_ui(explainer=)`). Tests in
test-dashboard.R.

What if:

F18. Which inputs, in which order: `input_features`, `hide_features`,
`sort_features` (“shap” or “alphabet”), `fill_row_first` and `n_cols`
(Python 0.5.7). Done 2026-12-12: hidden features keep their inputs out
of sight, so the row stays whole. Tests in test-dashboard.R.

F19. Number inputs get a minimum, a maximum and a step from the data or
from `feature_input_ranges`, rounded to `round`, with the range under
the input (Python 0.5.7). Done 2026-12-12: the step is 1 for whole
numbers. Tests in test-dashboard.R.

F20. A one-hot group with rows that have none of its columns set offers
that value too (Python offers the `cats_notencoded` value). Done
2026-12-12: “NA”, or the `cats_notencoded` name. Tests in
test-dashboard.R.

Explainer:

F21. `set_X_row_func()`, `set_y_func()`, `set_index_list_func()` and
`set_index_exists_func()`: rows that are not in `X`, loaded when they
are asked for (data too large to keep in memory). Done 2026-12-12:
`check_index()` (Python’s `index_exists()`) asks the list and the
function; `get_X_row()`, `get_X_cats_row()`, `get_y()`, `get_shap_row()`
(SHAP computed like a what-if row), the contributions, the PDP, the
trees and the prediction tables take such rows; `reset_index_list()`;
new `get_prediction()` for one row. Tests in test-explainer-extras.R.

F22. `set_shap_values()` and `set_shap_interaction_values()`: SHAP
values computed elsewhere. Done 2026-12-12: a matrix (a list per class
for classifiers, or one matrix of the second class for binary ones);
interaction values make the Interactions tab work for any model. Tests
in test-explainer-extras.R.

F23. `show_metrics` in `compute_metrics()`, `report_metrics()`, the
metrics table and [`run_app()`](reference/run_app.md): the metrics to
show, in order, and metric functions of your own. Done 2026-12-12. Tests
in test-explainer-extras.R and test-dashboard.R.

F24. `permutation_metric`: the score of the permutation importances (ROC
AUC for classifiers and R-squared for regression unless given). Done
2026-12-12: `function(y,p)`, higher is better. Tests in
test-explainer-extras.R.

F25. `cv`: cross-validated metrics and permutation importances, for an
explainer of the training data. R cannot refit a model by itself, so it
takes `fit_fn=function(X,y)`. Done 2026-12-12: one set of folds (seed 1,
stratified for classifiers), fitted once and kept in the cache; metrics
of your own work with `cv` too, which Python refuses. Tests in
test-explainer-extras.R.

F26. `cats_notencoded`: the value to show when none of the columns of a
one-hot group is set (now `NA`). Done 2026-12-12:
`cats_notencoded=list(Deck="Unknown")` makes it a level of the factor;
groups without one keep `NA`. The what-if input is F20. Tests in
test-explainer-extras.R.

F27. `shap_kwargs`: arguments passed on to kernelshap, treeshap or
shapviz. Done 2026-12-12: to
[`kernelshap::kernelshap()`](https://rdrr.io/pkg/kernelshap/man/kernelshap.html)
and to the [`predict()`](https://rdrr.io/r/stats/predict.html) of
xgboost and lightgbm (through shapviz); treeshap and linear SHAP take
none. Tests in test-explainer-extras.R.

F28. `memory_usage()`: the memory each part of the explainer takes. Done
2026-12-12 as `compute_memory_usage(cutoff=)`, verb first like the other
methods. Tests in test-explainer-extras.R.

Plots:

F29. Calibration plot: bins with the same number of rows (`quantiles`),
and the multiclass version with the share of every class per bin. Done
2026-12-12: `get_precision_df(multiclass=TRUE)` adds `precision_<k>`;
the dashboard offers “same width” or “same number of rows”, and “All
classes” for a multiclass model.

F30. Confusion matrix: percentages of all rows, of each observed class
or of each predicted class (`normalize`). Done 2026-12-12.

F31. Lift curve: counts or percentages, and the perfect model on or off.
Done 2026-12-12 (`percentage`, `add_wizard`).

F32. Predicted against observed: log axes. Done 2026-12-12 (`log_x`,
`log_y`; values of 0 or less are left out).

F33. Partial dependence: keep or drop the missing-value fill
(`drop_na`), the number of ICE lines, and the order of the categories.
Done 2026-12-12, in the dashboard too.

F34. Values against a feature: points on or off, a winsorized axis, and
the number and order of the categories. Done 2026-12-12 (`points`,
`winsor`, `topx`, `sort`). As in Python, `points` is for the box plots
of categories; a numeric feature always gets dots (before,
`points=FALSE` drew zigzag lines).

F35. SHAP and interaction dependence: leave out outliers (beyond 1.5
times the IQR), the number and order of the categories, and a row to
mark; the interaction in both directions. Done 2026-12-12:
`remove_outliers`, `topx`, `sort` in
[`plot_dependence()`](reference/plot_dependence.md) and
`plot_interaction_dependence()`, a “Mark a row” dropdown that a click in
the summary also sets, and a second plot with the features swapped. The
categories options show only for a categorical feature.

F36. Contributions: vertical or horizontal bars (`orientation`). Done
2026-12-12.

F37. Importances: `no_permutations` (only SHAP importances; the
permutation importances are not computed). Done 2026-12-12 in
[`mod_importances_ui()`](reference/mod_importances_ui.md); passing it
from [`run_app()`](reference/run_app.md) is F14.

F38. Prediction: the percentile of the prediction among all rows. Done
2026-12-12: `get_prediction_percentile()`, and “Show percentile” under
the large number (what-if rows too).

F39. SHAP summary and interaction summary: a row to mark (Python’s index
selector), and `plot_interactions(detailed=TRUE)` in the console. Done
2026-12-12; the module no longer builds the detailed plot itself. Tests
in test-plot-options.R.
