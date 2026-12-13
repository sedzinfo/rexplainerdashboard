# Overview Shiny modules: importances, feature descriptions, partial dependence

Overview Shiny modules: importances, feature descriptions, partial
dependence

## Usage

``` r
mod_importances_ui(id, explainer)

mod_importances_server(id, explainer, pos_label = NULL)

mod_feature_descriptions_ui(id)

mod_feature_descriptions_server(id, explainer, pos_label = NULL)

mod_pdp_ui(id, explainer)

mod_pdp_server(id, explainer, index = NULL, X_row = NULL, pos_label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a ClassifierExplainer or RegressionExplainer

- pos_label:

  reactive() of the positive class (classifiers), or NULL

- index:

  reactive() of a stored index (mutually exclusive with `X_row`)

- X_row:

  reactive() of a 1-row encoded data.frame, e.g. from
  [`mod_feature_input_server()`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_feature_input.md)

## Functions

- `mod_importances_ui()`: UI: feature-importances bar chart + controls

- `mod_importances_server()`: server

- `mod_feature_descriptions_ui()`: UI: feature descriptions table

- `mod_feature_descriptions_server()`: server

- `mod_pdp_ui()`: UI: partial dependence plot + controls

- `mod_pdp_server()`: server
