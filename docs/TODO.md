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

- `R CMD check --no-manual` with tests and the vignette: **Status: OK**
  (0 errors, 0 warnings, 0 notes). At the start: 3 warnings, 2 notes,
  and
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

## 1. Packaging

- P1. `LICENSE` file was missing (`MIT + file LICENSE`). Added the CRAN
  two-line file (see section 5 about the copyright line).
- P2. `DALEX` and `shinyjs` were in Imports but never used (`DALEX` not
  being installed stopped
  [`devtools::test()`](https://devtools.r-lib.org/reference/test.html)).
  Removed; `bslib` moved to Suggests.
- P3. NAMESPACE was hand-written with `exportPattern()`, exporting
  internal helpers (`%||%` masked base R’s own) and ~120 objects had no
  help page. Now NAMESPACE and `man/` come from roxygen2
  ([`roxygen2::roxygenise()`](https://roxygen2.r-lib.org/reference/roxygenize.html));
  only documented functions are exported.
- P4. `R6` was not imported, `read.csv`/`ave` were called without
  `utils::`/`stats::`.
- P5. Suggests says `xgboost (>= 3.0.0)` (inclusive `iterationrange`,
  matrix output for multiclass).
- P6. `inst/demo` clashed with R’s `demo/`, the headers pointed to
  `r/explainerdashboard`, and sourcing them did not start the app. Now
  `inst/examples/classifier/app.R` and `inst/examples/regression/app.R`,
  run with
  `shiny::runApp(system.file("examples", "classifier", package = "rexplainerdashboard"))`.
- P7. `.Rbuildignore` added (excludes this file).

## 2. Bugs (all reproduced first, all fixed and tested)

- B1. The “Positive class” dropdown never reached SHAP: contributions,
  SHAP summary and dependence stayed those of the last class. Binary
  models now use the mirror image for the other class (baseline `-b`
  log-odds, `1-b` probability); multiclass models use the per-class SHAP
  values.
- B2. Every render did `explainer$pos_label <- ...` on the shared object
  (not safe with several users). All methods take `pos_label =`; the
  modules pass it and never change the explainer.
- B3. What-if rows got wrong SHAP for randomForest, ranger, lm/glm and
  kernel models (computed against the single edited row; randomForest:
  baseline = the row’s own prediction, all contributions 0). Now
  explained against the explainer’s background data; an edited row gives
  the same values as the stored row.
- B4. PDP of a one-hot group matched “male” to both `Sex_female` and
  `Sex_male`. One function (`cat_level_cols()`) now maps levels to
  columns everywhere.
- B5. Waterfall: the “prediction” bar had height 0 and with fewer
  features shown the bars did not add up. Now an “other features (n)”
  bar and a real prediction bar; the table has “Other features combined”
  and “Final prediction”.
- B6. Lift curve baseline ran from 200 down to 1. Now a cumulative-gains
  chart (model, random, perfect model, cutoff line) as in the Python
  version.
- B7. randomForest per-tree predictions compared votes with the display
  labels (always 0 with `labels =`).
- B8. ranger: per-tree predictions crashed for probability forests; a
  classification forest without `probability = TRUE` gave class codes as
  “probabilities” (now refused with a clear message).
- B9. Decision paths and diagrams existed only for xgboost and
  randomForest. All four backends now share one node table
  ([`get_tree_table()`](reference/get_tree_table.md)); ranger and
  lightgbm paths work.
- B10. xgboost multiclass failed at construction (probability matrix
  flattened).
- B11. xgboost decision path ignored the tree’s `Missing` branch.
- B12. [`n_trees()`](reference/n_trees.md) counted trees, not boosting
  rounds.
- B13. Permutation importance shuffled one-hot columns one by one and
  was not reproducible. Groups are now shuffled as one feature, with a
  seed (the user’s random stream is restored), 5 repeats, R-squared for
  regression (as Python).
- B14. The -999 missing-value fill was drawn as data. Now left out of
  dependence plots, grey in the SHAP summary, shown as “missing” in
  tables, and left out of the what-if default (median).
- B15. “Random” with an empty filter raised an error in the observer;
  now a notice.
- B16. The Decision Trees tab ignored the positive class.
- B17. A classifier without `y` broke; now predictions and SHAP work,
  metrics say they need `y`, and the dashboard leaves out the
  performance tab.
- B18. The SHAP scale was not stated. New field `model_output`
  (“logodds”, “probability”, “raw”); axis titles say “SHAP value
  (log-odds)” etc.

Minor:

- m1. SHAP summary jitter is now fixed (no random numbers, points stay
  put).
- m2. Importance bars show the feature description on hover.
- m3. ROC/PR curves computed in one pass (20 000 rows: 0.003 s).
- m4. Index dropdowns use server-side selectize.
- m5. Dead code removed.
- m6. A row with no one-hot column set shows as NA (kept; it is what the
  data says: one test passenger has all Sex columns 0).
- m7. Linear SHAP now stops with a clear message when coefficients do
  not match columns (use `shap = "kernel"`), instead of dropping
  features silently.
- m8. No named helper defined inside another function any more.
- m9. Multiclass randomForest/ranger use kernel SHAP (treeshap explains
  one output only); `shap_method` says so.
- m10. Large data (checked with 20 730 rows, xgboost): SHAP 0.5 s,
  permutation importance 0.4 s, metrics 0.01 s. The detailed SHAP
  summary sent 25 MB of plot data to the browser; it now draws at most 2
  000 evenly spaced rows (dependence plots 5 000), always keeping a
  highlighted row (Python’s `plot_sample`). SHAP interaction values took
  20 s; now computed for at most `explainer$interaction_rows` (2 000)
  rows with a vectorised merge: 1.9 s.
- m11. What-if speed with forests: each edit rebuilt treeshap’s model of
  the forest (0.43 s per row for 500 trees and 2 000 rows); it is now
  built once, and the last edited row is remembered (the chart and the
  table ask for the same row): 0.07 s.

## 3. Missing compared with the Python library

- F1. `plot_*()` methods on the explainer for the console, RStudio,
  Quarto: `plot_importances()`, `plot_shap_summary()`,
  `plot_dependence()`, `plot_contributions()`, `plot_pdp()`,
  `plot_interactions()`, `plot_interaction_dependence()`, classifier
  `plot_roc_auc()`, `plot_pr_auc()`, `plot_confusion_matrix()`,
  `plot_precision()`, `plot_lift_curve()`,
  `plot_cumulative_precision()`, `plot_classification()`, regression
  `plot_predicted_vs_actual()`, `plot_residuals()`,
  `plot_y_vs_feature()`.
- F2. `cats` as plain prefixes: `cats = c("Sex", "Deck", "Embarked")`.
- F3. “Feature Interactions” tab (xgboost, ranger, randomForest): mean
  \|interaction\| bars or dots per feature, click to show the pair’s
  interaction dependence plot.
- F4. `ExplainerDashboard(explainer, simple = TRUE)`: one page.
- F5. Static HTML report:
  `save_dashboard_html(explainer, "report.html")`: importances,
  performance (metrics table and plots), SHAP summary and dependence,
  three example predictions. One self-contained file (~4.5 MB, scripts
  inlined with htmltools, no pandoc) or `selfcontained = FALSE` for a
  file plus a scripts folder. Checked in Chrome: 14 plots, no JS errors.
- F6. Multiclass SHAP (xgboost, lightgbm; forests via kernel SHAP),
  decision paths per class, and a k x k confusion matrix
  (`binary = FALSE`; an “All classes” checkbox in the dashboard for
  multiclass models).
- F7. Dashboard without `y` (no performance tab, no label filter, no
  permutation importances).
- F8. Show/hide options per component: instead of Python’s dozens of
  `hide_*` flags, the README shows how to build a layout from the
  exported modules (example tested with
  [`shiny::testServer()`](https://rdrr.io/pkg/shiny/man/testServer.html));
  `tabs =` picks tabs.
- F9. lightgbm decision paths.
- Not planned: ExplainerHub and the CLI/YAML config. In R a dashboard is
  deployed as a Shiny app; a hub would need its own design.

## 4. Tests and documentation

- T1. Tests for every bug above, all backends, the plots, and every
  tab’s server
  ([`shiny::testServer()`](https://rdrr.io/pkg/shiny/man/testServer.html)),
  in `tests/testthat/`.
- T2. README rewritten for the current state (install, quickstart,
  console use, supported models table, ported vs not); its code examples
  were run. NEWS.md added.
- T3. Vignette `vignettes/rexplainerdashboard.Rmd` (“Explaining a model
  with rexplainerdashboard”): metrics, importances, one passenger for
  both classes, what-if, PDP, decision path, dashboard and report. Text
  outputs are run; plot and app chunks are shown, not run (keeps the
  page at 27 KB instead of ~4 MB of plotly). Built by `R CMD check`
  (Status OK).

## 5. Decisions

- Credit for the Python original (asked for 2026-11-30): Oege Dijk is in
  DESCRIPTION as copyright holder (`role = "cph"`, with a comment on
  what comes from his library), `Copyright: See file inst/COPYRIGHTS`,
  and `inst/COPYRIGHTS` carries his MIT notice (“Copyright (c) 2019 Oege
  Dijk”, text checked against the Python repository) and lists the
  bundled files (titanic CSVs, feature descriptions, one-hot groups).
  README and the dataset help pages credit him. `LICENSE` keeps your
  name for the R code.
- Code style (asked for 2026-11-30): the whole package (R/, tests,
  example apps, README and vignette code) is in the style of styling.md:
  compact spacing, `if(`/`for(` with a one-statement body on the next
  line, an explicit [`return()`](https://rdrr.io/r/base/function.html)
  at the end of every named function (280 added), lines of at most 100
  characters with continued lines under their bracket, `%>%` chains (no
  `|>`; `%>%` imported from plotly), the `####` banner of rwf above
  every function. Repeated UI pieces became helpers (`two_columns()`,
  `features_input()`, `feature_select()`, `widget_column()`); long
  strings were cut at full stops; long nested or inline-if expressions
  were named once. Checked: every layout step parses to the same code as
  before; 425 test expectations pass; `R CMD check` Status OK; both demo
  apps render every tab in Chrome and clicking still works. The tools
  are in `dev/` (see `dev/README.md`), so code added later can be
  restyled the same way. Two choices to look at: R6 classes and lists of
  methods use a two-space indent instead of lining up under `R6Class(`
  (that would push method bodies past column 60); a few error messages
  were shortened to fit 100 characters.
- `generate_package.R` (asked for 2026-11-30), like the one in snp and
  your other packages: document, test, reinstall (with the vignette),
  load, pkgdown site in `docs/` (`_pkgdown.yml`: Bootstrap 5, flatly, no
  URL yet), PDF manual, source tarball. Run once outside RStudio: every
  step worked; the package is installed in your R library, loads with
  [`library(rexplainerdashboard)`](https://rdrr.io/r/base/library.html),
  has 125 help topics, the vignette and both example apps.
  `.Rbuildignore` now keeps the script, site, PDF and tarball out of the
  package, as in snp. pkgdown also turned TODO.md into a page of the
  site (`docs/TODO.html`).
- Aesthetics of the dashboard (asked for 2026-11-30), following the
  dataviz guide: Bootstrap 5 with flatly
  ([`dashboard_theme()`](reference/dashboard_theme.md)), every view in a
  card with a title and a one-line note, the class selector in the
  navbar, shorter tab names so it fits; plot colours from the validated
  palette (checked with its validator: the 3 scatter colours and the
  blue ramp pass), solid hairline grid, 2px lines, 8px markers, grey
  reference lines, labels only on totals; a horizontal waterfall; a
  large probability instead of the 2-slice pie; striped compact tables;
  dependence colours capped at 3 categories plus “other”. Checked:
  tests, `R CMD check` Status OK, every tab in Chrome without errors,
  clicking still links the plots. Not done: a dark mode, rounded bar
  ends (plotly.js 2.25 here has no `barcornerradius`).
- The folder is not under git. `git init` before the next round of
  changes.
- Version: NEWS.md lists all changes under 0.1.0, the version in
  DESCRIPTION (never released); bump it when you release.
- roxygen2 8 replaced `RoxygenNote: 7.3.2` in DESCRIPTION by
  `Config/roxygen2/version: 8.1.1`.
