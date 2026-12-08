# SHAP Shiny modules: summary, dependence, contributions

`mod_shap_summary_server()` and `mod_shap_dependence_server()` replicate
the Python library's `ShapSummaryDependenceConnector`: clicking a point
(detailed mode) or bar (aggregate mode) in the summary plot updates
which feature/observation the dependence plot shows - via
`plotly::event_data("plotly_click", source=)` reading `customdata`
(packed as `"feature::index"`) rather than parsing hover text.

## Usage

``` r
mod_shap_summary_ui(id, explainer)

mod_shap_summary_server(id, explainer, pos_label = NULL)

mod_shap_dependence_ui(id, explainer)

mod_shap_dependence_server(id, explainer, pos_label = NULL, click = NULL)

mod_contributions_graph_ui(id, explainer)

mod_contributions_graph_server(
  id,
  explainer,
  index = NULL,
  X_row = NULL,
  pos_label = NULL
)

mod_contributions_table_ui(id)

mod_contributions_table_server(
  id,
  explainer,
  index = NULL,
  X_row = NULL,
  pos_label = NULL
)

mod_interaction_summary_ui(id, explainer)

mod_interaction_summary_server(id, explainer, pos_label = NULL)

mod_interaction_dependence_ui(id, explainer)

mod_interaction_dependence_server(
  id,
  explainer,
  pos_label = NULL,
  selection = NULL
)
```

## Arguments

- id:

  module id

- explainer:

  a ClassifierExplainer or RegressionExplainer

- pos_label:

  reactive() of the positive class (classifiers), or NULL

- click:

  optional reactive() of `list(feature=, index=)` from
  `mod_shap_summary_server()` - selecting the feature/observation to
  show

- index:

  reactive() of a stored index (mutually exclusive with `X_row`)

- X_row:

  reactive() of a 1-row encoded data.frame

- selection:

  optional reactive() of `list(col =, feature =, index =)` from
  `mod_interaction_summary_server()`

## Functions

- `mod_shap_summary_ui()`: UI: SHAP summary (aggregate bar / detailed
  beeswarm)

- `mod_shap_summary_server()`: server: returns a reactive list(feature=,
  index=) of the last clicked point (index is NULL in aggregate mode -
  no per-observation dots)

- `mod_shap_dependence_ui()`: UI: SHAP dependence plot + controls

- `mod_shap_dependence_server()`: server

- `mod_contributions_graph_ui()`: UI: SHAP contribution waterfall for
  one observation

- `mod_contributions_graph_server()`: server

- `mod_contributions_table_ui()`: UI: SHAP contributions as a table

- `mod_contributions_table_server()`: server

- `mod_interaction_summary_ui()`: UI: SHAP interaction summary for one
  feature (bars or dots)

- `mod_interaction_summary_server()`: server: returns a reactive
  list(col =, feature =, index =): the selected feature and the last
  clicked partner feature / observation

- `mod_interaction_dependence_ui()`: UI: SHAP interaction dependence
  plot

- `mod_interaction_dependence_server()`: server
