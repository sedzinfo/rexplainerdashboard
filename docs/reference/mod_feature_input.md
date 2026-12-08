# What-if manual feature editor module

One input per (merged-categorical) feature; `mod_feature_input_server()`
returns a reactive 1-row data.frame re-expanded back into the model's
*encoded* column space (onehot columns), ready to pass as `X_row` to any
explainer method (`get_contrib_df()`, `pdp_df()`,
`prediction_result_df()`, ...).

## Usage

``` r
mod_feature_input_ui(id, explainer, n_cols = 3)

mod_feature_input_server(id, explainer, load_from = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a ClassifierExplainer or RegressionExplainer

- n_cols:

  number of columns of inputs

- load_from:

  optional reactive() of an index string; when it changes, the inputs
  are populated from that stored observation (mirrors the Python what-if
  tab's `IndexConnector` into `FeatureInputComponent`)

## Functions

- `mod_feature_input_ui()`: UI: one input widget per feature + a "load
  from observation" control

- `mod_feature_input_server()`: server: returns a reactive 1-row encoded
  data.frame
