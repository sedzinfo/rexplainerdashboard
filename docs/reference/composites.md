# Composite (tab-level) Shiny modules

Each composite owns whatever cross-cutting reactive state its child
modules need (a shared `index`, `cutoff`, or `highlight`
reactiveVal/reactive)

- replacing Python's
  `IndexConnector`/`CutoffConnector`/`HighlightConnector`
  broadcast-callback classes with plain Shiny reactives passed as
  arguments. `pos_label` is the one piece of state shared across an
  entire dashboard (not just one tab), so it is passed in from
  [`ExplainerDashboard()`](https://sedzinfo.github.io/rexplainerdashboard/reference/ExplainerDashboard.md)
  instead of being owned locally.

## Usage

``` r
composite_importances_ui(id, explainer)

composite_importances_server(id, explainer, pos_label = NULL, ...)

composite_classifier_stats_ui(id, explainer)

composite_classifier_stats_server(id, explainer, pos_label = NULL, ...)

composite_regression_stats_ui(id, explainer)

composite_regression_stats_server(id, explainer, ...)

composite_individual_predictions_ui(id, explainer)

composite_individual_predictions_server(id, explainer, pos_label = NULL, ...)

composite_whatif_ui(id, explainer)

composite_whatif_server(id, explainer, pos_label = NULL, ...)

composite_shap_dependence_ui(id, explainer)

composite_shap_dependence_server(id, explainer, pos_label = NULL, ...)

composite_interactions_ui(id, explainer)

composite_interactions_server(id, explainer, pos_label = NULL, ...)

composite_decision_trees_ui(id, explainer)

composite_decision_trees_server(id, explainer, pos_label = NULL, ...)

composite_simple_ui(id, explainer)

composite_simple_server(id, explainer, pos_label = NULL, ...)
```

## Arguments

- id:

  module id

- explainer:

  a ClassifierExplainer or RegressionExplainer

- pos_label:

  reactive() of the positive class (classifiers), or NULL

- ...:

  ignored (lets every composite server take the same arguments)

## Functions

- `composite_importances_ui()`: Feature Importances tab

- `composite_importances_server()`: Feature Importances tab

- `composite_classifier_stats_ui()`: Classification performance tab

- `composite_classifier_stats_server()`: Classification performance tab

- `composite_regression_stats_ui()`: Regression performance tab

- `composite_regression_stats_server()`: Regression performance tab

- `composite_individual_predictions_ui()`: Individual Predictions tab
  (index-driven)

- `composite_individual_predictions_server()`: Individual Predictions
  tab (index-driven)

- `composite_whatif_ui()`: What-if tab (manual-feature-input driven)

- `composite_whatif_server()`: What-if tab (manual-feature-input driven)

- `composite_shap_dependence_ui()`: SHAP Feature Dependence tab
  (click-linked summary+dependence)

- `composite_shap_dependence_server()`: SHAP Feature Dependence tab
  (click-linked summary+dependence)

- `composite_interactions_ui()`: SHAP Feature Interactions tab (xgboost,
  ranger and randomForest models; click a bar or dot to show that pair)

- `composite_interactions_server()`: SHAP Feature Interactions tab

- `composite_decision_trees_ui()`: Decision Trees tab (tree-ensemble
  models only)

- `composite_decision_trees_server()`: Decision Trees tab (tree-ensemble
  models only)

- `composite_simple_ui()`: Single page with the main views
  (`ExplainerDashboard(simple = TRUE)`): importances, model performance,
  SHAP summary and dependence, one prediction

- `composite_simple_server()`: Single page with the main views
