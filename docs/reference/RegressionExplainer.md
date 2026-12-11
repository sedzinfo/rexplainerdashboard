# Explain a regression model

Explains a fitted regression model: its predictions, its performance and
its SHAP values.

## Details

Build one with [`build_explainer()`](build_explainer.md)
(`type="regression"`) or
[`build_demo_explainer()`](build_demo_explainer.md). It inherits the
fields and methods of [BaseExplainer](BaseExplainer.md).

## Super class

[`BaseExplainer`](BaseExplainer.md) -\> `RegressionExplainer`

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

- [`BaseExplainer$calculate_properties()`](BaseExplainer.html#method-calculate_properties)
- [`BaseExplainer$check_index()`](BaseExplainer.html#method-check_index)
- [`BaseExplainer$check_interactions_available()`](BaseExplainer.html#method-check_interactions_available)
- [`BaseExplainer$compute_mean_abs_shap_df()`](BaseExplainer.html#method-compute_mean_abs_shap_df)
- [`BaseExplainer$compute_pdp_df()`](BaseExplainer.html#method-compute_pdp_df)
- [`BaseExplainer$compute_permutation_importances()`](BaseExplainer.html#method-compute_permutation_importances)
- [`BaseExplainer$compute_shap_interactions_cats()`](BaseExplainer.html#method-compute_shap_interactions_cats)
- [`BaseExplainer$dump()`](BaseExplainer.html#method-dump)
- [`BaseExplainer$get_X_cats_row()`](BaseExplainer.html#method-get_X_cats_row)
- [`BaseExplainer$get_X_row()`](BaseExplainer.html#method-get_X_row)
- [`BaseExplainer$get_col()`](BaseExplainer.html#method-get_col)
- [`BaseExplainer$get_columns_ranked_by_shap()`](BaseExplainer.html#method-get_columns_ranked_by_shap)
- [`BaseExplainer$get_contrib_df()`](BaseExplainer.html#method-get_contrib_df)
- [`BaseExplainer$get_contrib_summary_df()`](BaseExplainer.html#method-get_contrib_summary_df)
- [`BaseExplainer$get_description()`](BaseExplainer.html#method-get_description)
- [`BaseExplainer$get_description_list()`](BaseExplainer.html#method-get_description_list)
- [`BaseExplainer$get_descriptions_df()`](BaseExplainer.html#method-get_descriptions_df)
- [`BaseExplainer$get_idx()`](BaseExplainer.html#method-get_idx)
- [`BaseExplainer$get_idx_sample()`](BaseExplainer.html#method-get_idx_sample)
- [`BaseExplainer$get_importances_df()`](BaseExplainer.html#method-get_importances_df)
- [`BaseExplainer$get_index()`](BaseExplainer.html#method-get_index)
- [`BaseExplainer$get_index_list()`](BaseExplainer.html#method-get_index_list)
- [`BaseExplainer$get_interactions_df()`](BaseExplainer.html#method-get_interactions_df)
- [`BaseExplainer$get_mean_abs_shap_df()`](BaseExplainer.html#method-get_mean_abs_shap_df)
- [`BaseExplainer$get_ordered_cats()`](BaseExplainer.html#method-get_ordered_cats)
- [`BaseExplainer$get_permutation_importances_df()`](BaseExplainer.html#method-get_permutation_importances_df)
- [`BaseExplainer$get_shap_base_value()`](BaseExplainer.html#method-get_shap_base_value)
- [`BaseExplainer$get_shap_row()`](BaseExplainer.html#method-get_shap_row)
- [`BaseExplainer$get_shap_values_df()`](BaseExplainer.html#method-get_shap_values_df)
- [`BaseExplainer$get_shap_values_df_cats()`](BaseExplainer.html#method-get_shap_values_df_cats)
- [`BaseExplainer$get_top_shap_interactions()`](BaseExplainer.html#method-get_top_shap_interactions)
- [`BaseExplainer$get_y()`](BaseExplainer.html#method-get_y)
- [`BaseExplainer$initialize()`](BaseExplainer.html#method-initialize)
- [`BaseExplainer$plot_contributions()`](BaseExplainer.html#method-plot_contributions)
- [`BaseExplainer$plot_dependence()`](BaseExplainer.html#method-plot_dependence)
- [`BaseExplainer$plot_importances()`](BaseExplainer.html#method-plot_importances)
- [`BaseExplainer$plot_interaction_dependence()`](BaseExplainer.html#method-plot_interaction_dependence)
- [`BaseExplainer$plot_interactions()`](BaseExplainer.html#method-plot_interactions)
- [`BaseExplainer$plot_pdp()`](BaseExplainer.html#method-plot_pdp)
- [`BaseExplainer$plot_shap_summary()`](BaseExplainer.html#method-plot_shap_summary)
- [`BaseExplainer$print()`](BaseExplainer.html#method-print)

------------------------------------------------------------------------

### `RegressionExplainer$get_random_index()`

Picks a random row name, optionally within a range of observed or
predicted values.

#### Usage

    RegressionExplainer$get_random_index(
      y_min = NULL,
      y_max = NULL,
      pred_min = NULL,
      pred_max = NULL,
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

- `...`:

  not used

#### Returns

row name

#### Examples

    explainer<-build_demo_explainer(type="regression")
    explainer$get_random_index(y_min=50)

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

    explainer<-build_demo_explainer(type="regression")
    explainer$get_prediction_result_df(index=explainer$get_index(idx=3))

------------------------------------------------------------------------

### `RegressionExplainer$compute_metrics()`

Computes the performance metrics of the predictions.

#### Usage

    RegressionExplainer$compute_metrics()

#### Returns

named list: mse, rmse, mae, mape and r2

#### Examples

    explainer<-build_demo_explainer(type="regression")
    explainer$compute_metrics()

------------------------------------------------------------------------

### `RegressionExplainer$report_metrics()`

Reports the metrics as a table with a description of each.

#### Usage

    RegressionExplainer$report_metrics(round = 3)

#### Arguments

- `round`:

  number of decimals

#### Returns

data frame with `Metric`, `Value` and `Description`

#### Examples

    explainer<-build_demo_explainer(type="regression")
    explainer$report_metrics(round=2)

------------------------------------------------------------------------

### `RegressionExplainer$plot_predicted_vs_actual()`

Plots the predicted against the observed values.

#### Usage

    RegressionExplainer$plot_predicted_vs_actual()

#### Returns

plotly figure

#### Examples

    explainer<-build_demo_explainer(type="regression")
    fig<-explainer$plot_predicted_vs_actual()
    if(interactive()) fig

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

    explainer<-build_demo_explainer(type="regression")
    fig<-explainer$plot_residuals(vs_actual=TRUE,residuals="ratio")
    if(interactive()) fig

------------------------------------------------------------------------

### `RegressionExplainer$plot_y_vs_feature()`

Plots the observed, predicted or residual values against one feature.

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

#### Returns

plotly figure

#### Examples

    explainer<-build_demo_explainer(type="regression")
    fig<-explainer$plot_y_vs_feature(col="PassengerClass",display="observed")
    if(interactive()) fig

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
explainer<-build_demo_explainer(type="regression")
explainer$report_metrics()
#>   Metric   Value
#> 1    mse 558.545
#> 2   rmse  23.634
#> 3    mae  15.289
#> 4   mape   0.747
#> 5     r2   0.556
#>                                                         Description
#> 1                                                Mean Squared Error
#> 2                                           Root Mean Squared Error
#> 3                                               Mean Absolute Error
#> 4 Mean Absolute Percentage Error (rows with an observed 0 left out)
#> 5            R-squared: fraction of variance explained by the model

## ------------------------------------------------
## Method `RegressionExplainer$get_random_index()`
## ------------------------------------------------

explainer<-build_demo_explainer(type="regression")
explainer$get_random_index(y_min=50)
#> [1] "Cumings, Mrs. John Bradley (Florence Briggs Thayer)"

## ------------------------------------------------
## Method `RegressionExplainer$get_prediction_result_df()`
## ------------------------------------------------

explainer<-build_demo_explainer(type="regression")
explainer$get_prediction_result_df(index=explainer$get_index(idx=3))
#>   target Predicted Observed
#> 1   Fare    28.578   21.075

## ------------------------------------------------
## Method `RegressionExplainer$compute_metrics()`
## ------------------------------------------------

explainer<-build_demo_explainer(type="regression")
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

## ------------------------------------------------
## Method `RegressionExplainer$report_metrics()`
## ------------------------------------------------

explainer<-build_demo_explainer(type="regression")
explainer$report_metrics(round=2)
#>   Metric  Value
#> 1    mse 558.55
#> 2   rmse  23.63
#> 3    mae  15.29
#> 4   mape   0.75
#> 5     r2   0.56
#>                                                         Description
#> 1                                                Mean Squared Error
#> 2                                           Root Mean Squared Error
#> 3                                               Mean Absolute Error
#> 4 Mean Absolute Percentage Error (rows with an observed 0 left out)
#> 5            R-squared: fraction of variance explained by the model

## ------------------------------------------------
## Method `RegressionExplainer$plot_predicted_vs_actual()`
## ------------------------------------------------

explainer<-build_demo_explainer(type="regression")
fig<-explainer$plot_predicted_vs_actual()
if(interactive()) fig

## ------------------------------------------------
## Method `RegressionExplainer$plot_residuals()`
## ------------------------------------------------

explainer<-build_demo_explainer(type="regression")
fig<-explainer$plot_residuals(vs_actual=TRUE,residuals="ratio")
if(interactive()) fig

## ------------------------------------------------
## Method `RegressionExplainer$plot_y_vs_feature()`
## ------------------------------------------------

explainer<-build_demo_explainer(type="regression")
fig<-explainer$plot_y_vs_feature(col="PassengerClass",display="observed")
if(interactive()) fig
```
