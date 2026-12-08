# ClassifierExplainer: wraps a fitted classifier for explanation and dashboards

You will not normally construct this directly - use
[`build_explainer()`](build_explainer.md). See
[BaseExplainer](BaseExplainer.md) for the methods shared with regression
explainers and for how `pos_label` works.

## Super class

[`BaseExplainer`](BaseExplainer.md) -\> `ClassifierExplainer`

## Public fields

- `labels`:

  display names of the classes

- `y_values`:

  the values in `y` that stand for each class, in the order of `labels`

## Active bindings

- `pos_label`:

  number of the class explained by default (set it with a label or
  number)

- `pos_label_str`:

  label of the class explained by default

- `pred_probas_raw`:

  matrix of predicted probabilities, one column per class

- `preds`:

  predicted probability of the class `pos_label`

## Methods

### Public methods

- [`ClassifierExplainer$new()`](#method-ClassifierExplainer-initialize)

- [`ClassifierExplainer$pred_probas()`](#method-ClassifierExplainer-pred_probas)

- [`ClassifierExplainer$y_binary()`](#method-ClassifierExplainer-y_binary)

- [`ClassifierExplainer$random_index()`](#method-ClassifierExplainer-random_index)

- [`ClassifierExplainer$prediction_result_df()`](#method-ClassifierExplainer-prediction_result_df)

- [`ClassifierExplainer$cutoff_from_percentile()`](#method-ClassifierExplainer-cutoff_from_percentile)

- [`ClassifierExplainer$percentile_from_cutoff()`](#method-ClassifierExplainer-percentile_from_cutoff)

- [`ClassifierExplainer$metrics()`](#method-ClassifierExplainer-metrics)

- [`ClassifierExplainer$metrics_descriptions()`](#method-ClassifierExplainer-metrics_descriptions)

- [`ClassifierExplainer$roc_auc_curve()`](#method-ClassifierExplainer-roc_auc_curve)

- [`ClassifierExplainer$pr_auc_curve()`](#method-ClassifierExplainer-pr_auc_curve)

- [`ClassifierExplainer$get_precision_df()`](#method-ClassifierExplainer-get_precision_df)

- [`ClassifierExplainer$get_liftcurve_df()`](#method-ClassifierExplainer-get_liftcurve_df)

- [`ClassifierExplainer$get_classification_df()`](#method-ClassifierExplainer-get_classification_df)

- [`ClassifierExplainer$confusion_matrix()`](#method-ClassifierExplainer-confusion_matrix)

- [`ClassifierExplainer$plot_roc_auc()`](#method-ClassifierExplainer-plot_roc_auc)

- [`ClassifierExplainer$plot_pr_auc()`](#method-ClassifierExplainer-plot_pr_auc)

- [`ClassifierExplainer$plot_confusion_matrix()`](#method-ClassifierExplainer-plot_confusion_matrix)

- [`ClassifierExplainer$plot_precision()`](#method-ClassifierExplainer-plot_precision)

- [`ClassifierExplainer$plot_lift_curve()`](#method-ClassifierExplainer-plot_lift_curve)

- [`ClassifierExplainer$plot_cumulative_precision()`](#method-ClassifierExplainer-plot_cumulative_precision)

- [`ClassifierExplainer$plot_classification()`](#method-ClassifierExplainer-plot_classification)

- [`ClassifierExplainer$clone()`](#method-ClassifierExplainer-clone)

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

### `ClassifierExplainer$new()`

Construct a classifier explainer. Prefer
[`build_explainer()`](build_explainer.md).

#### Usage

    ClassifierExplainer$new(
      model,
      X,
      y = NULL,
      labels = NULL,
      cats = NULL,
      X_background = NULL,
      shap = "guess",
      descriptions = NULL,
      index_name = "index",
      target = "target",
      units = "",
      na_fill = -999,
      predict_fn = NULL,
      pos_label = NULL
    )

#### Arguments

- `model, X, y, cats, X_background, shap`:

  see [BaseExplainer](BaseExplainer.md)

- `labels`:

  display names of the classes, in the order of `sort(unique(y))`

- `descriptions, index_name, target, units, na_fill, predict_fn`:

  see [BaseExplainer](BaseExplainer.md)

- `pos_label`:

  the class explained by default (label or number); defaults to the last
  class

------------------------------------------------------------------------

### `ClassifierExplainer$pred_probas()`

Predicted probability of class `pos_label` for every row.

#### Usage

    ClassifierExplainer$pred_probas(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$y_binary()`

1 where the observed class is `pos_label`, else 0.

#### Usage

    ClassifierExplainer$y_binary(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$random_index()`

A random row name, optionally among rows with some observed classes or a
range of predicted probabilities.

#### Usage

    ClassifierExplainer$random_index(
      y_values = NULL,
      pred_proba_min = NULL,
      pred_proba_max = NULL,
      pos_label = NULL,
      ...
    )

#### Arguments

- `y_values`:

  observed values to choose from (see the `y_values` field)

- `pred_proba_min, pred_proba_max`:

  range of the predicted probability of `pos_label`

- `pos_label`:

  class (label or number)

- `...`:

  ignored

------------------------------------------------------------------------

### `ClassifierExplainer$prediction_result_df()`

Predicted probability of every class for one row.

#### Usage

    ClassifierExplainer$prediction_result_df(index = NULL, X_row = NULL, round = 3)

#### Arguments

- `index`:

  a row name

- `X_row`:

  a 1-row data.frame of encoded columns (what-if)

- `round`:

  number of decimals

------------------------------------------------------------------------

### `ClassifierExplainer$cutoff_from_percentile()`

Cutoff that marks the top `percentile` share of rows as positive.

#### Usage

    ClassifierExplainer$cutoff_from_percentile(percentile, pos_label = NULL)

#### Arguments

- `percentile`:

  share of rows, 0 to 1

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$percentile_from_cutoff()`

Share of rows with a predicted probability of at least `cutoff`.

#### Usage

    ClassifierExplainer$percentile_from_cutoff(cutoff, pos_label = NULL)

#### Arguments

- `cutoff`:

  probability cutoff

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$metrics()`

Performance metrics at a probability cutoff.

#### Usage

    ClassifierExplainer$metrics(cutoff = 0.5, pos_label = NULL)

#### Arguments

- `cutoff`:

  probability cutoff for "positive"

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$metrics_descriptions()`

The metrics as a table with a description of each.

#### Usage

    ClassifierExplainer$metrics_descriptions(
      cutoff = 0.5,
      round = 3,
      pos_label = NULL
    )

#### Arguments

- `cutoff`:

  probability cutoff for "positive"

- `round`:

  number of decimals

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$roc_auc_curve()`

ROC curve: false and true positive rate at every threshold (thresholds
decreasing; the first point, threshold `Inf`, is (0, 0)).

#### Usage

    ClassifierExplainer$roc_auc_curve(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$pr_auc_curve()`

Precision-recall curve and average precision (`score`).

#### Usage

    ClassifierExplainer$pr_auc_curve(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$get_precision_df()`

Observed share of positives per bin of predicted probability.

#### Usage

    ClassifierExplainer$get_precision_df(
      bin_size = 0.1,
      quantiles = NULL,
      pos_label = NULL
    )

#### Arguments

- `bin_size`:

  width of the bins

- `quantiles`:

  number of equally filled bins instead of fixed widths

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$get_liftcurve_df()`

Rows sorted by predicted probability with cumulative counts: the data of
the lift and cumulative precision plots.

#### Usage

    ClassifierExplainer$get_liftcurve_df(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$get_classification_df()`

Counts of each observed class below and above the cutoff.

#### Usage

    ClassifierExplainer$get_classification_df(cutoff = 0.5, pos_label = NULL)

#### Arguments

- `cutoff`:

  probability cutoff

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$confusion_matrix()`

Confusion matrix: 2 x 2 of `pos_label` against the other class(es), or
(`binary = FALSE`) k x k of all classes, each row predicted as its most
probable class.

#### Usage

    ClassifierExplainer$confusion_matrix(
      cutoff = 0.5,
      pos_label = NULL,
      binary = TRUE
    )

#### Arguments

- `cutoff`:

  probability cutoff (2 x 2 only)

- `pos_label`:

  class (label or number)

- `binary`:

  2 x 2 (`TRUE`) or all classes (`FALSE`)

------------------------------------------------------------------------

### `ClassifierExplainer$plot_roc_auc()`

ROC curve with the point of the cutoff.

#### Usage

    ClassifierExplainer$plot_roc_auc(cutoff = 0.5, pos_label = NULL)

#### Arguments

- `cutoff`:

  probability cutoff

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$plot_pr_auc()`

Precision-recall curve with the point of the cutoff.

#### Usage

    ClassifierExplainer$plot_pr_auc(cutoff = 0.5, pos_label = NULL)

#### Arguments

- `cutoff`:

  probability cutoff

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$plot_confusion_matrix()`

Confusion matrix heatmap.

#### Usage

    ClassifierExplainer$plot_confusion_matrix(
      cutoff = 0.5,
      percentage = TRUE,
      pos_label = NULL,
      binary = TRUE
    )

#### Arguments

- `cutoff`:

  probability cutoff

- `percentage`:

  show percentages instead of counts

- `pos_label`:

  class (label or number)

- `binary`:

  2 x 2 (`TRUE`) or all classes (`FALSE`)

------------------------------------------------------------------------

### `ClassifierExplainer$plot_precision()`

Observed share of positives per bin of predicted probability.

#### Usage

    ClassifierExplainer$plot_precision(
      bin_size = 0.1,
      cutoff = 0.5,
      pos_label = NULL
    )

#### Arguments

- `bin_size`:

  width of the bins

- `cutoff`:

  probability cutoff

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$plot_lift_curve()`

Lift (cumulative gains) curve.

#### Usage

    ClassifierExplainer$plot_lift_curve(cutoff = 0.5, pos_label = NULL)

#### Arguments

- `cutoff`:

  probability cutoff, drawn as a vertical line

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$plot_cumulative_precision()`

Cumulative precision of the highest scored rows.

#### Usage

    ClassifierExplainer$plot_cumulative_precision(cutoff = 0.5, pos_label = NULL)

#### Arguments

- `cutoff`:

  probability cutoff, drawn as a vertical line

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$plot_classification()`

Observed classes below and above the cutoff.

#### Usage

    ClassifierExplainer$plot_classification(
      cutoff = 0.5,
      percentage = FALSE,
      pos_label = NULL
    )

#### Arguments

- `cutoff`:

  probability cutoff

- `percentage`:

  percentages within each group instead of counts

- `pos_label`:

  class (label or number)

------------------------------------------------------------------------

### `ClassifierExplainer$clone()`

The objects of this class are cloneable with this method.

#### Usage

    ClassifierExplainer$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.
