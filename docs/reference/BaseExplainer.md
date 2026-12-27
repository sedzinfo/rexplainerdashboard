# Explain a fitted model

Holds a fitted model, its data and its SHAP values, and the methods that
explain them.

## Details

Build one with
[`build_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md)
or
[`build_demo_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_demo_explainer.md):
they give a `ClassifierExplainer` or a `RegressionExplainer`, which both
inherit these fields and methods.

Every method that depends on the class takes a `pos_label` argument: a
label such as "Survived", a class number, or `NULL` for the explainer's
own `pos_label`. Regression explainers ignore it. The class is passed as
an argument, not set in `explainer$pos_label`, so that one explainer can
serve several dashboard sessions at once.

The categorical features are the one-hot groups of `cats` and the
factor, character and logical columns of `X` (`cat_cols`): they get box
plots, bars of partial dependence and dropdowns in the what-if tab.

## Public fields

- `model`:

  the fitted model

- `X`:

  data frame of the encoded features the model takes

- `y`:

  observed outcome, or `NULL`

- `cats`:

  named list: categorical feature -\> its one-hot columns of `X`

- `X_background`:

  reference data for SHAP; `NULL` for `X` (see
  [`compute_shap()`](https://sedzinfo.github.io/rexplainerdashboard/reference/compute_shap.md))

- `shap_method`:

  SHAP method, see
  [`compute_shap()`](https://sedzinfo.github.io/rexplainerdashboard/reference/compute_shap.md)

- `model_output`:

  scale of the SHAP values: "raw", "logodds" or "probability"

- `descriptions`:

  named list: feature -\> description

- `index_name`:

  what one row is called, such as "Passenger"

- `target`:

  name of the outcome

- `units`:

  units of the outcome (regression)

- `na_fill`:

  value that stands for a missing value in `X`

- `predict_fn`:

  `function(model,X)` that gives the predictions, see
  [`predict_model()`](https://sedzinfo.github.io/rexplainerdashboard/reference/predict_model.md)

- `is_tree_explainer`:

  `TRUE` for xgboost, lightgbm, ranger and randomForest models

- `tree_backend`:

  "xgboost", "lightgbm", "ranger", "randomForest" or `NA`

- `cache`:

  environment of the results computed once (merged SHAP values, tree
  tables)

- `interaction_rows`:

  SHAP interaction values are computed for at most this many evenly
  spaced rows

- `cats_notencoded`:

  named list: one-hot group -\> the level of the rows that have none of
  its columns set; a group that is not in it gives such rows `NA`

- `shap_kwargs`:

  named list of extra arguments of the SHAP backend, see
  [`compute_shap()`](https://sedzinfo.github.io/rexplainerdashboard/reference/compute_shap.md)

- `permutation_metric`:

  `function(y,p)` that scores the predictions for the permutation
  importances, higher is better; `NULL` for the ROC AUC (classifiers) or
  R-squared (regression)

- `cv`:

  number of cross-validation folds of the metrics and permutation
  importances; `NULL` for none

- `fit_fn`:

  `function(X,y)` that fits the model again on the rows of one fold
  (with `cv`)

## Active bindings

- `X_cats`:

  `X` with the one-hot groups merged into factor columns

- `cat_cols`:

  names of the categorical features: the one-hot groups, and the factor,
  character and logical columns of `X`

- `n_features`:

  number of (merged) features

- `preds`:

  predictions for `X` (classifiers: probability of `pos_label`)

- `shap`:

  the SHAP values of `X` as a shapviz (or mshapviz) object

- `background`:

  reference data for SHAP: `X_background`, else `X` (kernel SHAP: 50
  evenly spaced rows of `X`)

## Methods

### Public methods

- [`BaseExplainer$new()`](#method-BaseExplainer-initialize)

- [`BaseExplainer$calculate_properties()`](#method-BaseExplainer-calculate_properties)

- [`BaseExplainer$get_idx()`](#method-BaseExplainer-get_idx)

- [`BaseExplainer$get_index()`](#method-BaseExplainer-get_index)

- [`BaseExplainer$check_index()`](#method-BaseExplainer-check_index)

- [`BaseExplainer$get_index_list()`](#method-BaseExplainer-get_index_list)

- [`BaseExplainer$reset_index_list()`](#method-BaseExplainer-reset_index_list)

- [`BaseExplainer$set_index_list_func()`](#method-BaseExplainer-set_index_list_func)

- [`BaseExplainer$set_index_exists_func()`](#method-BaseExplainer-set_index_exists_func)

- [`BaseExplainer$set_X_row_func()`](#method-BaseExplainer-set_X_row_func)

- [`BaseExplainer$set_y_func()`](#method-BaseExplainer-set_y_func)

- [`BaseExplainer$get_X_row()`](#method-BaseExplainer-get_X_row)

- [`BaseExplainer$get_X_cats_row()`](#method-BaseExplainer-get_X_cats_row)

- [`BaseExplainer$get_y()`](#method-BaseExplainer-get_y)

- [`BaseExplainer$get_prediction()`](#method-BaseExplainer-get_prediction)

- [`BaseExplainer$get_pred_percentiles()`](#method-BaseExplainer-get_pred_percentiles)

- [`BaseExplainer$get_prediction_percentile()`](#method-BaseExplainer-get_prediction_percentile)

- [`BaseExplainer$get_col()`](#method-BaseExplainer-get_col)

- [`BaseExplainer$get_description()`](#method-BaseExplainer-get_description)

- [`BaseExplainer$get_description_list()`](#method-BaseExplainer-get_description_list)

- [`BaseExplainer$get_descriptions_df()`](#method-BaseExplainer-get_descriptions_df)

- [`BaseExplainer$get_ordered_cats()`](#method-BaseExplainer-get_ordered_cats)

- [`BaseExplainer$get_random_index()`](#method-BaseExplainer-get_random_index)

- [`BaseExplainer$get_idx_sample()`](#method-BaseExplainer-get_idx_sample)

- [`BaseExplainer$compute_permutation_importances()`](#method-BaseExplainer-compute_permutation_importances)

- [`BaseExplainer$get_permutation_importances_df()`](#method-BaseExplainer-get_permutation_importances_df)

- [`BaseExplainer$get_importances_df()`](#method-BaseExplainer-get_importances_df)

- [`BaseExplainer$get_shap_values_df()`](#method-BaseExplainer-get_shap_values_df)

- [`BaseExplainer$get_shap_base_value()`](#method-BaseExplainer-get_shap_base_value)

- [`BaseExplainer$get_shap_values_df_cats()`](#method-BaseExplainer-get_shap_values_df_cats)

- [`BaseExplainer$compute_mean_abs_shap_df()`](#method-BaseExplainer-compute_mean_abs_shap_df)

- [`BaseExplainer$get_mean_abs_shap_df()`](#method-BaseExplainer-get_mean_abs_shap_df)

- [`BaseExplainer$get_columns_ranked_by_shap()`](#method-BaseExplainer-get_columns_ranked_by_shap)

- [`BaseExplainer$get_shap_row()`](#method-BaseExplainer-get_shap_row)

- [`BaseExplainer$get_top_shap_interactions()`](#method-BaseExplainer-get_top_shap_interactions)

- [`BaseExplainer$get_contrib_df()`](#method-BaseExplainer-get_contrib_df)

- [`BaseExplainer$get_contrib_summary_df()`](#method-BaseExplainer-get_contrib_summary_df)

- [`BaseExplainer$compute_pdp_df()`](#method-BaseExplainer-compute_pdp_df)

- [`BaseExplainer$check_interactions_available()`](#method-BaseExplainer-check_interactions_available)

- [`BaseExplainer$compute_shap_interactions_cats()`](#method-BaseExplainer-compute_shap_interactions_cats)

- [`BaseExplainer$get_interactions_df()`](#method-BaseExplainer-get_interactions_df)

- [`BaseExplainer$plot_importances()`](#method-BaseExplainer-plot_importances)

- [`BaseExplainer$plot_shap_summary()`](#method-BaseExplainer-plot_shap_summary)

- [`BaseExplainer$plot_dependence()`](#method-BaseExplainer-plot_dependence)

- [`BaseExplainer$plot_contributions()`](#method-BaseExplainer-plot_contributions)

- [`BaseExplainer$plot_pdp()`](#method-BaseExplainer-plot_pdp)

- [`BaseExplainer$plot_interactions()`](#method-BaseExplainer-plot_interactions)

- [`BaseExplainer$plot_interaction_dependence()`](#method-BaseExplainer-plot_interaction_dependence)

- [`BaseExplainer$set_shap_values()`](#method-BaseExplainer-set_shap_values)

- [`BaseExplainer$set_shap_interaction_values()`](#method-BaseExplainer-set_shap_interaction_values)

- [`BaseExplainer$compute_memory_usage()`](#method-BaseExplainer-compute_memory_usage)

- [`BaseExplainer$dump()`](#method-BaseExplainer-dump)

- [`BaseExplainer$print()`](#method-BaseExplainer-print)

- [`BaseExplainer$clone()`](#method-BaseExplainer-clone)

------------------------------------------------------------------------

### `BaseExplainer$new()`

Creates an explainer;
[`build_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md)
is the usual way.

#### Usage

    BaseExplainer$new(
      model,
      X,
      y = NULL,
      cats = NULL,
      X_background = NULL,
      shap = "guess",
      descriptions = NULL,
      index_name = "index",
      target = "target",
      units = "",
      na_fill = -999,
      predict_fn = NULL,
      cats_notencoded = NULL,
      shap_kwargs = NULL,
      permutation_metric = NULL,
      cv = NULL,
      fit_fn = NULL
    )

#### Arguments

- `model`:

  a fitted model

- `X`:

  data frame of the encoded features the model takes

- `y`:

  observed outcome, optional

- `cats`:

  one-hot groups: a named list such as
  `list(Sex=c("Sex_female","Sex_male"))`, or prefixes such as
  `c("Sex","Deck")` (every column that starts with `Sex_` joins `Sex`)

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

  units of the outcome (regression)

- `na_fill`:

  value that stands for a missing value in `X`

- `predict_fn`:

  `function(model,X)` that gives the predictions; `NULL` for
  [`predict_model()`](https://sedzinfo.github.io/rexplainerdashboard/reference/predict_model.md)

- `cats_notencoded`:

  named list: one-hot group -\> the level shown for the rows that have
  none of its columns set, such as `list(Deck="Unknown")`; other groups
  show `NA`

- `shap_kwargs`:

  named list of extra arguments of the SHAP backend, see
  [`compute_shap()`](https://sedzinfo.github.io/rexplainerdashboard/reference/compute_shap.md)

- `permutation_metric`:

  `function(y,p)` that scores the predictions for the permutation
  importances, higher is better: `y` is 0/1 for the class (classifiers)
  or the observed values, `p` the probabilities or predictions; `NULL`
  for the ROC AUC or R-squared

- `cv`:

  number of cross-validation folds: the metrics and permutation
  importances are then averaged over models fitted again by `fit_fn`;
  pass the training data as `X` and `y`

- `fit_fn`:

  `function(X,y)` that returns the model fitted on `X` and `y`, needed
  with `cv`

#### Returns

a new explainer

#### Examples

    d <- get_titanic_fare()
    cols <- c("Age", "PassengerClass")
    model <- stats::lm(y ~ ., data = cbind(d$X_train[, cols], y = d$y_train))
    explainer <- RegressionExplainer$new(
      model = model, X = d$X_test[1:50, cols], y = d$y_test[1:50],
      target = "Fare", units = "$"
    )

------------------------------------------------------------------------

### `BaseExplainer$calculate_properties()`

Runs the slow computations now: predictions, SHAP values and permutation
importances.

#### Usage

    BaseExplainer$calculate_properties()

#### Details

Run it before a dashboard starts, so that the first views are quick.

#### Returns

the explainer, invisibly

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$calculate_properties()

------------------------------------------------------------------------

### `BaseExplainer$get_idx()`

Gets the row number of a row name.

#### Usage

    BaseExplainer$get_idx(index)

#### Arguments

- `index`:

  a row name of `X`

#### Returns

row number

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_idx(index = "Palsson, Master. Gosta Leonard")

------------------------------------------------------------------------

### `BaseExplainer$get_index()`

Gets the row name of a row number.

#### Usage

    BaseExplainer$get_index(idx)

#### Arguments

- `idx`:

  row number

#### Returns

row name

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_index(idx = 3)

------------------------------------------------------------------------

### `BaseExplainer$check_index()`

Checks whether `index` names a row: a row of `X`, a row of the list of
`set_index_list_func()`, or a row that the function of
`set_index_exists_func()` accepts.

#### Usage

    BaseExplainer$check_index(index)

#### Arguments

- `index`:

  row names

#### Returns

`TRUE` or `FALSE` for each row name

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$check_index(index = "Palsson, Master. Gosta Leonard")

------------------------------------------------------------------------

### `BaseExplainer$get_index_list()`

Gets the row names that the dashboard offers: the row names of `X`, or
the list of the function set by `set_index_list_func()`.

#### Usage

    BaseExplainer$get_index_list()

#### Details

The list of the function is read once and kept; `reset_index_list()`
reads it again.

#### Returns

character vector of row names

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    head(explainer$get_index_list())

------------------------------------------------------------------------

### `BaseExplainer$reset_index_list()`

Reads the list of row names of `set_index_list_func()` again.

#### Usage

    BaseExplainer$reset_index_list()

#### Returns

the explainer, invisibly

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$set_index_list_func(
      func = function() c(rownames(explainer$X), "new passenger")
    )
    explainer$reset_index_list()

------------------------------------------------------------------------

### `BaseExplainer$set_index_list_func()`

Sets a function that lists the row names the dashboard offers, such as
the keys of a database table.

#### Usage

    BaseExplainer$set_index_list_func(func)

#### Arguments

- `func`:

  `function()` that returns the row names

#### Details

Rows that are not in `X` need `set_X_row_func()` too. The list is read
once, on first use; `reset_index_list()` reads it again.

#### Returns

the explainer, invisibly

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$set_index_list_func(
      func = function() c(rownames(explainer$X), "new passenger")
    )
    tail(explainer$get_index_list(), 2)

------------------------------------------------------------------------

### `BaseExplainer$set_index_exists_func()`

Sets a function that checks whether a row name that `X` does not have
exists in another source.

#### Usage

    BaseExplainer$set_index_exists_func(func)

#### Arguments

- `func`:

  `function(index)` that returns `TRUE` or `FALSE`

#### Details

The dashboard then lets you type any row name in its row selectors, and
`check_index()` asks this function about the names it does not know.

#### Returns

the explainer, invisibly

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$set_index_exists_func(
      func = function(index) startsWith(index, "new")
    )
    explainer$check_index(index = "new passenger")

------------------------------------------------------------------------

### `BaseExplainer$set_X_row_func()`

Sets a function that gets a row of encoded features that `X` does not
have, for instance from a database.

#### Usage

    BaseExplainer$set_X_row_func(func)

#### Arguments

- `func`:

  `function(index)` that returns a data frame with one row and the
  columns of `X`

#### Details

The row must be known to `check_index()`: set `set_index_list_func()` or
`set_index_exists_func()` too. Its SHAP values are computed when they
are asked for, as for a what-if row.

#### Returns

the explainer, invisibly

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$set_index_exists_func(
      func = function(index) identical(index, "new passenger")
    )
    explainer$set_X_row_func(
      func = function(index) explainer$X[1, , drop = FALSE]
    )
    explainer$get_X_row(index = "new passenger")

------------------------------------------------------------------------

### `BaseExplainer$set_y_func()`

Sets a function that gets the observed outcome of a row that `X` does
not have.

#### Usage

    BaseExplainer$set_y_func(func)

#### Arguments

- `func`:

  `function(index)` that returns one observed value

#### Returns

the explainer, invisibly

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$set_index_exists_func(
      func = function(index) identical(index, "new passenger")
    )
    explainer$set_y_func(func = function(index) 1)
    explainer$get_y(index = "new passenger")

------------------------------------------------------------------------

### `BaseExplainer$get_X_row()`

Gets one row of `X`, the encoded features.

#### Usage

    BaseExplainer$get_X_row(index = NULL, X_row = NULL)

#### Arguments

- `index`:

  a row name; not used when `X_row` is given

- `X_row`:

  data frame with one row, returned as it is

#### Details

A row name that `X` does not have comes from the function of
`set_X_row_func()`.

#### Returns

data frame with one row

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_X_row(index = explainer$get_index(idx = 3))

------------------------------------------------------------------------

### `BaseExplainer$get_X_cats_row()`

Gets one row of `X_cats`, with the one-hot groups merged.

#### Usage

    BaseExplainer$get_X_cats_row(index = NULL, X_row = NULL)

#### Arguments

- `index`:

  a row name; not used when `X_row` is given

- `X_row`:

  data frame with one row of encoded features

#### Returns

data frame with one row

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_X_cats_row(index = explainer$get_index(idx = 3))

------------------------------------------------------------------------

### `BaseExplainer$get_y()`

Gets the observed outcome of one row.

#### Usage

    BaseExplainer$get_y(index)

#### Arguments

- `index`:

  a row name

#### Details

A row name that `X` does not have gets its value from the function of
`set_y_func()`, or `NA` without one.

#### Returns

the observed value, or `NA` without `y`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_y(index = explainer$get_index(idx = 3))

------------------------------------------------------------------------

### `BaseExplainer$get_prediction()`

Gets the prediction of one row: the probability of `pos_label` for a
classifier, the predicted value for regression.

#### Usage

    BaseExplainer$get_prediction(index = NULL, X_row = NULL, pos_label = NULL)

#### Arguments

- `index`:

  a row name

- `X_row`:

  data frame with one row of encoded features (what-if)

- `pos_label`:

  class (classifiers)

#### Returns

number

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_prediction(
      index = explainer$get_index(idx = 3),
      pos_label = "Survived"
    )

------------------------------------------------------------------------

### `BaseExplainer$get_pred_percentiles()`

Gets the percentile rank of every prediction: its rank among all
predictions, the lowest first, divided by the number of rows.

#### Usage

    BaseExplainer$get_pred_percentiles(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

#### Details

Tied predictions share the lowest of their ranks, as in the Python
library.

#### Returns

numeric vector from 0 to 1, one value per row

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    head(explainer$get_pred_percentiles())

------------------------------------------------------------------------

### `BaseExplainer$get_prediction_percentile()`

Gets the percentile rank of the prediction of one row among the
predictions of all rows of `X`.

#### Usage

    BaseExplainer$get_prediction_percentile(
      index = NULL,
      X_row = NULL,
      pos_label = NULL
    )

#### Arguments

- `index`:

  a row name

- `X_row`:

  data frame with one row of encoded features (what-if)

- `pos_label`:

  class (classifiers)

#### Details

For a row of `X` it is the value of `get_pred_percentiles()`. A row that
is not in `X` (what-if, or loaded by `set_X_row_func()`) is ranked the
same way among the rows of `X`, at most 1.

#### Returns

number from 0 to 1

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_prediction_percentile(index = explainer$get_index(idx = 3))

------------------------------------------------------------------------

### `BaseExplainer$get_col()`

Gets one column of `X_cats`.

#### Usage

    BaseExplainer$get_col(col)

#### Arguments

- `col`:

  feature name

#### Returns

vector of feature values

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    table(explainer$get_col(col = "Sex"))

------------------------------------------------------------------------

### `BaseExplainer$get_description()`

Gets the description of a feature.

#### Usage

    BaseExplainer$get_description(col)

#### Arguments

- `col`:

  feature name

#### Returns

character string; "" when there is none

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_description(col = "Age")

------------------------------------------------------------------------

### `BaseExplainer$get_description_list()`

Gets the descriptions of several features.

#### Usage

    BaseExplainer$get_description_list(cols)

#### Arguments

- `cols`:

  feature names

#### Returns

named character vector

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_description_list(cols = c("Age", "Sex"))

------------------------------------------------------------------------

### `BaseExplainer$get_descriptions_df()`

Gets a table of the features and their descriptions.

#### Usage

    BaseExplainer$get_descriptions_df(
      sort = c("alphabet", "shap"),
      pos_label = NULL
    )

#### Arguments

- `sort`:

  "alphabet", or "shap" for the most important first

- `pos_label`:

  class (classifiers)

#### Returns

data frame with `Feature` and `Description`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_descriptions_df(sort = "shap")

------------------------------------------------------------------------

### `BaseExplainer$get_ordered_cats()`

Gets the levels of a categorical feature in a chosen order.

#### Usage

    BaseExplainer$get_ordered_cats(
      col,
      topx = NULL,
      sort = c("alphabet", "freq", "shap"),
      pos_label = NULL
    )

#### Arguments

- `col`:

  feature name

- `topx`:

  keep the first `topx` levels; `NULL` for all

- `sort`:

  "alphabet", "freq" (the most frequent first) or "shap" (the largest
  mean absolute SHAP value first)

- `pos_label`:

  class (classifiers)

#### Returns

character vector of levels

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_ordered_cats(col = "Sex", sort = "freq")

------------------------------------------------------------------------

### `BaseExplainer$get_random_index()`

Picks a random row name, optionally among the rows with some feature
values.

#### Usage

    BaseExplainer$get_random_index(feature_filters = NULL, ...)

#### Arguments

- `feature_filters`:

  named list: feature -\> `list(min=,max=)` for a range (either end may
  be left out), or the values to keep; `NA` among them keeps the missing
  values

- `...`:

  filters of the subclasses

#### Returns

row name

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_random_index(
      feature_filters = list(Sex = "female", Age = list(min = 30))
    )

------------------------------------------------------------------------

### `BaseExplainer$get_idx_sample()`

Gets the numbers of up to `sample_size` evenly spaced rows, the same
rows on every call.

#### Usage

    BaseExplainer$get_idx_sample(sample_size = NULL)

#### Arguments

- `sample_size`:

  number of rows; `NULL` for all rows

#### Returns

row numbers

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_idx_sample(sample_size = 5)

------------------------------------------------------------------------

### `BaseExplainer$compute_permutation_importances()`

Computes permutation importances: the drop in score when a feature is
shuffled.

#### Usage

    BaseExplainer$compute_permutation_importances(
      n_repeats = 5,
      seed = 1,
      pos_label = NULL
    )

#### Arguments

- `n_repeats`:

  number of shuffles per feature

- `seed`:

  seed of the shuffles; the random stream of the caller is put back
  afterwards

- `pos_label`:

  class (classifiers)

#### Details

The score is `permutation_metric`, else the ROC AUC for classifiers and
R-squared for regression, averaged over `n_repeats` shuffles. A one-hot
group is shuffled as one feature. With `cv` the drops are computed on
the held-out rows of each fold, with the model fitted on the other rows,
and averaged over the folds. The results are cached per class,
`n_repeats` and `seed`.

#### Returns

data frame with `Feature` and `Importance`, the most important first

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$compute_permutation_importances(n_repeats = 3, seed = 1)

------------------------------------------------------------------------

### `BaseExplainer$get_permutation_importances_df()`

Gets the permutation importances, optionally only the top ones.

#### Usage

    BaseExplainer$get_permutation_importances_df(
      topx = NULL,
      cutoff = NULL,
      pos_label = NULL
    )

#### Arguments

- `topx`:

  keep the `topx` most important features; `NULL` for all

- `cutoff`:

  keep the features with an importance of at least `cutoff`; `NULL` for
  all

- `pos_label`:

  class (classifiers)

#### Returns

data frame with `Feature` and `Importance`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_permutation_importances_df(topx = 3)

------------------------------------------------------------------------

### `BaseExplainer$get_importances_df()`

Gets the SHAP or the permutation importances.

#### Usage

    BaseExplainer$get_importances_df(
      kind = c("shap", "permutation"),
      topx = NULL,
      cutoff = NULL,
      pos_label = NULL
    )

#### Arguments

- `kind`:

  "shap" (mean absolute SHAP value) or "permutation"

- `topx`:

  keep the `topx` most important features; `NULL` for all

- `cutoff`:

  keep the features with an importance of at least `cutoff`; `NULL` for
  all

- `pos_label`:

  class (classifiers)

#### Returns

data frame with `Feature` and `MeanAbsShap` or `Importance`, the most
important first

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_importances_df(kind = "shap", topx = 3)

------------------------------------------------------------------------

### `BaseExplainer$get_shap_values_df()`

Gets the SHAP values of the encoded columns.

#### Usage

    BaseExplainer$get_shap_values_df(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

#### Returns

data frame with a row per row and a column per column of `X`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    head(explainer$get_shap_values_df())

------------------------------------------------------------------------

### `BaseExplainer$get_shap_base_value()`

Gets the SHAP base value: the average prediction on the SHAP scale.

#### Usage

    BaseExplainer$get_shap_base_value(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

#### Returns

number

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_shap_base_value(pos_label = "Survived")

------------------------------------------------------------------------

### `BaseExplainer$get_shap_values_df_cats()`

Gets the SHAP values with each one-hot group added up into one column.

#### Usage

    BaseExplainer$get_shap_values_df_cats(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

#### Returns

data frame with a column per feature of `X_cats`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    head(explainer$get_shap_values_df_cats())

------------------------------------------------------------------------

### `BaseExplainer$compute_mean_abs_shap_df()`

Computes the mean absolute SHAP value of each feature.

#### Usage

    BaseExplainer$compute_mean_abs_shap_df(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

#### Returns

data frame with `Feature` and `MeanAbsShap`, in the order of `X_cats`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$compute_mean_abs_shap_df()

------------------------------------------------------------------------

### `BaseExplainer$get_mean_abs_shap_df()`

Gets the mean absolute SHAP values, the largest first.

#### Usage

    BaseExplainer$get_mean_abs_shap_df(
      topx = NULL,
      cutoff = NULL,
      pos_label = NULL
    )

#### Arguments

- `topx`:

  keep the `topx` most important features; `NULL` for all

- `cutoff`:

  keep the features with a mean absolute SHAP value of at least
  `cutoff`; `NULL` for all

- `pos_label`:

  class (classifiers)

#### Returns

data frame with `Feature` and `MeanAbsShap`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_mean_abs_shap_df(topx = 3)

------------------------------------------------------------------------

### `BaseExplainer$get_columns_ranked_by_shap()`

Gets the feature names, the most important first.

#### Usage

    BaseExplainer$get_columns_ranked_by_shap(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

#### Returns

character vector of feature names

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_columns_ranked_by_shap()

------------------------------------------------------------------------

### `BaseExplainer$get_shap_row()`

Gets the SHAP values of one stored row, or of a what-if row.

#### Usage

    BaseExplainer$get_shap_row(index = NULL, X_row = NULL, pos_label = NULL)

#### Arguments

- `index`:

  a row name

- `X_row`:

  data frame with one row of encoded features (what-if)

- `pos_label`:

  class (classifiers)

#### Details

A what-if row is explained against the background data of the explainer,
and so is a row of `set_X_row_func()`.

#### Returns

list with `S` (a matrix with one row of SHAP values), `baseline` and `X`
(the row with the one-hot groups merged)

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    row <- explainer$get_shap_row(index = explainer$get_index(idx = 3))
    row$S

------------------------------------------------------------------------

### `BaseExplainer$get_top_shap_interactions()`

Ranks the other features by how much of the spread in the SHAP values of
`col` goes with their values.

#### Usage

    BaseExplainer$get_top_shap_interactions(col, topx = NULL, pos_label = NULL)

#### Arguments

- `col`:

  feature name

- `topx`:

  keep the first `topx` features; `NULL` for all

- `pos_label`:

  class (classifiers)

#### Details

The score is the absolute correlation, or eta squared for a categorical
feature: a cheap stand-in for SHAP interaction values, used to pick the
color of the dependence plot.

#### Returns

character vector of feature names

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_top_shap_interactions(col = "Age", topx = 2)

------------------------------------------------------------------------

### `BaseExplainer$get_contrib_df()`

Gets the contribution (SHAP value) of each feature to one prediction.

#### Usage

    BaseExplainer$get_contrib_df(
      index = NULL,
      X_row = NULL,
      topx = NULL,
      cutoff = NULL,
      sort = c("abs", "high-to-low", "low-to-high", "importance"),
      pos_label = NULL
    )

#### Arguments

- `index`:

  a row name

- `X_row`:

  data frame with one row of encoded features (what-if)

- `topx`:

  keep the `topx` largest contributions, after sorting; `NULL` for all

- `cutoff`:

  keep the contributions of at least `cutoff` in absolute value; `NULL`
  for all

- `sort`:

  "abs", "high-to-low", "low-to-high" or "importance" (the overall mean
  absolute SHAP value)

- `pos_label`:

  class (classifiers)

#### Details

The attributes hold `base_value`, `rest` (the sum of the contributions
left out by `topx` and `cutoff`), `n_rest`, `prediction` (on the SHAP
scale) and `model_output`.

#### Returns

data frame with `Feature`, `Value` and `Contribution`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_contrib_df(index = explainer$get_index(idx = 3), topx = 3)

------------------------------------------------------------------------

### `BaseExplainer$get_contrib_summary_df()`

Gets the contributions as a readable table: the average prediction, a
row per feature, the features left out, and the prediction.

#### Usage

    BaseExplainer$get_contrib_summary_df(
      index = NULL,
      X_row = NULL,
      topx = NULL,
      round = 3,
      pos_label = NULL
    )

#### Arguments

- `index`:

  a row name

- `X_row`:

  data frame with one row of encoded features (what-if)

- `topx`:

  keep the `topx` largest contributions; `NULL` for all

- `round`:

  number of decimals

- `pos_label`:

  class (classifiers)

#### Returns

data frame with `Reason` and `Effect`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$get_contrib_summary_df(index = explainer$get_index(idx = 3))

------------------------------------------------------------------------

### `BaseExplainer$compute_pdp_df()`

Computes the partial dependence of the prediction on `col`: the average
of the ICE lines, optionally with the line of one row.

#### Usage

    BaseExplainer$compute_pdp_df(
      col,
      index = NULL,
      X_row = NULL,
      sample = 500,
      n_grid_points = 10,
      sort = c("freq", "alphabet"),
      pos_label = NULL,
      drop_na = TRUE
    )

#### Arguments

- `col`:

  feature name

- `index`:

  a row name to draw on top

- `X_row`:

  data frame with one row of encoded features to draw on top (what-if)

- `sample`:

  number of evenly spaced rows for the ICE lines

- `n_grid_points`:

  number of grid values (levels of a categorical feature)

- `sort`:

  order of the levels of a categorical feature: "freq" or "alphabet"

- `pos_label`:

  class (classifiers)

- `drop_na`:

  leave the rows whose value of `col` is `na_fill` out of the ICE lines,
  and `na_fill` out of the grid (numeric features)

#### Returns

list with `grid`, `ice` (a matrix of rows by grid values), `pdp`,
`highlight` and `is_cat`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    pdp <- explainer$compute_pdp_df(col = "Age", n_grid_points = 5)
    pdp$pdp

------------------------------------------------------------------------

### `BaseExplainer$check_interactions_available()`

Checks whether SHAP interaction values can be computed for the model.

#### Usage

    BaseExplainer$check_interactions_available()

#### Details

They can for xgboost models, and for binary or regression ranger and
randomForest models; and they are there for any model after
`set_shap_interaction_values()`.

#### Returns

`TRUE` or `FALSE`

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$check_interactions_available()

------------------------------------------------------------------------

### `BaseExplainer$compute_shap_interactions_cats()`

Computes the SHAP interaction values with the one-hot groups merged.

#### Usage

    BaseExplainer$compute_shap_interactions_cats(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

#### Details

They are computed on first use, which can be slow, for at most
`interaction_rows` evenly spaced rows of `X`.

#### Returns

array of rows by features by features

#### Examples

    if (requireNamespace("xgboost", quietly = TRUE)) {
      explainer <- build_demo_explainer(
        type = "classifier",
        model = "xgboost"
      )
      A <- explainer$compute_shap_interactions_cats()
      dim(A)
    }

------------------------------------------------------------------------

### `BaseExplainer$get_interactions_df()`

Gets the mean absolute SHAP interaction value of `col` with each
feature, the largest first.

#### Usage

    BaseExplainer$get_interactions_df(col, topx = NULL, pos_label = NULL)

#### Arguments

- `col`:

  feature name

- `topx`:

  keep the first `topx` features; `NULL` for all

- `pos_label`:

  class (classifiers)

#### Details

The value of `col` with itself is its main effect.

#### Returns

data frame with `Feature` and `MeanAbsInteraction`

#### Examples

    if (requireNamespace("xgboost", quietly = TRUE)) {
      explainer <- build_demo_explainer(
        type = "classifier",
        model = "xgboost"
      )
      explainer$get_interactions_df(col = "Sex")
    }

------------------------------------------------------------------------

### `BaseExplainer$plot_importances()`

Plots the feature importances as bars.

#### Usage

    BaseExplainer$plot_importances(
      kind = c("shap", "permutation"),
      topx = 10,
      pos_label = NULL,
      source = "A"
    )

#### Arguments

- `kind`:

  "shap" or "permutation"

- `topx`:

  number of features

- `pos_label`:

  class (classifiers)

- `source`:

  plotly source id, for click events in Shiny

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    fig <- explainer$plot_importances(kind = "permutation", topx = 5)
    if (interactive()) fig

------------------------------------------------------------------------

### `BaseExplainer$plot_shap_summary()`

Plots the SHAP summary: the mean absolute SHAP values as bars, or every
row as a dot.

#### Usage

    BaseExplainer$plot_shap_summary(
      topx = 10,
      detailed = TRUE,
      pos_label = NULL,
      max_points = 2000,
      highlight_index = NULL,
      source = "A"
    )

#### Arguments

- `topx`:

  number of features

- `detailed`:

  a dot per row instead of bars

- `pos_label`:

  class (classifiers)

- `max_points`:

  at most this many evenly spaced rows as dots

- `highlight_index`:

  row name to mark; it is always among the dots

- `source`:

  plotly source id, for click events in Shiny

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    fig <- explainer$plot_shap_summary(topx = 5, detailed = TRUE)
    if (interactive()) fig

------------------------------------------------------------------------

### `BaseExplainer$plot_dependence()`

Plots the SHAP values of one feature against its values.

#### Usage

    BaseExplainer$plot_dependence(
      col,
      color_col = NULL,
      highlight_index = NULL,
      pos_label = NULL,
      max_points = 5000,
      topx = NULL,
      sort = c("alphabet", "freq", "shap"),
      remove_outliers = FALSE
    )

#### Arguments

- `col`:

  feature name

- `color_col`:

  feature that colors the dots; `NULL` for none

- `highlight_index`:

  row name to mark; it is always among the dots

- `pos_label`:

  class (classifiers)

- `max_points`:

  at most this many evenly spaced rows as dots

- `topx`:

  categorical `col`: number of levels shown; `NULL` for all

- `sort`:

  categorical `col`: order of the levels, "alphabet", "freq" or "shap"

- `remove_outliers`:

  leave out the rows whose numeric `col` or `color_col` lies more than
  1.5 times the interquartile range beyond the quartiles

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    fig <- explainer$plot_dependence(
      col = "Fare",
      color_col = "Sex",
      remove_outliers = TRUE
    )
    if (interactive()) fig

------------------------------------------------------------------------

### `BaseExplainer$plot_contributions()`

Plots the contributions to one prediction as a waterfall.

#### Usage

    BaseExplainer$plot_contributions(
      index = NULL,
      X_row = NULL,
      topx = 10,
      sort = "abs",
      pos_label = NULL,
      orientation = c("horizontal", "vertical")
    )

#### Arguments

- `index`:

  a row name

- `X_row`:

  data frame with one row of encoded features (what-if)

- `topx`:

  number of features shown; the rest form one bar

- `sort`:

  order of the features, see `get_contrib_df()`

- `pos_label`:

  class (classifiers)

- `orientation`:

  "horizontal" or "vertical" bars

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    fig <- explainer$plot_contributions(
      index = explainer$get_index(idx = 3),
      topx = 4
    )
    if (interactive()) fig

------------------------------------------------------------------------

### `BaseExplainer$plot_pdp()`

Plots the partial dependence of the prediction on one feature.

#### Usage

    BaseExplainer$plot_pdp(
      col,
      index = NULL,
      X_row = NULL,
      sample = 300,
      n_grid_points = 10,
      pos_label = NULL,
      sort = c("freq", "alphabet"),
      drop_na = TRUE,
      n_ice = 100
    )

#### Arguments

- `col`:

  feature name

- `index`:

  a row name to draw on top

- `X_row`:

  data frame with one row of encoded features to draw on top (what-if)

- `sample`:

  number of rows for the ICE lines

- `n_grid_points`:

  number of grid values

- `pos_label`:

  class (classifiers)

- `sort`:

  order of the levels of a categorical feature: "freq" or "alphabet"

- `drop_na`:

  leave `na_fill` out of the grid and its rows out of the ICE lines

- `n_ice`:

  number of ICE lines drawn

#### Returns

plotly figure

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    fig <- explainer$plot_pdp(
      col = "Age",
      index = explainer$get_index(idx = 3)
    )
    if (interactive()) fig

------------------------------------------------------------------------

### `BaseExplainer$plot_interactions()`

Plots the SHAP interactions of `col` with the other features: the mean
absolute values as bars, or every row as a dot.

#### Usage

    BaseExplainer$plot_interactions(
      col,
      topx = 10,
      pos_label = NULL,
      detailed = FALSE,
      max_points = 2000,
      highlight_index = NULL,
      source = "A"
    )

#### Arguments

- `col`:

  feature name

- `topx`:

  number of features

- `pos_label`:

  class (classifiers)

- `detailed`:

  a dot per row instead of bars, as in the SHAP summary

- `max_points`:

  at most this many evenly spaced rows as dots

- `highlight_index`:

  row name to mark; it is always among the dots

- `source`:

  plotly source id, for click events in Shiny

#### Returns

plotly figure

#### Examples

    if (requireNamespace("xgboost", quietly = TRUE)) {
      explainer <- build_demo_explainer(
        type = "classifier",
        model = "xgboost"
      )
      fig <- explainer$plot_interactions(col = "Sex", detailed = TRUE)
    }

------------------------------------------------------------------------

### `BaseExplainer$plot_interaction_dependence()`

Plots the SHAP interaction value of `col` and `interact_col` against the
value of `col`, colored by `interact_col`.

#### Usage

    BaseExplainer$plot_interaction_dependence(
      col,
      interact_col,
      highlight_index = NULL,
      pos_label = NULL,
      topx = NULL,
      sort = c("alphabet", "freq", "shap"),
      remove_outliers = FALSE,
      max_points = NULL
    )

#### Arguments

- `col`:

  feature name

- `interact_col`:

  the other feature

- `highlight_index`:

  row name to mark; it is always among the dots

- `pos_label`:

  class (classifiers)

- `topx`:

  categorical `col`: number of levels shown; `NULL` for all

- `sort`:

  categorical `col`: order of the levels, "alphabet", "freq" or "shap"

- `remove_outliers`:

  leave out the rows whose numeric `col` or `interact_col` lies more
  than 1.5 times the interquartile range beyond the quartiles

- `max_points`:

  at most this many evenly spaced rows as dots; `NULL` for all

#### Returns

plotly figure

#### Examples

    if (requireNamespace("xgboost", quietly = TRUE)) {
      explainer <- build_demo_explainer(
        type = "classifier",
        model = "xgboost"
      )
      fig <- explainer$plot_interaction_dependence(
        col = "Age",
        interact_col = "Sex"
      )
    }

------------------------------------------------------------------------

### `BaseExplainer$set_shap_values()`

Sets SHAP values computed elsewhere, so the explainer does not compute
them.

#### Usage

    BaseExplainer$set_shap_values(base_value, shap_values)

#### Arguments

- `base_value`:

  the average prediction on the SHAP scale: one number, or one per class

- `shap_values`:

  matrix with a row per row and a column per column of `X`, or a list of
  them, one per class

#### Details

Use it for large models and data, whose SHAP values you computed once on
faster hardware. The values must be on the scale of `model_output`. A
classifier takes a list with a matrix per class and a base value per
class; a binary classifier also takes one matrix and one base value, of
the second class.

#### Returns

the explainer, invisibly

#### Examples

    explainer <- build_demo_explainer(type = "regression")
    S <- shapviz::get_shap_values(explainer$shap)
    explainer$set_shap_values(
      base_value = explainer$get_shap_base_value(),
      shap_values = S
    )

------------------------------------------------------------------------

### `BaseExplainer$set_shap_interaction_values()`

Sets SHAP interaction values computed elsewhere.

#### Usage

    BaseExplainer$set_shap_interaction_values(shap_interaction_values)

#### Arguments

- `shap_interaction_values`:

  array of rows by columns by columns of `X`, or a list of them, one per
  class

#### Details

The Interactions tab then works for any model. A classifier takes a list
with an array per class; a binary classifier also takes one array, of
the second class.

#### Returns

the explainer, invisibly

#### Examples

    explainer <- build_demo_explainer(type = "regression")
    n <- nrow(explainer$X)
    p <- ncol(explainer$X)
    A <- array(0, dim = c(n, p, p))
    explainer$set_shap_interaction_values(shap_interaction_values = A)
    explainer$check_interactions_available()

------------------------------------------------------------------------

### `BaseExplainer$compute_memory_usage()`

Computes how much memory each part of the explainer takes.

#### Usage

    BaseExplainer$compute_memory_usage(cutoff = 0)

#### Arguments

- `cutoff`:

  leave out the parts of at most `cutoff` bytes

#### Details

It covers the fields, the stored results and the cache.

#### Returns

data frame with `property`, `type`, `bytes` and `size`, the largest
first

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    invisible(explainer$preds)
    explainer$compute_memory_usage(cutoff = 1000)

------------------------------------------------------------------------

### `BaseExplainer$dump()`

Saves the explainer to a file with
[`saveRDS()`](https://rdrr.io/r/base/readRDS.html);
[`readRDS()`](https://rdrr.io/r/base/readRDS.html) reads it back.

#### Usage

    BaseExplainer$dump(path)

#### Arguments

- `path`:

  file name

#### Returns

`NULL`, invisibly

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    file <- tempfile(fileext = ".rds")
    explainer$dump(path = file)
    copy <- readRDS(file)

------------------------------------------------------------------------

### `BaseExplainer$print()`

Prints a one-line summary of the explainer.

#### Usage

    BaseExplainer$print(...)

#### Arguments

- `...`:

  not used

#### Returns

the explainer, invisibly

#### Examples

    explainer <- build_demo_explainer(type = "classifier")
    explainer$print()

------------------------------------------------------------------------

### `BaseExplainer$clone()`

The objects of this class are cloneable with this method.

#### Usage

    BaseExplainer$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
explainer
#> <ClassifierExplainer> n = 80, features = 5, SHAP: kernel (probability)
inherits(explainer, "BaseExplainer")
#> [1] TRUE

## ------------------------------------------------
## Method `BaseExplainer$new()`
## ------------------------------------------------

d <- get_titanic_fare()
cols <- c("Age", "PassengerClass")
model <- stats::lm(y ~ ., data = cbind(d$X_train[, cols], y = d$y_train))
explainer <- RegressionExplainer$new(
  model = model, X = d$X_test[1:50, cols], y = d$y_test[1:50],
  target = "Fare", units = "$"
)

## ------------------------------------------------
## Method `BaseExplainer$calculate_properties()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$calculate_properties()

## ------------------------------------------------
## Method `BaseExplainer$get_idx()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_idx(index = "Palsson, Master. Gosta Leonard")
#> [1] 3

## ------------------------------------------------
## Method `BaseExplainer$get_index()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_index(idx = 3)
#> [1] "Palsson, Master. Gosta Leonard"

## ------------------------------------------------
## Method `BaseExplainer$check_index()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$check_index(index = "Palsson, Master. Gosta Leonard")
#> [1] TRUE

## ------------------------------------------------
## Method `BaseExplainer$get_index_list()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
head(explainer$get_index_list())
#> [1] "Cumings, Mrs. John Bradley (Florence Briggs Thayer)" "Futrelle, Mrs. Jacques Heath (Lily May Peel)"        "Palsson, Master. Gosta Leonard"                     
#> [4] "Johnson, Mrs. Oscar W (Elisabeth Vilhelmina Berg)"   "Nasser, Mrs. Nicholas (Adele Achem)"                 "Saundercock, Mr. William Henry"                     

## ------------------------------------------------
## Method `BaseExplainer$reset_index_list()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$set_index_list_func(
  func = function() c(rownames(explainer$X), "new passenger")
)
explainer$reset_index_list()

## ------------------------------------------------
## Method `BaseExplainer$set_index_list_func()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$set_index_list_func(
  func = function() c(rownames(explainer$X), "new passenger")
)
tail(explainer$get_index_list(), 2)
#> [1] "Gustafsson, Mr. Karl Gideon" "new passenger"              

## ------------------------------------------------
## Method `BaseExplainer$set_index_exists_func()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$set_index_exists_func(
  func = function(index) startsWith(index, "new")
)
explainer$check_index(index = "new passenger")
#> [1] TRUE

## ------------------------------------------------
## Method `BaseExplainer$set_X_row_func()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$set_index_exists_func(
  func = function(index) identical(index, "new passenger")
)
explainer$set_X_row_func(
  func = function(index) explainer$X[1, , drop = FALSE]
)
explainer$get_X_row(index = "new passenger")
#>               Age PassengerClass No_of_siblings_plus_spouses_on_board Sex_female Sex_male    Fare
#> new passenger  38              1                                    1          0        0 71.2833

## ------------------------------------------------
## Method `BaseExplainer$set_y_func()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$set_index_exists_func(
  func = function(index) identical(index, "new passenger")
)
explainer$set_y_func(func = function(index) 1)
explainer$get_y(index = "new passenger")
#> [1] 1

## ------------------------------------------------
## Method `BaseExplainer$get_X_row()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_X_row(index = explainer$get_index(idx = 3))
#>                                Age PassengerClass No_of_siblings_plus_spouses_on_board Sex_female Sex_male   Fare
#> Palsson, Master. Gosta Leonard   2              3                                    3          0        1 21.075

## ------------------------------------------------
## Method `BaseExplainer$get_X_cats_row()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_X_cats_row(index = explainer$get_index(idx = 3))
#>                                Age PassengerClass No_of_siblings_plus_spouses_on_board   Fare  Sex
#> Palsson, Master. Gosta Leonard   2              3                                    3 21.075 male

## ------------------------------------------------
## Method `BaseExplainer$get_y()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_y(index = explainer$get_index(idx = 3))
#> [1] 0

## ------------------------------------------------
## Method `BaseExplainer$get_prediction()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_prediction(
  index = explainer$get_index(idx = 3),
  pos_label = "Survived"
)
#> [1] 0.05024988

## ------------------------------------------------
## Method `BaseExplainer$get_pred_percentiles()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
head(explainer$get_pred_percentiles())
#> [1] 0.5375 0.9000 0.0375 0.8375 0.8500 0.3125

## ------------------------------------------------
## Method `BaseExplainer$get_prediction_percentile()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_prediction_percentile(index = explainer$get_index(idx = 3))
#> [1] 0.0375

## ------------------------------------------------
## Method `BaseExplainer$get_col()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
table(explainer$get_col(col = "Sex"))
#> 
#> female   male 
#>     28     51 

## ------------------------------------------------
## Method `BaseExplainer$get_description()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_description(col = "Age")
#> [1] "Age of the passenger"

## ------------------------------------------------
## Method `BaseExplainer$get_description_list()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_description_list(cols = c("Age", "Sex"))
#>                    Age                    Sex 
#> "Age of the passenger"  "Gender of passenger" 

## ------------------------------------------------
## Method `BaseExplainer$get_descriptions_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_descriptions_df(sort = "shap")
#>                                Feature                                                           Description
#> 1                                  Sex                                                   Gender of passenger
#> 2                       PassengerClass                        The class of the ticket: 1st, 2nd or 3rd class
#> 3 No_of_siblings_plus_spouses_on_board The sum of the number of siblings plus the number of spouses on board
#> 4                                 Fare                      The amount of money people paid for their ticket
#> 5                                  Age                                                  Age of the passenger

## ------------------------------------------------
## Method `BaseExplainer$get_ordered_cats()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_ordered_cats(col = "Sex", sort = "freq")
#> [1] "male"   "female"

## ------------------------------------------------
## Method `BaseExplainer$get_random_index()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_random_index(
  feature_filters = list(Sex = "female", Age = list(min = 30))
)
#> [1] "Andrews, Miss. Kornelia Theodosia"

## ------------------------------------------------
## Method `BaseExplainer$get_idx_sample()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_idx_sample(sample_size = 5)
#> [1]  1 21 40 60 80

## ------------------------------------------------
## Method `BaseExplainer$compute_permutation_importances()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$compute_permutation_importances(n_repeats = 3, seed = 1)
#>                                Feature    Importance
#> 1                                  Sex  0.4457502374
#> 2                       PassengerClass  0.0303893637
#> 3                                 Fare  0.0011870845
#> 4                                  Age  0.0002374169
#> 5 No_of_siblings_plus_spouses_on_board -0.0102089269

## ------------------------------------------------
## Method `BaseExplainer$get_permutation_importances_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_permutation_importances_df(topx = 3)
#>          Feature   Importance
#> 1            Sex 0.3712250712
#> 2 PassengerClass 0.0430199430
#> 3            Age 0.0002849003

## ------------------------------------------------
## Method `BaseExplainer$get_importances_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_importances_df(kind = "shap", topx = 3)
#>                                Feature MeanAbsShap
#> 1                                  Sex  0.22733947
#> 2                       PassengerClass  0.09420754
#> 3 No_of_siblings_plus_spouses_on_board  0.03339090

## ------------------------------------------------
## Method `BaseExplainer$get_shap_values_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
head(explainer$get_shap_values_df())
#>            Age PassengerClass No_of_siblings_plus_spouses_on_board Sex_female      Sex_male         Fare
#> 1 0.0016929619     0.16292032                          -0.04421036 -0.1655501 -2.463172e-18  0.030343789
#> 2 0.0013873553     0.16397426                          -0.03044848  0.3498615 -6.635317e-17  0.016548010
#> 3 0.0009531391    -0.06443257                          -0.10679229 -0.1465467  1.275022e-16 -0.003369507
#> 4 0.0016727566    -0.07636564                           0.02388964  0.3519793 -6.700369e-17 -0.009414951
#> 5 0.0015034538     0.05030411                          -0.03579932  0.3619387  4.119968e-17  0.003448349
#> 6 0.0012392351    -0.07844196                           0.01327627 -0.1681143  1.279359e-17 -0.010386064

## ------------------------------------------------
## Method `BaseExplainer$get_shap_base_value()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_shap_base_value(pos_label = "Survived")
#> [1] 0.3704378

## ------------------------------------------------
## Method `BaseExplainer$get_shap_values_df_cats()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
head(explainer$get_shap_values_df_cats())
#>            Age PassengerClass No_of_siblings_plus_spouses_on_board         Fare        Sex
#> 1 0.0016929619     0.16292032                          -0.04421036  0.030343789 -0.1655501
#> 2 0.0013873553     0.16397426                          -0.03044848  0.016548010  0.3498615
#> 3 0.0009531391    -0.06443257                          -0.10679229 -0.003369507 -0.1465467
#> 4 0.0016727566    -0.07636564                           0.02388964 -0.009414951  0.3519793
#> 5 0.0015034538     0.05030411                          -0.03579932  0.003448349  0.3619387
#> 6 0.0012392351    -0.07844196                           0.01327627 -0.010386064 -0.1681143

## ------------------------------------------------
## Method `BaseExplainer$compute_mean_abs_shap_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$compute_mean_abs_shap_df()
#>                                Feature MeanAbsShap
#> 1                                  Age 0.001828339
#> 2                       PassengerClass 0.094207539
#> 3 No_of_siblings_plus_spouses_on_board 0.033390899
#> 4                                 Fare 0.014069986
#> 5                                  Sex 0.227339468

## ------------------------------------------------
## Method `BaseExplainer$get_mean_abs_shap_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_mean_abs_shap_df(topx = 3)
#>                                Feature MeanAbsShap
#> 1                                  Sex  0.22733947
#> 2                       PassengerClass  0.09420754
#> 3 No_of_siblings_plus_spouses_on_board  0.03339090

## ------------------------------------------------
## Method `BaseExplainer$get_columns_ranked_by_shap()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_columns_ranked_by_shap()
#> [1] "Sex"                                  "PassengerClass"                       "No_of_siblings_plus_spouses_on_board" "Fare"                                 "Age"                                 

## ------------------------------------------------
## Method `BaseExplainer$get_shap_row()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
row <- explainer$get_shap_row(index = explainer$get_index(idx = 3))
row$S
#>               Age PassengerClass No_of_siblings_plus_spouses_on_board Sex_female     Sex_male         Fare
#> [1,] 0.0009531391    -0.06443257                           -0.1067923 -0.1465467 1.275022e-16 -0.003369507

## ------------------------------------------------
## Method `BaseExplainer$get_top_shap_interactions()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_top_shap_interactions(col = "Age", topx = 2)
#> [1] "No_of_siblings_plus_spouses_on_board" "Fare"                                

## ------------------------------------------------
## Method `BaseExplainer$get_contrib_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_contrib_df(index = explainer$get_index(idx = 3), topx = 3)
#>                                Feature Value Contribution
#> 1                                  Sex  male  -0.14654665
#> 2 No_of_siblings_plus_spouses_on_board     3  -0.10679229
#> 3                       PassengerClass     3  -0.06443257

## ------------------------------------------------
## Method `BaseExplainer$get_contrib_summary_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$get_contrib_summary_df(index = explainer$get_index(idx = 3))
#>                                     Reason Effect
#> 1                    Average of population  0.370
#> 2                               Sex = male -0.147
#> 3 No_of_siblings_plus_spouses_on_board = 3 -0.107
#> 4                       PassengerClass = 3 -0.064
#> 5                            Fare = 21.075 -0.003
#> 6                                  Age = 2 +0.001
#> 7                         Final prediction  0.050

## ------------------------------------------------
## Method `BaseExplainer$compute_pdp_df()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
pdp <- explainer$compute_pdp_df(col = "Age", n_grid_points = 5)
pdp$pdp
#>         2        19        27        38        63 
#> 0.3661531 0.3662291 0.3662648 0.3663140 0.3664258 

## ------------------------------------------------
## Method `BaseExplainer$check_interactions_available()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$check_interactions_available()
#> [1] FALSE

## ------------------------------------------------
## Method `BaseExplainer$compute_shap_interactions_cats()`
## ------------------------------------------------

if (requireNamespace("xgboost", quietly = TRUE)) {
  explainer <- build_demo_explainer(
    type = "classifier",
    model = "xgboost"
  )
  A <- explainer$compute_shap_interactions_cats()
  dim(A)
}
#> [1] 80  5  5

## ------------------------------------------------
## Method `BaseExplainer$get_interactions_df()`
## ------------------------------------------------

if (requireNamespace("xgboost", quietly = TRUE)) {
  explainer <- build_demo_explainer(
    type = "classifier",
    model = "xgboost"
  )
  explainer$get_interactions_df(col = "Sex")
}
#>                                Feature MeanAbsInteraction
#> 1                                  Sex         1.13805764
#> 2                       PassengerClass         0.27176928
#> 3                                 Fare         0.18953713
#> 4                                  Age         0.07323053
#> 5 No_of_siblings_plus_spouses_on_board         0.02040519

## ------------------------------------------------
## Method `BaseExplainer$plot_importances()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
fig <- explainer$plot_importances(kind = "permutation", topx = 5)
if (interactive()) fig

## ------------------------------------------------
## Method `BaseExplainer$plot_shap_summary()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
fig <- explainer$plot_shap_summary(topx = 5, detailed = TRUE)
if (interactive()) fig

## ------------------------------------------------
## Method `BaseExplainer$plot_dependence()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
fig <- explainer$plot_dependence(
  col = "Fare",
  color_col = "Sex",
  remove_outliers = TRUE
)
if (interactive()) fig

## ------------------------------------------------
## Method `BaseExplainer$plot_contributions()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
fig <- explainer$plot_contributions(
  index = explainer$get_index(idx = 3),
  topx = 4
)
if (interactive()) fig

## ------------------------------------------------
## Method `BaseExplainer$plot_pdp()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
fig <- explainer$plot_pdp(
  col = "Age",
  index = explainer$get_index(idx = 3)
)
if (interactive()) fig

## ------------------------------------------------
## Method `BaseExplainer$plot_interactions()`
## ------------------------------------------------

if (requireNamespace("xgboost", quietly = TRUE)) {
  explainer <- build_demo_explainer(
    type = "classifier",
    model = "xgboost"
  )
  fig <- explainer$plot_interactions(col = "Sex", detailed = TRUE)
}

## ------------------------------------------------
## Method `BaseExplainer$plot_interaction_dependence()`
## ------------------------------------------------

if (requireNamespace("xgboost", quietly = TRUE)) {
  explainer <- build_demo_explainer(
    type = "classifier",
    model = "xgboost"
  )
  fig <- explainer$plot_interaction_dependence(
    col = "Age",
    interact_col = "Sex"
  )
}

## ------------------------------------------------
## Method `BaseExplainer$set_shap_values()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "regression")
S <- shapviz::get_shap_values(explainer$shap)
explainer$set_shap_values(
  base_value = explainer$get_shap_base_value(),
  shap_values = S
)

## ------------------------------------------------
## Method `BaseExplainer$set_shap_interaction_values()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "regression")
n <- nrow(explainer$X)
p <- ncol(explainer$X)
A <- array(0, dim = c(n, p, p))
explainer$set_shap_interaction_values(shap_interaction_values = A)
explainer$check_interactions_available()
#> [1] TRUE

## ------------------------------------------------
## Method `BaseExplainer$compute_memory_usage()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
invisible(explainer$preds)
explainer$compute_memory_usage(cutoff = 1000)
#>                   property       type  bytes      size
#> 1                    model        glm 894360 873.4 KiB
#> 2                        X data.frame  11336  11.1 KiB
#> 3             descriptions       list   2640   2.6 KiB
#> 4 private$.pred_probas_raw     matrix   1864   1.8 KiB

## ------------------------------------------------
## Method `BaseExplainer$dump()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
file <- tempfile(fileext = ".rds")
explainer$dump(path = file)
copy <- readRDS(file)

## ------------------------------------------------
## Method `BaseExplainer$print()`
## ------------------------------------------------

explainer <- build_demo_explainer(type = "classifier")
explainer$print()
#> <ClassifierExplainer> n = 80, features = 5, SHAP: kernel (probability)
```
