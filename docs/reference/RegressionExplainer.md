# Explain a regression model

Explains a fitted regression model: its predictions, its performance and
its SHAP values.

## Details

Build one with
[`build_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md)
(`type="regression"`) or
[`build_demo_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_demo_explainer.md).
It inherits the fields and methods of
[BaseExplainer](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.md).

## Super class

[`BaseExplainer`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.md)
-\> `RegressionExplainer`

## Active bindings

- `residuals`:

  observed minus predicted values

- `abs_residuals`:

  absolute residuals

## Methods

### Public methods

- [`RegressionExplainer$get_random_index()`](#method-RegressionExplainer-get_random_index)

- [`RegressionExplainer$get_prediction_result_df()`](#method-RegressionExplainer-get_prediction_result_df)

- [`RegressionExplainer$compute_metrics()`](#method-RegressionExplainer-compute_metrics)

- [`RegressionExplainer$report_metrics()`](#method-RegressionExplainer-report_metrics)

- [`RegressionExplainer$plot_predicted_vs_actual()`](#method-RegressionExplainer-plot_predicted_vs_actual)

- [`RegressionExplainer$plot_residuals()`](#method-RegressionExplainer-plot_residuals)

- [`RegressionExplainer$plot_y_vs_feature()`](#method-RegressionExplainer-plot_y_vs_feature)

- [`RegressionExplainer$clone()`](#method-RegressionExplainer-clone)

Inherited methods

- [`BaseExplainer$calculate_properties()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-calculate_properties)
- [`BaseExplainer$check_index()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-check_index)
- [`BaseExplainer$check_interactions_available()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-check_interactions_available)
- [`BaseExplainer$compute_mean_abs_shap_df()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-compute_mean_abs_shap_df)
- [`BaseExplainer$compute_memory_usage()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-compute_memory_usage)
- [`BaseExplainer$compute_pdp_df()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-compute_pdp_df)
- [`BaseExplainer$compute_permutation_importances()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-compute_permutation_importances)
- [`BaseExplainer$compute_shap_interactions_cats()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-compute_shap_interactions_cats)
- [`BaseExplainer$dump()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-dump)
- [`BaseExplainer$get_X_cats_row()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_X_cats_row)
- [`BaseExplainer$get_X_row()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_X_row)
- [`BaseExplainer$get_col()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_col)
- [`BaseExplainer$get_columns_ranked_by_shap()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_columns_ranked_by_shap)
- [`BaseExplainer$get_contrib_df()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_contrib_df)
- [`BaseExplainer$get_contrib_summary_df()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_contrib_summary_df)
- [`BaseExplainer$get_description()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_description)
- [`BaseExplainer$get_description_list()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_description_list)
- [`BaseExplainer$get_descriptions_df()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_descriptions_df)
- [`BaseExplainer$get_idx()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_idx)
- [`BaseExplainer$get_idx_sample()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_idx_sample)
- [`BaseExplainer$get_importances_df()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_importances_df)
- [`BaseExplainer$get_index()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_index)
- [`BaseExplainer$get_index_list()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_index_list)
- [`BaseExplainer$get_interactions_df()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_interactions_df)
- [`BaseExplainer$get_mean_abs_shap_df()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_mean_abs_shap_df)
- [`BaseExplainer$get_ordered_cats()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_ordered_cats)
- [`BaseExplainer$get_permutation_importances_df()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_permutation_importances_df)
- [`BaseExplainer$get_pred_percentiles()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_pred_percentiles)
- [`BaseExplainer$get_prediction()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_prediction)
- [`BaseExplainer$get_prediction_percentile()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_prediction_percentile)
- [`BaseExplainer$get_shap_base_value()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_shap_base_value)
- [`BaseExplainer$get_shap_row()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_shap_row)
- [`BaseExplainer$get_shap_values_df()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_shap_values_df)
- [`BaseExplainer$get_shap_values_df_cats()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_shap_values_df_cats)
- [`BaseExplainer$get_top_shap_interactions()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_top_shap_interactions)
- [`BaseExplainer$get_y()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-get_y)
- [`BaseExplainer$initialize()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-initialize)
- [`BaseExplainer$plot_contributions()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-plot_contributions)
- [`BaseExplainer$plot_dependence()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-plot_dependence)
- [`BaseExplainer$plot_importances()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-plot_importances)
- [`BaseExplainer$plot_interaction_dependence()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-plot_interaction_dependence)
- [`BaseExplainer$plot_interactions()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-plot_interactions)
- [`BaseExplainer$plot_pdp()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-plot_pdp)
- [`BaseExplainer$plot_shap_summary()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-plot_shap_summary)
- [`BaseExplainer$print()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-print)
- [`BaseExplainer$reset_index_list()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-reset_index_list)
- [`BaseExplainer$set_X_row_func()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-set_X_row_func)
- [`BaseExplainer$set_index_exists_func()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-set_index_exists_func)
- [`BaseExplainer$set_index_list_func()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-set_index_list_func)
- [`BaseExplainer$set_shap_interaction_values()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-set_shap_interaction_values)
- [`BaseExplainer$set_shap_values()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-set_shap_values)
- [`BaseExplainer$set_y_func()`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.html#method-set_y_func)

------------------------------------------------------------------------

### `RegressionExplainer$get_random_index()`

Picks a random row name, optionally within a range of observed or
predicted values or residuals, or with some feature values.

#### Usage

    RegressionExplainer$get_random_index(
      y_min = NULL,
      y_max = NULL,
      pred_min = NULL,
      pred_max = NULL,
      residuals_min = NULL,
      residuals_max = NULL,
      abs_residuals_min = NULL,
      abs_residuals_max = NULL,
      feature_filters = NULL,
      ...
    )

#### Arguments

- `y_min`:

  lowest observed value

- `y_max`:

  highest observed value

- `pred_min`:

  lowest predicted value

- `pred_max`:

  highest predicted value

- `residuals_min`:

  lowest residual (observed minus predicted)

- `residuals_max`:

  highest residual

- `abs_residuals_min`:

  lowest absolute residual

- `abs_residuals_max`:

  highest absolute residual

- `feature_filters`:

  named list: feature -\> `list(min=,max=)` for a range, or the values
  to keep; `NA` among them keeps the missing values

- `...`:

  not used

#### Returns

row name

#### Examples

    explainer <- build_demo_explainer(type = "regression")
    explainer$get_random_index(y_min = 50)
    explainer$get_random_index(
      abs_residuals_min = 20,
      feature_filters = list(PassengerClass = 1)
    )

------------------------------------------------------------------------

### `RegressionExplainer$get_prediction_result_df()`

Gets the predicted and the observed value of one row.

#### Usage

    RegressionExplainer$get_prediction_result_df(
      index = NULL,
      X_row = NULL,
      round = 3
    )

#### Arguments

- `index`:

  a row name

- `X_row`:

  data frame with one row of encoded features (what-if)

- `round`:

  number of decimals

#### Returns

data frame with `target`, `Predicted` and `Observed`

#### Examples

    explainer <- build_demo_explainer(type = "regression")
    explainer$get_prediction_result_df(index = explainer$get_index(idx = 3))

------------------------------------------------------------------------

### `RegressionExplainer$compute_metrics()`

Computes the performance metrics of the predictions.

#### Usage

    RegressionExplainer$compute_metrics(show_metrics = NULL)

#### Arguments

- `show_metrics`:

  the metrics to compute, in order: names such as `c("rmse","r2")`, or a
  list that may hold functions of your own and new names, such as
  `list("rmse",R2="r2",max_error=function(y,p) max(abs(y-p)))`; `NULL`
  for all

#### Details

A metric of your own in `show_metrics` is a `function(y,p)` of the
observed and the predicted values. With `cv` every metric is the mean
over the held-out rows of the folds.

#### Returns

named list: mse, rmse, mae, mape and r2, or the metrics of
`show_metrics`

#### Examples

    explainer <- build_demo_explainer(type = "regression")
    explainer$compute_metrics()
    explainer$compute_metrics(
      show_metrics = list("rmse", max_error = function(y, p) max(abs(y - p)))
    )

------------------------------------------------------------------------

### `RegressionExplainer$report_metrics()`

Reports the metrics as a table with a description of each.

#### Usage

    RegressionExplainer$report_metrics(round = 3, show_metrics = NULL)

#### Arguments

- `round`:

  number of decimals

- `show_metrics`:

  the metrics to show, see `compute_metrics()`; `NULL` for all

#### Returns

data frame with `Metric`, `Value` and `Description`

#### Examples

    explainer <- build_demo_explainer(type = "regression")
    explainer$report_metrics(round = 2)

------------------------------------------------------------------------

### `RegressionExplainer$plot_predicted_vs_actual()`

Plots the predicted against the observed values.

#### Usage

    RegressionExplainer$plot_predicted_vs_actual(log_x = FALSE, log_y = FALSE)

#### Arguments

- `log_x`:

  log scale for the observed values

- `log_y`:

  log scale for the predicted values

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "regression")
    fig <- explainer$plot_predicted_vs_actual(log_x = TRUE, log_y = TRUE)
    if (interactive()) fig

------------------------------------------------------------------------

### `RegressionExplainer$plot_residuals()`

Plots the residuals against the predicted or the observed values.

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

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "regression")
    fig <- explainer$plot_residuals(vs_actual = TRUE, residuals = "ratio")
    if (interactive()) fig

------------------------------------------------------------------------

### `RegressionExplainer$plot_y_vs_feature()`

Plots the observed, predicted or residual values against one feature.

#### Usage

    RegressionExplainer$plot_y_vs_feature(
      col,
      display = c("observed", "predicted", "difference", "ratio", "log-ratio"),
      points = TRUE,
      winsor = 0,
      topx = NULL,
      sort = c("alphabet", "freq", "shap")
    )

#### Arguments

- `col`:

  feature name

- `display`:

  "observed", "predicted", "difference", "ratio" or "log-ratio"

- `points`:

  show every point on the box plots of a categorical `col`

- `winsor`:

  percentage of the lowest and of the highest values left off the y
  axis, from 0 to 49

- `topx`:

  categorical `col`: number of levels shown; `NULL` for all

- `sort`:

  categorical `col`: order of the levels, "alphabet", "freq" or "shap"

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "regression")
    fig <- explainer$plot_y_vs_feature(
      col = "PassengerClass",
      display = "observed",
      winsor = 2
    )
    if (interactive()) fig

------------------------------------------------------------------------

### `RegressionExplainer$clone()`

The objects of this class are cloneable with this method.

#### Usage

    RegressionExplainer$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
explainer$report_metrics()
#>   Metric   Value                                                       Description
#> 1    mse 558.545                                                Mean Squared Error
#> 2   rmse  23.634                                           Root Mean Squared Error
#> 3    mae  15.289                                               Mean Absolute Error
#> 4   mape   0.747 Mean Absolute Percentage Error (rows with an observed 0 left out)
#> 5     r2   0.556            R-squared: fraction of variance explained by the model

## ------------------------------------------------
## Method `RegressionExplainer$get_random_index()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "regression")
explainer$get_random_index(y_min = 50)
#> [1] "Bishop, Mrs. Dickinson H (Helen Walton)"
explainer$get_random_index(
  abs_residuals_min = 20,
  feature_filters = list(PassengerClass = 1)
)
#> [1] "Lewy, Mr. Ervin G"

## ------------------------------------------------
## Method `RegressionExplainer$get_prediction_result_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "regression")
explainer$get_prediction_result_df(index = explainer$get_index(idx = 3))
#>   target Predicted Observed
#> 1   Fare    28.578   21.075

## ------------------------------------------------
## Method `RegressionExplainer$compute_metrics()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "regression")
explainer$compute_metrics()
#> $mse
#> [1] 558.5453
#> 
#> $rmse
#> [1] 23.63356
#> 
#> $mae
#> [1] 15.28914
#> 
#> $mape
#> [1] 0.7474851
#> 
#> $r2
#> [1] 0.5564848
#> 
explainer$compute_metrics(
  show_metrics = list("rmse", max_error = function(y, p) max(abs(y - p)))
)
#> $rmse
#> [1] 23.63356
#> 
#> $max_error
#> [1] 121.5851
#> 

## ------------------------------------------------
## Method `RegressionExplainer$report_metrics()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "regression")
explainer$report_metrics(round = 2)
#>   Metric  Value                                                       Description
#> 1    mse 558.55                                                Mean Squared Error
#> 2   rmse  23.63                                           Root Mean Squared Error
#> 3    mae  15.29                                               Mean Absolute Error
#> 4   mape   0.75 Mean Absolute Percentage Error (rows with an observed 0 left out)
#> 5     r2   0.56            R-squared: fraction of variance explained by the model

## ------------------------------------------------
## Method `RegressionExplainer$plot_predicted_vs_actual()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "regression")
fig <- explainer$plot_predicted_vs_actual(log_x = TRUE, log_y = TRUE)
if (interactive()) fig

## ------------------------------------------------
## Method `RegressionExplainer$plot_residuals()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "regression")
fig <- explainer$plot_residuals(vs_actual = TRUE, residuals = "ratio")
if (interactive()) fig

## ------------------------------------------------
## Method `RegressionExplainer$plot_y_vs_feature()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "regression")
fig <- explainer$plot_y_vs_feature(
  col = "PassengerClass",
  display = "observed",
  winsor = 2
)
if (interactive()) fig
```
