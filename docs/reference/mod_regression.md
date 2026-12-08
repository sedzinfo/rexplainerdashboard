# Regression performance Shiny modules

Regression performance Shiny modules

## Usage

``` r
mod_regression_summary_ui(id)

mod_regression_summary_server(id, explainer)

mod_predicted_vs_actual_ui(id)

mod_predicted_vs_actual_server(id, explainer)

mod_residuals_ui(id)

mod_residuals_server(id, explainer)

mod_regression_vs_col_ui(id, explainer)

mod_regression_vs_col_server(id, explainer)

mod_regression_prediction_summary_ui(id)

mod_regression_prediction_summary_server(
  id,
  explainer,
  index = NULL,
  X_row = NULL
)
```

## Arguments

- id:

  module id

- explainer:

  a RegressionExplainer

- index:

  reactive() of a stored index (mutually exclusive with `X_row`)

- X_row:

  reactive() of a 1-row encoded data.frame

## Functions

- `mod_regression_summary_ui()`: UI: regression metrics table

- `mod_regression_summary_server()`: server

- `mod_predicted_vs_actual_ui()`: UI: predicted-vs-actual scatter

- `mod_predicted_vs_actual_server()`: server

- `mod_residuals_ui()`: UI: residuals plot + controls

- `mod_residuals_server()`: server

- `mod_regression_vs_col_ui()`: UI: y/predicted/residuals vs an
  arbitrary feature

- `mod_regression_vs_col_server()`: server

- `mod_regression_prediction_summary_ui()`: UI: predicted value table
  for one observation

- `mod_regression_prediction_summary_server()`: server
