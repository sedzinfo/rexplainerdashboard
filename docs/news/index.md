# Changelog

## rexplainerdashboard 0.2.0

### New

- A new look: Bootstrap 5 (flatly, as the pkgdown sites) with every view
  in a card, the positive class at the right of the navbar, the colors
  of a validated color-blind-safe palette (blue/red for the sign of a
  SHAP value, one-hue blue for magnitudes), a horizontal waterfall, the
  predicted probability as one large number instead of a pie chart,
  striped tables.
  [`get_dashboard_theme()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_dashboard_theme.md)
  is the default theme; pass your own
  [`bslib::bs_theme()`](https://rstudio.github.io/bslib/reference/bs_theme.html)
  as `bootstrap`.
- `explainer$plot_*()` methods: every view of the dashboard as a plotly
  figure for the console, RStudio or Quarto.
- Feature Interactions tab (SHAP interaction values; xgboost, ranger,
  randomForest), with click-linked summary and dependence plots.
- `run_app(simple = TRUE)`: the main views on one page.
- [`save_dashboard_html()`](https://sedzinfo.github.io/rexplainerdashboard/reference/save_dashboard_html.md):
  a static, self-contained HTML report (Python’s `to_html()`).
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
  [`vignette("rexplainerdashboard")`](https://sedzinfo.github.io/rexplainerdashboard/articles/rexplainerdashboard.md).
- [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)
  takes the options of the tabs by name, as the `**kwargs` of Python:
  `cutoff`, `show_metrics`, `no_permutations`, `orientation`,
  `feature_filters` and the what-if inputs. A misspelled option stops
  with an error.
- A Download menu in the navbar saves all tabs or one tab, with the
  current selections, as one HTML file (`run_app(download=FALSE)` hides
  it).
- `run_app(logins=)`: a username and a password before the dashboard
  opens (basic authentication).
- Tabs of your own:
  [`build_tab()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_tab.md)
  makes one from a `title`, a `ui` and a `server` function, and a
  `report` function for the Download menu. Put it in
  `run_app(tabs=list(...))` next to the built-in tabs.
- [`save_dashboard_html()`](https://sedzinfo.github.io/rexplainerdashboard/reference/save_dashboard_html.md)
  covers every tab, also what if, interactions and trees, with the
  feature descriptions, the prediction and the contributions tables; it
  takes `tabs` and the options of
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md),
  and the page works on phones.
- “Random” picks a row by predicted probability or percentile
  (classifiers), by predicted or observed value and residual
  (regression), and by feature values (`feature_filters`).
- A slider next to the cutoff: the share of rows labeled positive.
- What-if inputs: `input_features`, `hide_features`, `sort_features`,
  `n_cols`, `fill_row_first`, ranges and steps from the data or
  `feature_input_ranges`; a one-hot group with rows that have no level
  set offers that value too.
- More plot options:
  - calibration: bins of equal size, and every class
  - confusion matrix: the share of each observed or predicted class
  - lift curve: counts, and no perfect model
  - log axes
  - partial dependence: without missing values, a chosen number of
    single-row lines and an order of the categories
  - values against a feature: a winsorized axis and chosen categories
  - dependence: without outliers, a marked row, chosen categories and
    the interaction both ways
  - contributions as vertical bars, and the percentile of a prediction
  - `plot_interactions(detailed=TRUE)` and
    [`plot_decision_tree()`](https://sedzinfo.github.io/rexplainerdashboard/reference/plot_decision_tree.md)
- Explainer: rows loaded when asked for (`set_X_row_func()`,
  `set_y_func()`, `set_index_list_func()`, `set_index_exists_func()`),
  SHAP values computed elsewhere (`set_shap_values()`,
  `set_shap_interaction_values()`), `show_metrics`,
  `permutation_metric`, cross-validated metrics (`cv` with `fit_fn`),
  `cats_notencoded`, `shap_kwargs`, `compute_memory_usage()`,
  `get_prediction()` and `get_prediction_percentile()`.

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
  [`get_n_trees()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_n_trees.md)
  counted trees, not rounds; xgboost decision paths ignored the
  `Missing` branch.
- Permutation importance shuffles a one-hot group as one feature and is
  reproducible (seeded, the caller’s random stream is kept).
- The `na_fill` value (-999) is no longer plotted as data.
- “Random” with an empty filter no longer raises an error.
- ROC and PR curves are computed in one pass.
- The self-contained HTML report drew no plots on Windows: reading
  plotly.js as text stopped each line at the byte 0x1A in one of its
  strings. The scripts are now read and written as bytes.
- The classification plot was 700 pixels wide in the HTML report, wider
  than a phone: `width=0.3` went to the figure instead of the bars.
- A model fitted on factor, character or logical columns instead of
  one-hot columns: these columns are categorical features now
  (`explainer$cat_cols`). Their partial dependence shows a bar per level
  instead of stopping with an error, their dependence plots are box
  plots, and the what-if inputs keep the levels of a factor and offer
  only the levels that occur.
- On phones, long feature names no longer squeeze the bar charts: their
  labels break onto two lines. The feature descriptions table fits the
  screen, as do the tables of the HTML report.
- [`plot_y_vs_feature()`](https://sedzinfo.github.io/rexplainerdashboard/reference/plot_y_vs_feature.md)
  leaves out the rows with a missing feature value without a warning
  from plotly.

### Package

- Every function name starts with a verb:
  [`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md),
  `plot_*()`,
  [`get_titanic_survival()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_titanic_survival.md),
  `explainer$compute_metrics()`, `explainer$report_metrics()`, …; the
  tab modules are `mod_tab_*()`.
- Every function has a help page with examples, and `R CMD check` runs
  them all.
- [`build_demo_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_demo_explainer.md):
  a small explainer of the titanic data in one line, for examples and
  tests.
- NAMESPACE and help pages generated with roxygen2; internal helpers are
  no longer exported. `LICENSE` file added. Unused `DALEX` and `shinyjs`
  imports removed. Demo apps moved to `inst/examples/`. `R CMD check`
  passes cleanly.
- License changed from MIT to GPL-3. The MIT notice of the Python
  explainerdashboard, whose titanic data and feature descriptions come
  with the package, stays in `inst/COPYRIGHTS`.

## rexplainerdashboard 0.1.0

- The first R port of the Python library explainerdashboard, under that
  name. Not released.
