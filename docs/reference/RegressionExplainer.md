# RegressionExplainer: wraps a fitted regression model for explanation and dashboards

You will not normally construct this directly - use
[`build_explainer()`](build_explainer.md). See
[BaseExplainer](BaseExplainer.md) for the shared methods.

## Super class

[`BaseExplainer`](BaseExplainer.md) -\> `RegressionExplainer`

## Active bindings

- `residuals`:

  observed minus predicted values

- `abs_residuals`:

  absolute residuals

## Methods

### Public methods

- [`RegressionExplainer$random_index()`](#method-RegressionExplainer-random_index)

- [`RegressionExplainer$prediction_result_df()`](#method-RegressionExplainer-prediction_result_df)

- [`RegressionExplainer$metrics()`](#method-RegressionExplainer-metrics)

- [`RegressionExplainer$metrics_descriptions()`](#method-RegressionExplainer-metrics_descriptions)

- [`RegressionExplainer$plot_predicted_vs_actual()`](#method-RegressionExplainer-plot_predicted_vs_actual)

- [`RegressionExplainer$plot_residuals()`](#method-RegressionExplainer-plot_residuals)

- [`RegressionExplainer$plot_y_vs_feature()`](#method-RegressionExplainer-plot_y_vs_feature)

- [`RegressionExplainer$clone()`](#method-RegressionExplainer-clone)

Inherited methods

- [`BaseExplainer$calculate_properties()`](BaseExplainer.html#method-calculate_properties)
- [`BaseExplainer$columns_ranked_by_shap()`](BaseExplainer.html#method-columns_ranked_by_shap)
- [`BaseExplainer$description()`](BaseExplainer.html#method-description)
- [`BaseExplainer$description_list()`](BaseExplainer.html#method-description_list)
- [`BaseExplainer$dump()`](BaseExplainer.html#method-dump)
- [`BaseExplainer$get_X_cats_row()`](BaseExplainer.html#method-get_X_cats_row)
- [`BaseExplainer$get_X_row()`](BaseExplainer.html#method-get_X_row)
- [`BaseExplainer$get_col()`](BaseExplainer.html#method-get_col)
- [`BaseExplainer$get_contrib_df()`](BaseExplainer.html#method-get_contrib_df)
- [`BaseExplainer$get_contrib_summary_df()`](BaseExplainer.html#method-get_contrib_summary_df)
- [`BaseExplainer$get_descriptions_df()`](BaseExplainer.html#method-get_descriptions_df)
- [`BaseExplainer$get_idx()`](BaseExplainer.html#method-get_idx)
- [`BaseExplainer$get_idx_sample()`](BaseExplainer.html#method-get_idx_sample)
- [`BaseExplainer$get_importances_df()`](BaseExplainer.html#method-get_importances_df)
- [`BaseExplainer$get_index()`](BaseExplainer.html#method-get_index)
- [`BaseExplainer$get_index_list()`](BaseExplainer.html#method-get_index_list)
- [`BaseExplainer$get_interactions_df()`](BaseExplainer.html#method-get_interactions_df)
- [`BaseExplainer$get_mean_abs_shap_df()`](BaseExplainer.html#method-get_mean_abs_shap_df)
- [`BaseExplainer$get_permutation_importances_df()`](BaseExplainer.html#method-get_permutation_importances_df)
- [`BaseExplainer$get_shap_base_value()`](BaseExplainer.html#method-get_shap_base_value)
- [`BaseExplainer$get_shap_row()`](BaseExplainer.html#method-get_shap_row)
- [`BaseExplainer$get_shap_values_df()`](BaseExplainer.html#method-get_shap_values_df)
- [`BaseExplainer$get_y()`](BaseExplainer.html#method-get_y)
- [`BaseExplainer$index_exists()`](BaseExplainer.html#method-index_exists)
- [`BaseExplainer$initialize()`](BaseExplainer.html#method-initialize)
- [`BaseExplainer$interactions_available()`](BaseExplainer.html#method-interactions_available)
- [`BaseExplainer$mean_abs_shap_df()`](BaseExplainer.html#method-mean_abs_shap_df)
- [`BaseExplainer$ordered_cats()`](BaseExplainer.html#method-ordered_cats)
- [`BaseExplainer$pdp_df()`](BaseExplainer.html#method-pdp_df)
- [`BaseExplainer$permutation_importances()`](BaseExplainer.html#method-permutation_importances)
- [`BaseExplainer$plot_contributions()`](BaseExplainer.html#method-plot_contributions)
- [`BaseExplainer$plot_dependence()`](BaseExplainer.html#method-plot_dependence)
- [`BaseExplainer$plot_importances()`](BaseExplainer.html#method-plot_importances)
- [`BaseExplainer$plot_interaction_dependence()`](BaseExplainer.html#method-plot_interaction_dependence)
- [`BaseExplainer$plot_interactions()`](BaseExplainer.html#method-plot_interactions)
- [`BaseExplainer$plot_pdp()`](BaseExplainer.html#method-plot_pdp)
- [`BaseExplainer$plot_shap_summary()`](BaseExplainer.html#method-plot_shap_summary)
- [`BaseExplainer$print()`](BaseExplainer.html#method-print)
- [`BaseExplainer$shap_interactions_cats()`](BaseExplainer.html#method-shap_interactions_cats)
- [`BaseExplainer$shap_values_df_cats()`](BaseExplainer.html#method-shap_values_df_cats)
- [`BaseExplainer$top_shap_interactions()`](BaseExplainer.html#method-top_shap_interactions)

------------------------------------------------------------------------

### `RegressionExplainer$random_index()`

A random row name, optionally within a range of observed or predicted
values.

#### Usage

    RegressionExplainer$random_index(
      y_min = NULL,
      y_max = NULL,
      pred_min = NULL,
      pred_max = NULL,
      ...
    )

#### Arguments

- `y_min, y_max`:

  range of the observed value

- `pred_min, pred_max`:

  range of the predicted value

- `...`:

  ignored

------------------------------------------------------------------------

### `RegressionExplainer$prediction_result_df()`

Predicted (and observed) value of one row.

#### Usage

    RegressionExplainer$prediction_result_df(index = NULL, X_row = NULL, round = 3)

#### Arguments

- `index`:

  a row name

- `X_row`:

  a 1-row data.frame of encoded columns (what-if)

- `round`:

  number of decimals

------------------------------------------------------------------------

### `RegressionExplainer$metrics()`

Performance metrics.

#### Usage

    RegressionExplainer$metrics()

------------------------------------------------------------------------

### `RegressionExplainer$metrics_descriptions()`

The metrics as a table with a description of each.

#### Usage

    RegressionExplainer$metrics_descriptions(round = 3)

#### Arguments

- `round`:

  number of decimals

------------------------------------------------------------------------

### `RegressionExplainer$plot_predicted_vs_actual()`

Predicted against observed values.

#### Usage

    RegressionExplainer$plot_predicted_vs_actual()

------------------------------------------------------------------------

### `RegressionExplainer$plot_residuals()`

Residuals against the predicted or observed values.

#### Usage

    RegressionExplainer$plot_residuals(
      vs_actual = FALSE,
      residuals = c("difference", "ratio", "log-ratio")
    )

#### Arguments

- `vs_actual`:

  against the observed instead of the predicted values

- `residuals`:

  "difference", "ratio" or "log-ratio"

------------------------------------------------------------------------

### `RegressionExplainer$plot_y_vs_feature()`

Observed, predicted or residual values against one feature.

#### Usage

    RegressionExplainer$plot_y_vs_feature(
      col,
      display = c("observed", "predicted", "difference", "ratio", "log-ratio")
    )

#### Arguments

- `col`:

  feature name

- `display`:

  "observed", "predicted", "difference", "ratio" or "log-ratio"

------------------------------------------------------------------------

### `RegressionExplainer$clone()`

The objects of this class are cloneable with this method.

#### Usage

    RegressionExplainer$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.
