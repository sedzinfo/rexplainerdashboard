# Changelog

## rexplainerdashboard 0.1.0

### New

- A new look: Bootstrap 5 (flatly, as the pkgdown sites) with every view
  in a card, the positive class at the right of the navbar, the colors
  of a validated color-blind-safe palette (blue/red for the sign of a
  SHAP value, one-hue blue for magnitudes), a horizontal waterfall, the
  predicted probability as one large number instead of a pie chart,
  striped tables.
  [`get_dashboard_theme()`](../reference/get_dashboard_theme.md) is the
  default theme; pass your own
  [`bslib::bs_theme()`](https://rstudio.github.io/bslib/reference/bs_theme.html)
  as `bootstrap`.
- `explainer$plot_*()` methods: every view of the dashboard as a plotly
  figure for the console, RStudio or Quarto.
- Feature Interactions tab (SHAP interaction values; xgboost, ranger,
  randomForest), with click-linked summary and dependence plots.
- `run_app(simple = TRUE)`: the main views on one page.
- [`save_dashboard_html()`](../reference/save_dashboard_html.md): a
  static, self-contained HTML report (Python’s `to_html()`).
- Decision paths and tree diagrams for ranger and lightgbm (were xgboost
  and randomForest only); multiclass boosters show the tree of the
  chosen class.
- Multiclass SHAP for xgboost and lightgbm; multiclass forests use
  kernel SHAP.
- `cats` accepts plain prefixes: `cats = c("Sex", "Deck")`.
- Explainers work without `y` (the dashboard leaves out the performance
  tab).
- `units` and `model_output` fields; plot axes state the SHAP scale.
- Multiclass models: a k x k confusion matrix
  (`compute_confusion_matrix(binary = FALSE)`, an “All classes” checkbox
  in the dashboard).
- Large data: scatter plots draw at most 2 000/5 000 evenly spaced rows
  (keeping a highlighted row), SHAP interactions use at most
  `interaction_rows` rows.
- Vignette:
  [`vignette("rexplainerdashboard")`](../articles/rexplainerdashboard.md).

### Fixed

- The positive-class dropdown now reaches the SHAP views (contributions,
  summary, dependence), and it is passed to the explainer instead of
  being stored in it, so one app can serve several users.
- What-if rows of randomForest, ranger, linear and kernel-SHAP models
  were explained against the edited row itself (contributions all 0).
- PDP of a one-hot group matched “male” to `Sex_female` too.
- Waterfall plot: the prediction bar had height 0, and features left out
  by “Number of features” were dropped instead of shown as “other
  features”.
- Lift curve baseline ran from n down to 1; it is now a cumulative-gains
  chart.
- randomForest per-tree predictions were always 0 with `labels =`;
  ranger per-tree predictions crashed for probability forests; ranger
  classification forests without `probability = TRUE` are refused.
- xgboost multiclass explainers failed;
  [`get_n_trees()`](../reference/get_n_trees.md) counted trees, not
  rounds; xgboost decision paths ignored the `Missing` branch.
- Permutation importance shuffles a one-hot group as one feature and is
  reproducible (seeded, the caller’s random stream is kept).
- The `na_fill` value (-999) is no longer plotted as data.
- “Random” with an empty filter no longer raises an error.
- ROC and PR curves are computed in one pass.

### Package

- Every function name starts with a verb:
  [`run_app()`](../reference/run_app.md), `plot_*()`,
  [`get_titanic_survival()`](../reference/get_titanic_survival.md),
  `explainer$compute_metrics()`, `explainer$report_metrics()`, …; the
  tab modules are `mod_tab_*()`.
- Every function has a help page with examples, and `R CMD check` runs
  them all.
- [`build_demo_explainer()`](../reference/build_demo_explainer.md): a
  small explainer of the titanic data in one line, for examples and
  tests.
- NAMESPACE and help pages generated with roxygen2; internal helpers are
  no longer exported. `LICENSE` file added. Unused `DALEX` and `shinyjs`
  imports removed. Demo apps moved to `inst/examples/`. `R CMD check`
  passes cleanly.
