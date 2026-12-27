# Explain a classifier

Explains a fitted classifier: its predicted probabilities, its
performance and its SHAP values.

## Details

Build one with
[`build_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md)
(`type="classifier"`) or
[`build_demo_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_demo_explainer.md).
It inherits the fields and methods of
[BaseExplainer](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.md),
which also tells how `pos_label` works.

## Super class

[`BaseExplainer`](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.md)
-\> `ClassifierExplainer`

## Public fields

- `labels`:

  names of the classes

- `y_values`:

  the values of `y` that stand for each class, in the order of `labels`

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

- [`ClassifierExplainer$get_pred_probas()`](#method-ClassifierExplainer-get_pred_probas)

- [`ClassifierExplainer$get_y_binary()`](#method-ClassifierExplainer-get_y_binary)

- [`ClassifierExplainer$get_random_index()`](#method-ClassifierExplainer-get_random_index)

- [`ClassifierExplainer$get_prediction_result_df()`](#method-ClassifierExplainer-get_prediction_result_df)

- [`ClassifierExplainer$compute_cutoff_from_percentile()`](#method-ClassifierExplainer-compute_cutoff_from_percentile)

- [`ClassifierExplainer$compute_percentile_from_cutoff()`](#method-ClassifierExplainer-compute_percentile_from_cutoff)

- [`ClassifierExplainer$compute_metrics()`](#method-ClassifierExplainer-compute_metrics)

- [`ClassifierExplainer$report_metrics()`](#method-ClassifierExplainer-report_metrics)

- [`ClassifierExplainer$compute_roc_auc_curve()`](#method-ClassifierExplainer-compute_roc_auc_curve)

- [`ClassifierExplainer$compute_pr_auc_curve()`](#method-ClassifierExplainer-compute_pr_auc_curve)

- [`ClassifierExplainer$get_precision_df()`](#method-ClassifierExplainer-get_precision_df)

- [`ClassifierExplainer$get_liftcurve_df()`](#method-ClassifierExplainer-get_liftcurve_df)

- [`ClassifierExplainer$get_classification_df()`](#method-ClassifierExplainer-get_classification_df)

- [`ClassifierExplainer$compute_confusion_matrix()`](#method-ClassifierExplainer-compute_confusion_matrix)

- [`ClassifierExplainer$plot_roc_auc()`](#method-ClassifierExplainer-plot_roc_auc)

- [`ClassifierExplainer$plot_pr_auc()`](#method-ClassifierExplainer-plot_pr_auc)

- [`ClassifierExplainer$plot_confusion_matrix()`](#method-ClassifierExplainer-plot_confusion_matrix)

- [`ClassifierExplainer$plot_precision()`](#method-ClassifierExplainer-plot_precision)

- [`ClassifierExplainer$plot_lift_curve()`](#method-ClassifierExplainer-plot_lift_curve)

- [`ClassifierExplainer$plot_cumulative_precision()`](#method-ClassifierExplainer-plot_cumulative_precision)

- [`ClassifierExplainer$plot_classification()`](#method-ClassifierExplainer-plot_classification)

- [`ClassifierExplainer$clone()`](#method-ClassifierExplainer-clone)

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

### `ClassifierExplainer$new()`

Creates a classifier explainer;
[`build_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md)
is the usual way.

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
      pos_label = NULL,
      cats_notencoded = NULL,
      shap_kwargs = NULL,
      permutation_metric = NULL,
      cv = NULL,
      fit_fn = NULL
    )

#### Arguments

- `model`:

  a fitted classifier

- `X`:

  data frame of the encoded features the model takes

- `y`:

  observed classes, optional

- `labels`:

  names of the classes in the order of `sort(unique(y))`

- `cats`:

  one-hot groups, see
  [BaseExplainer](https://sedzinfo.github.io/rexplainerdashboard/reference/BaseExplainer.md)

- `X_background`:

  reference data for SHAP; `NULL` for `X`

- `shap`:

  SHAP method; "guess" picks one from the class of the model

- `descriptions`:

  named list: feature -\> description

- `index_name`:

  what one row is called, such as "Passenger"

- `target`:

  name of the outcome

- `units`:

  units of the outcome; not used by classifiers

- `na_fill`:

  value that stands for a missing value in `X`

- `predict_fn`:

  `function(model,X)` that gives the probabilities; `NULL` for
  [`predict_model()`](https://sedzinfo.github.io/rexplainerdashboard/reference/predict_model.md)

- `pos_label`:

  the class explained by default, a label or a number; `NULL` for the
  last class

- `cats_notencoded`:

  named list: one-hot group -\> the level shown for the rows that have
  none of its columns set; other groups show `NA`

- `shap_kwargs`:

  named list of extra arguments of the SHAP backend, see
  [`compute_shap()`](https://sedzinfo.github.io/rexplainerdashboard/reference/compute_shap.md)

- `permutation_metric`:

  `function(y,p)` that scores the predictions for the permutation
  importances, higher is better: `y` is 0/1 for the class and `p` its
  probability; `NULL` for the ROC AUC

- `cv`:

  number of cross-validation folds: the metrics and permutation
  importances are then averaged over models fitted again by `fit_fn`;
  pass the training data as `X` and `y`

- `fit_fn`:

  `function(X,y)` that returns the model fitted on `X` and `y`, needed
  with `cv`

#### Returns

a new classifier explainer

#### Examples

    d <- get_titanic_survival()
    cols <- c("Age", "Fare", "Sex_female")
    model <- stats::glm(
      y ~ .,
      data = cbind(d$X_train[, cols], y = d$y_train),
      family = stats::binomial()
    )
    explainer <- ClassifierExplainer$new(
      model = model, X = d$X_test[1:50, cols], y = d$y_test[1:50],
      labels = c("Not survived", "Survived"), pos_label = "Survived"
    )

------------------------------------------------------------------------

### `ClassifierExplainer$get_pred_probas()`

Gets the predicted probability of class `pos_label` for every row.

#### Usage

    ClassifierExplainer$get_pred_probas(pos_label = NULL)

#### Arguments

- `pos_label`:

  class, a label or a number

#### Returns

numeric vector of probabilities

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    head(explainer$get_pred_probas(pos_label = "Survived"))

------------------------------------------------------------------------

### `ClassifierExplainer$get_y_binary()`

Gets 1 where the observed class is `pos_label` and 0 elsewhere.

#### Usage

    ClassifierExplainer$get_y_binary(pos_label = NULL)

#### Arguments

- `pos_label`:

  class, a label or a number

#### Returns

numeric vector of 0 and 1

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    head(explainer$get_y_binary(pos_label = "Survived"))

------------------------------------------------------------------------

### `ClassifierExplainer$get_random_index()`

Picks a random row name, optionally among the rows of some observed
classes, within a range of predicted probabilities or percentiles, or
with some feature values.

#### Usage

    ClassifierExplainer$get_random_index(
      y_values = NULL,
      pred_proba_min = NULL,
      pred_proba_max = NULL,
      pred_percentile_min = NULL,
      pred_percentile_max = NULL,
      feature_filters = NULL,
      pos_label = NULL,
      ...
    )

#### Arguments

- `y_values`:

  observed values to choose from, see the field `y_values`

- `pred_proba_min`:

  lowest predicted probability of `pos_label`

- `pred_proba_max`:

  highest predicted probability of `pos_label`

- `pred_percentile_min`:

  lowest percentile of the predicted probability, from 0 to 1

- `pred_percentile_max`:

  highest percentile of the predicted probability, from 0 to 1

- `feature_filters`:

  named list: feature -\> `list(min=,max=)` for a range, or the values
  to keep; `NA` among them keeps the missing values

- `pos_label`:

  class, a label or a number

- `...`:

  not used

#### Returns

row name

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_random_index(y_values = 1, pred_proba_min = 0.5)
    explainer$get_random_index(
      pred_percentile_min = 0.9,
      feature_filters = list(Sex = "female")
    )

------------------------------------------------------------------------

### `ClassifierExplainer$get_prediction_result_df()`

Gets the predicted probability of every class for one row.

#### Usage

    ClassifierExplainer$get_prediction_result_df(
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

data frame with `Label`, `Probability` and `Observed` (a star at the
observed class)

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_prediction_result_df(index = explainer$get_index(idx = 3))

------------------------------------------------------------------------

### `ClassifierExplainer$compute_cutoff_from_percentile()`

Computes the cutoff that marks the top `percentile` share of rows as
positive.

#### Usage

    ClassifierExplainer$compute_cutoff_from_percentile(
      percentile,
      pos_label = NULL
    )

#### Arguments

- `percentile`:

  share of rows, from 0 to 1

- `pos_label`:

  class, a label or a number

#### Returns

probability cutoff

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$compute_cutoff_from_percentile(percentile = 0.25)

------------------------------------------------------------------------

### `ClassifierExplainer$compute_percentile_from_cutoff()`

Computes the share of rows with a predicted probability of at least
`cutoff`.

#### Usage

    ClassifierExplainer$compute_percentile_from_cutoff(cutoff, pos_label = NULL)

#### Arguments

- `cutoff`:

  probability cutoff

- `pos_label`:

  class, a label or a number

#### Returns

share of rows, from 0 to 1

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$compute_percentile_from_cutoff(cutoff = 0.5)

------------------------------------------------------------------------

### `ClassifierExplainer$compute_metrics()`

Computes the performance metrics at a probability cutoff.

#### Usage

    ClassifierExplainer$compute_metrics(
      cutoff = 0.5,
      pos_label = NULL,
      show_metrics = NULL
    )

#### Arguments

- `cutoff`:

  probability cutoff for a positive prediction

- `pos_label`:

  class, a label or a number

- `show_metrics`:

  the metrics to compute, in order: names such as `c("accuracy","f1")`,
  or a list that may hold functions of your own and new names, such as
  `list("f1",AUC="roc_auc",my_metric=function(y,p) mean(y==p))`; `NULL`
  for all

#### Details

A metric of your own in `show_metrics` is a `function(y,p)`: `y` is 0/1
for `pos_label` and `p` is 0/1 for "probability of at least `cutoff`".
It gets the probabilities instead when it has an argument `cutoff`,
which then gets the cutoff. When it has an argument `pos_label`, `y` is
the observed classes, `p` the matrix of the probabilities of all classes
and `pos_label` the class number. With `cv` every metric is the mean
over the held-out rows of the folds.

#### Returns

named list: accuracy, precision, recall, f1, roc_auc, pr_auc and
log_loss, or the metrics of `show_metrics`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$compute_metrics(cutoff = 0.5)
    explainer$compute_metrics(
      cutoff = 0.5,
      show_metrics = list("f1", error = function(y, p) mean(y != p))
    )

------------------------------------------------------------------------

### `ClassifierExplainer$report_metrics()`

Reports the metrics as a table with a description of each.

#### Usage

    ClassifierExplainer$report_metrics(
      cutoff = 0.5,
      round = 3,
      pos_label = NULL,
      show_metrics = NULL
    )

#### Arguments

- `cutoff`:

  probability cutoff for a positive prediction

- `round`:

  number of decimals

- `pos_label`:

  class, a label or a number

- `show_metrics`:

  the metrics to show, see `compute_metrics()`; `NULL` for all

#### Returns

data frame with `Metric`, `Value` and `Description`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$report_metrics(cutoff = 0.5)

------------------------------------------------------------------------

### `ClassifierExplainer$compute_roc_auc_curve()`

Computes the ROC curve: the false and true positive rates at every
threshold.

#### Usage

    ClassifierExplainer$compute_roc_auc_curve(pos_label = NULL)

#### Arguments

- `pos_label`:

  class, a label or a number

#### Details

The thresholds decrease; the first point, at the threshold `Inf`, is (0,
0).

#### Returns

list with `fpr`, `tpr`, `thresholds` and `score` (the area under the
curve)

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    roc <- explainer$compute_roc_auc_curve()
    roc$score

------------------------------------------------------------------------

### `ClassifierExplainer$compute_pr_auc_curve()`

Computes the precision-recall curve and the average precision.

#### Usage

    ClassifierExplainer$compute_pr_auc_curve(pos_label = NULL)

#### Arguments

- `pos_label`:

  class, a label or a number

#### Returns

list with `precision`, `recall`, `thresholds` and `score` (the average
precision)

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    pr <- explainer$compute_pr_auc_curve()
    pr$score

------------------------------------------------------------------------

### `ClassifierExplainer$get_precision_df()`

Gets the observed share of positives per bin of predicted probability.

#### Usage

    ClassifierExplainer$get_precision_df(
      bin_size = 0.1,
      quantiles = NULL,
      pos_label = NULL,
      multiclass = FALSE
    )

#### Arguments

- `bin_size`:

  width of the bins

- `quantiles`:

  number of equally filled bins instead of bins of one width; `NULL` for
  one width

- `pos_label`:

  class, a label or a number

- `multiclass`:

  add a column `precision_<k>` per class `k` (the numbers of `labels`)

#### Details

With `multiclass=TRUE` the rows are still binned by the probability of
`pos_label`, and the table gets the share of every class in each bin as
well.

#### Returns

data frame with `p_min`, `p_max`, `p_avg`, `precision` and `count` per
bin

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_precision_df(bin_size = 0.2, multiclass = TRUE)

------------------------------------------------------------------------

### `ClassifierExplainer$get_liftcurve_df()`

Gets the rows sorted by predicted probability with cumulative counts:
the data of the lift and cumulative precision plots.

#### Usage

    ClassifierExplainer$get_liftcurve_df(pos_label = NULL)

#### Arguments

- `pos_label`:

  class, a label or a number

#### Returns

data frame with `pred_proba`, `percentage`, `cumulative_percentage_pos`,
`pos_rate`, `lift` and `y`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    head(explainer$get_liftcurve_df())

------------------------------------------------------------------------

### `ClassifierExplainer$get_classification_df()`

Counts the rows of each observed class below and above the cutoff.

#### Usage

    ClassifierExplainer$get_classification_df(cutoff = 0.5, pos_label = NULL)

#### Arguments

- `cutoff`:

  probability cutoff

- `pos_label`:

  class, a label or a number

#### Returns

data frame with `group`, `label` and `count`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_classification_df(cutoff = 0.5)

------------------------------------------------------------------------

### `ClassifierExplainer$compute_confusion_matrix()`

Computes a confusion matrix: 2 x 2 of `pos_label` against the other
classes, or k x k of all classes.

#### Usage

    ClassifierExplainer$compute_confusion_matrix(
      cutoff = 0.5,
      pos_label = NULL,
      binary = TRUE
    )

#### Arguments

- `cutoff`:

  probability cutoff (2 x 2 only)

- `pos_label`:

  class, a label or a number

- `binary`:

  2 x 2 (`TRUE`) or all classes (`FALSE`)

#### Details

With `binary=FALSE` each row is predicted as its most probable class.

#### Returns

matrix of counts with the predicted classes in rows and the observed
ones in columns

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$compute_confusion_matrix(cutoff = 0.5)

------------------------------------------------------------------------

### `ClassifierExplainer$plot_roc_auc()`

Plots the ROC curve with the point of the cutoff.

#### Usage

    ClassifierExplainer$plot_roc_auc(cutoff = 0.5, pos_label = NULL)

#### Arguments

- `cutoff`:

  probability cutoff

- `pos_label`:

  class, a label or a number

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    fig <- explainer$plot_roc_auc(cutoff = 0.5)
    if (interactive()) fig

------------------------------------------------------------------------

### `ClassifierExplainer$plot_pr_auc()`

Plots the precision-recall curve with the point of the cutoff.

#### Usage

    ClassifierExplainer$plot_pr_auc(cutoff = 0.5, pos_label = NULL)

#### Arguments

- `cutoff`:

  probability cutoff

- `pos_label`:

  class, a label or a number

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    fig <- explainer$plot_pr_auc(cutoff = 0.5)
    if (interactive()) fig

------------------------------------------------------------------------

### `ClassifierExplainer$plot_confusion_matrix()`

Plots the confusion matrix as a heatmap.

#### Usage

    ClassifierExplainer$plot_confusion_matrix(
      cutoff = 0.5,
      percentage = TRUE,
      pos_label = NULL,
      binary = TRUE,
      normalize = c("all", "observed", "pred")
    )

#### Arguments

- `cutoff`:

  probability cutoff

- `percentage`:

  percentages instead of counts

- `pos_label`:

  class, a label or a number

- `binary`:

  2 x 2 (`TRUE`) or all classes (`FALSE`)

- `normalize`:

  percentages of "all" rows, of each "observed" class or of each
  "pred"(icted) class

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    fig <- explainer$plot_confusion_matrix(
      cutoff = 0.5,
      normalize = "observed"
    )
    if (interactive()) fig

------------------------------------------------------------------------

### `ClassifierExplainer$plot_precision()`

Plots the observed share of positives per bin of predicted probability.

#### Usage

    ClassifierExplainer$plot_precision(
      bin_size = 0.1,
      cutoff = 0.5,
      pos_label = NULL,
      quantiles = NULL,
      multiclass = FALSE
    )

#### Arguments

- `bin_size`:

  width of the bins

- `cutoff`:

  probability cutoff

- `pos_label`:

  class, a label or a number

- `quantiles`:

  number of equally filled bins instead of bins of one width; `NULL` for
  one width

- `multiclass`:

  a line per class: the share of each class in the bins of `pos_label`

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    fig <- explainer$plot_precision(
      cutoff = 0.5,
      quantiles = 8,
      multiclass = TRUE
    )
    if (interactive()) fig

------------------------------------------------------------------------

### `ClassifierExplainer$plot_lift_curve()`

Plots the lift curve: the share of the positives found as the highest
predictions are taken first.

#### Usage

    ClassifierExplainer$plot_lift_curve(
      cutoff = 0.5,
      pos_label = NULL,
      percentage = TRUE,
      add_wizard = TRUE
    )

#### Arguments

- `cutoff`:

  probability cutoff, drawn as a vertical line

- `pos_label`:

  class, a label or a number

- `percentage`:

  percentages of the rows and of the positives instead of counts

- `add_wizard`:

  also draw the perfect model

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    fig <- explainer$plot_lift_curve(cutoff = 0.5, percentage = FALSE)
    if (interactive()) fig

------------------------------------------------------------------------

### `ClassifierExplainer$plot_cumulative_precision()`

Plots the cumulative precision of the rows with the highest predictions.

#### Usage

    ClassifierExplainer$plot_cumulative_precision(cutoff = 0.5, pos_label = NULL)

#### Arguments

- `cutoff`:

  probability cutoff, drawn as a vertical line

- `pos_label`:

  class, a label or a number

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    fig <- explainer$plot_cumulative_precision(cutoff = 0.5)
    if (interactive()) fig

------------------------------------------------------------------------

### `ClassifierExplainer$plot_classification()`

Plots the observed classes below and above the cutoff.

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

  class, a label or a number

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    fig <- explainer$plot_classification(cutoff = 0.5, percentage = TRUE)
    if (interactive()) fig

------------------------------------------------------------------------

### `ClassifierExplainer$clone()`

The objects of this class are cloneable with this method.

#### Usage

    ClassifierExplainer$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
explainer$labels
#> [1] "Not survived" "Survived"    
explainer$report_metrics(cutoff = 0.5)
#>      Metric Value                                                Description
#> 1  accuracy 0.875                  Fraction of predictions that were correct
#> 2 precision 0.786 Of the predicted positives, the fraction actually positive
#> 3    recall 0.846  Of the actual positives, the fraction correctly predicted
#> 4        f1 0.815                      Harmonic mean of precision and recall
#> 5   roc_auc 0.925                                   Area under the ROC curve
#> 6    pr_auc 0.911                      Area under the Precision-Recall curve
#> 7  log_loss 0.352     Negative log-likelihood of the predicted probabilities

## ------------------------------------------------
## Method `ClassifierExplainer$new()`
## ------------------------------------------------

d <- get_titanic_survival()
cols <- c("Age", "Fare", "Sex_female")
model <- stats::glm(
  y ~ .,
  data = cbind(d$X_train[, cols], y = d$y_train),
  family = stats::binomial()
)
explainer <- ClassifierExplainer$new(
  model = model, X = d$X_test[1:50, cols], y = d$y_test[1:50],
  labels = c("Not survived", "Survived"), pos_label = "Survived"
)

## ------------------------------------------------
## Method `ClassifierExplainer$get_pred_probas()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
head(explainer$get_pred_probas(pos_label = "Survived"))
#> [1] 0.35563436 0.87176045 0.05024988 0.66219890 0.75183303 0.12801090

## ------------------------------------------------
## Method `ClassifierExplainer$get_y_binary()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
head(explainer$get_y_binary(pos_label = "Survived"))
#> [1] 1 1 0 1 1 0

## ------------------------------------------------
## Method `ClassifierExplainer$get_random_index()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_random_index(y_values = 1, pred_proba_min = 0.5)
#> [1] "Healy, Miss. Hanora \"Nora\""
explainer$get_random_index(
  pred_percentile_min = 0.9,
  feature_filters = list(Sex = "female")
)
#> [1] "Chibnall, Mrs. (Edith Martha Bowerman)"

## ------------------------------------------------
## Method `ClassifierExplainer$get_prediction_result_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_prediction_result_df(index = explainer$get_index(idx = 3))
#>          Label Probability Observed
#> 1 Not survived        0.95        *
#> 2     Survived        0.05         

## ------------------------------------------------
## Method `ClassifierExplainer$compute_cutoff_from_percentile()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$compute_cutoff_from_percentile(percentile = 0.25)
#> [1] 0.6525737

## ------------------------------------------------
## Method `ClassifierExplainer$compute_percentile_from_cutoff()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$compute_percentile_from_cutoff(cutoff = 0.5)
#> [1] 0.35

## ------------------------------------------------
## Method `ClassifierExplainer$compute_metrics()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$compute_metrics(cutoff = 0.5)
#> $accuracy
#> [1] 0.875
#> 
#> $precision
#> [1] 0.7857143
#> 
#> $recall
#> [1] 0.8461538
#> 
#> $f1
#> [1] 0.8148148
#> 
#> $roc_auc
#> [1] 0.9252137
#> 
#> $pr_auc
#> [1] 0.9105909
#> 
#> $log_loss
#> [1] 0.351583
#> 
explainer$compute_metrics(
  cutoff = 0.5,
  show_metrics = list("f1", error = function(y, p) mean(y != p))
)
#> $f1
#> [1] 0.8148148
#> 
#> $error
#> [1] 0.125
#> 

## ------------------------------------------------
## Method `ClassifierExplainer$report_metrics()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$report_metrics(cutoff = 0.5)
#>      Metric Value                                                Description
#> 1  accuracy 0.875                  Fraction of predictions that were correct
#> 2 precision 0.786 Of the predicted positives, the fraction actually positive
#> 3    recall 0.846  Of the actual positives, the fraction correctly predicted
#> 4        f1 0.815                      Harmonic mean of precision and recall
#> 5   roc_auc 0.925                                   Area under the ROC curve
#> 6    pr_auc 0.911                      Area under the Precision-Recall curve
#> 7  log_loss 0.352     Negative log-likelihood of the predicted probabilities

## ------------------------------------------------
## Method `ClassifierExplainer$compute_roc_auc_curve()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
roc <- explainer$compute_roc_auc_curve()
roc$score
#> [1] 0.9252137

## ------------------------------------------------
## Method `ClassifierExplainer$compute_pr_auc_curve()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
pr <- explainer$compute_pr_auc_curve()
pr$score
#> [1] 0.9105909

## ------------------------------------------------
## Method `ClassifierExplainer$get_precision_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_precision_df(bin_size = 0.2, multiclass = TRUE)
#>   p_min p_max p_avg  precision count precision_1 precision_2
#> 1   0.0   0.2   0.1 0.02857143    35   0.9714286  0.02857143
#> 2   0.2   0.4   0.3 0.15384615    13   0.8461538  0.15384615
#> 3   0.4   0.6   0.5 0.41666667    12   0.5833333  0.41666667
#> 4   0.6   0.8   0.7 0.75000000     8   0.2500000  0.75000000
#> 5   0.8   1.0   0.9 1.00000000    12   0.0000000  1.00000000

## ------------------------------------------------
## Method `ClassifierExplainer$get_liftcurve_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
head(explainer$get_liftcurve_df())
#>   pred_proba percentage cumulative_percentage_pos pos_rate     lift y
#> 1  0.9296535     0.0125                0.03846154        1 3.076923 1
#> 2  0.9123333     0.0250                0.07692308        1 3.076923 1
#> 3  0.9047238     0.0375                0.11538462        1 3.076923 1
#> 4  0.8995423     0.0500                0.15384615        1 3.076923 1
#> 5  0.8981865     0.0625                0.19230769        1 3.076923 1
#> 6  0.8869477     0.0750                0.23076923        1 3.076923 1

## ------------------------------------------------
## Method `ClassifierExplainer$get_classification_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_classification_df(cutoff = 0.5)
#>          group        label count
#> 1 below cutoff Not survived    48
#> 2 below cutoff     Survived     4
#> 3 above cutoff Not survived     6
#> 4 above cutoff     Survived    22

## ------------------------------------------------
## Method `ClassifierExplainer$compute_confusion_matrix()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$compute_confusion_matrix(cutoff = 0.5)
#>               Actual
#> Predicted      Not survived Survived
#>   Not survived           48        4
#>   Survived                6       22

## ------------------------------------------------
## Method `ClassifierExplainer$plot_roc_auc()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
fig <- explainer$plot_roc_auc(cutoff = 0.5)
if (interactive()) fig

## ------------------------------------------------
## Method `ClassifierExplainer$plot_pr_auc()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
fig <- explainer$plot_pr_auc(cutoff = 0.5)
if (interactive()) fig

## ------------------------------------------------
## Method `ClassifierExplainer$plot_confusion_matrix()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
fig <- explainer$plot_confusion_matrix(
  cutoff = 0.5,
  normalize = "observed"
)
if (interactive()) fig

## ------------------------------------------------
## Method `ClassifierExplainer$plot_precision()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
fig <- explainer$plot_precision(
  cutoff = 0.5,
  quantiles = 8,
  multiclass = TRUE
)
if (interactive()) fig

## ------------------------------------------------
## Method `ClassifierExplainer$plot_lift_curve()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
fig <- explainer$plot_lift_curve(cutoff = 0.5, percentage = FALSE)
if (interactive()) fig

## ------------------------------------------------
## Method `ClassifierExplainer$plot_cumulative_precision()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
fig <- explainer$plot_cumulative_precision(cutoff = 0.5)
if (interactive()) fig

## ------------------------------------------------
## Method `ClassifierExplainer$plot_classification()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
fig <- explainer$plot_classification(cutoff = 0.5, percentage = TRUE)
if (interactive()) fig
```
