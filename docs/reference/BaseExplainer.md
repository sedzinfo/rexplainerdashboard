# BaseExplainer: shared fields and methods of the classifier and regression explainers

You will not normally construct this directly - use
[`build_explainer()`](build_explainer.md).

Every method that depends on the class being explained takes a
`pos_label` argument (a label such as `"Survived"` or a class number);
`NULL` means the explainer's own `pos_label`. Regression explainers
ignore it. Passing the class as an argument, instead of setting
`explainer$pos_label`, is what lets one explainer serve several
dashboard sessions at once.

## Public fields

- `model`:

  the fitted model

- `X`:

  data.frame of the encoded, model-ready feature columns

- `y`:

  observed outcome (may be `NULL`)

- `cats`:

  named list: categorical group -\> its one-hot columns of `X`

- `X_background`:

  reference data for SHAP (`NULL`: `X`, see
  [`compute_shap()`](compute_shap.md))

- `shap_method`:

  SHAP backend, see [`compute_shap()`](compute_shap.md)

- `model_output`:

  scale of the SHAP values: "raw", "logodds" or "probability"

- `descriptions`:

  named list: feature -\> description

- `index_name`:

  what one row is called, e.g. "Passenger"

- `target`:

  name of the outcome

- `units`:

  units of the outcome (regression)

- `na_fill`:

  value that stands for a missing value in `X`

- `predict_fn`:

  `function(model, X)` giving predictions, see
  [`predict_model()`](predict_model.md)

- `is_tree_explainer`:

  `TRUE` for xgboost, lightgbm, ranger and randomForest models

- `tree_backend`:

  "xgboost", "lightgbm", "ranger", "randomForest" or `NA`

- `cache`:

  environment holding derived results (merged SHAP values, tree tables)

- `interaction_rows`:

  SHAP interaction values are computed for at most this many (evenly
  spaced) rows

## Active bindings

- `X_cats`:

  `X` with the one-hot groups merged into factor columns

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

- [`BaseExplainer$index_exists()`](#method-BaseExplainer-index_exists)

- [`BaseExplainer$get_index_list()`](#method-BaseExplainer-get_index_list)

- [`BaseExplainer$get_X_row()`](#method-BaseExplainer-get_X_row)

- [`BaseExplainer$get_X_cats_row()`](#method-BaseExplainer-get_X_cats_row)

- [`BaseExplainer$get_y()`](#method-BaseExplainer-get_y)

- [`BaseExplainer$get_col()`](#method-BaseExplainer-get_col)

- [`BaseExplainer$description()`](#method-BaseExplainer-description)

- [`BaseExplainer$description_list()`](#method-BaseExplainer-description_list)

- [`BaseExplainer$get_descriptions_df()`](#method-BaseExplainer-get_descriptions_df)

- [`BaseExplainer$ordered_cats()`](#method-BaseExplainer-ordered_cats)

- [`BaseExplainer$random_index()`](#method-BaseExplainer-random_index)

- [`BaseExplainer$get_idx_sample()`](#method-BaseExplainer-get_idx_sample)

- [`BaseExplainer$permutation_importances()`](#method-BaseExplainer-permutation_importances)

- [`BaseExplainer$get_permutation_importances_df()`](#method-BaseExplainer-get_permutation_importances_df)

- [`BaseExplainer$get_importances_df()`](#method-BaseExplainer-get_importances_df)

- [`BaseExplainer$get_shap_values_df()`](#method-BaseExplainer-get_shap_values_df)

- [`BaseExplainer$get_shap_base_value()`](#method-BaseExplainer-get_shap_base_value)

- [`BaseExplainer$shap_values_df_cats()`](#method-BaseExplainer-shap_values_df_cats)

- [`BaseExplainer$mean_abs_shap_df()`](#method-BaseExplainer-mean_abs_shap_df)

- [`BaseExplainer$get_mean_abs_shap_df()`](#method-BaseExplainer-get_mean_abs_shap_df)

- [`BaseExplainer$columns_ranked_by_shap()`](#method-BaseExplainer-columns_ranked_by_shap)

- [`BaseExplainer$get_shap_row()`](#method-BaseExplainer-get_shap_row)

- [`BaseExplainer$top_shap_interactions()`](#method-BaseExplainer-top_shap_interactions)

- [`BaseExplainer$get_contrib_df()`](#method-BaseExplainer-get_contrib_df)

- [`BaseExplainer$get_contrib_summary_df()`](#method-BaseExplainer-get_contrib_summary_df)

- [`BaseExplainer$pdp_df()`](#method-BaseExplainer-pdp_df)

- [`BaseExplainer$interactions_available()`](#method-BaseExplainer-interactions_available)

- [`BaseExplainer$shap_interactions_cats()`](#method-BaseExplainer-shap_interactions_cats)

- [`BaseExplainer$get_interactions_df()`](#method-BaseExplainer-get_interactions_df)

- [`BaseExplainer$plot_importances()`](#method-BaseExplainer-plot_importances)

- [`BaseExplainer$plot_shap_summary()`](#method-BaseExplainer-plot_shap_summary)

- [`BaseExplainer$plot_dependence()`](#method-BaseExplainer-plot_dependence)

- [`BaseExplainer$plot_contributions()`](#method-BaseExplainer-plot_contributions)

- [`BaseExplainer$plot_pdp()`](#method-BaseExplainer-plot_pdp)

- [`BaseExplainer$plot_interactions()`](#method-BaseExplainer-plot_interactions)

- [`BaseExplainer$plot_interaction_dependence()`](#method-BaseExplainer-plot_interaction_dependence)

- [`BaseExplainer$dump()`](#method-BaseExplainer-dump)

- [`BaseExplainer$print()`](#method-BaseExplainer-print)

- [`BaseExplainer$clone()`](#method-BaseExplainer-clone)

------------------------------------------------------------------------

### `BaseExplainer$new()`

Construct an explainer. Prefer
[`build_explainer()`](build_explainer.md).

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
      predict_fn = NULL
    )

#### Arguments

- `model, X, y, X_background, descriptions, index_name, target, units, na_fill, predict_fn`:

  see the fields of the same name

- `cats`:

  one-hot groups: a named list such as
  `list(Sex = c("Sex_female", "Sex_male"))`, or plain prefixes such as
  `c("Sex", "Deck")` (every column starting with `Sex_` forms group Sex)

- `shap`:

  SHAP backend; "guess" picks one from the model class

------------------------------------------------------------------------

### `BaseExplainer$calculate_properties()`

Run the slow computations now (predictions, SHAP values, permutation
importances), e.g. before starting a dashboard.

#### Usage

    BaseExplainer$calculate_properties()

------------------------------------------------------------------------

### `BaseExplainer$get_idx()`

Row number of an index (row name).

#### Usage

    BaseExplainer$get_idx(index)

#### Arguments

- `index`:

  a row name of `X`

------------------------------------------------------------------------

### `BaseExplainer$get_index()`

Row name of a row number.

#### Usage

    BaseExplainer$get_index(idx)

#### Arguments

- `idx`:

  row number

------------------------------------------------------------------------

### `BaseExplainer$index_exists()`

Is `index` a row name of `X`?

#### Usage

    BaseExplainer$index_exists(index)

#### Arguments

- `index`:

  a row name

------------------------------------------------------------------------

### `BaseExplainer$get_index_list()`

All row names of `X`.

#### Usage

    BaseExplainer$get_index_list()

------------------------------------------------------------------------

### `BaseExplainer$get_X_row()`

One row of `X` (encoded columns).

#### Usage

    BaseExplainer$get_X_row(index = NULL, X_row = NULL)

#### Arguments

- `index`:

  a row name; ignored when `X_row` is given

- `X_row`:

  a 1-row data.frame, returned as it is

------------------------------------------------------------------------

### `BaseExplainer$get_X_cats_row()`

One row of `X_cats` (one-hot groups merged).

#### Usage

    BaseExplainer$get_X_cats_row(index = NULL, X_row = NULL)

#### Arguments

- `index`:

  a row name; ignored when `X_row` is given

- `X_row`:

  a 1-row data.frame of encoded columns

------------------------------------------------------------------------

### `BaseExplainer$get_y()`

Observed outcome of one row (`NA` without `y`).

#### Usage

    BaseExplainer$get_y(index)

#### Arguments

- `index`:

  a row name

------------------------------------------------------------------------

### `BaseExplainer$get_col()`

One column of `X_cats`.

#### Usage

    BaseExplainer$get_col(col)

#### Arguments

- `col`:

  feature name

------------------------------------------------------------------------

### `BaseExplainer$description()`

Description of a feature ("" when there is none).

#### Usage

    BaseExplainer$description(col)

#### Arguments

- `col`:

  feature name

------------------------------------------------------------------------

### `BaseExplainer$description_list()`

Descriptions of several features.

#### Usage

    BaseExplainer$description_list(cols)

#### Arguments

- `cols`:

  feature names

------------------------------------------------------------------------

### `BaseExplainer$get_descriptions_df()`

Table of features and their descriptions.

#### Usage

    BaseExplainer$get_descriptions_df(
      sort = c("alphabet", "shap"),
      pos_label = NULL
    )

#### Arguments

- `sort`:

  "alphabet" or "shap" (most important first)

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$ordered_cats()`

Levels of a categorical feature in a chosen order.

#### Usage

    BaseExplainer$ordered_cats(
      col,
      topx = NULL,
      sort = c("alphabet", "freq", "shap"),
      pos_label = NULL
    )

#### Arguments

- `col`:

  feature name

- `topx`:

  keep the first `topx` levels

- `sort`:

  "alphabet", "freq" (most frequent first) or "shap" (largest mean
  \|SHAP\| first)

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$random_index()`

A random row name.

#### Usage

    BaseExplainer$random_index(...)

#### Arguments

- `...`:

  filters of the subclasses

------------------------------------------------------------------------

### `BaseExplainer$get_idx_sample()`

Row numbers of up to `sample_size` evenly spaced rows (the same rows on
every call).

#### Usage

    BaseExplainer$get_idx_sample(sample_size = NULL)

#### Arguments

- `sample_size`:

  number of rows; `NULL` for all rows

------------------------------------------------------------------------

### `BaseExplainer$permutation_importances()`

Permutation importance: the drop in score (ROC AUC for classifiers,
R-squared for regression) when a feature is shuffled, averaged over
`n_repeats` shuffles. A one-hot group is shuffled as one feature. Cached
per class, `n_repeats` and `seed`.

#### Usage

    BaseExplainer$permutation_importances(
      n_repeats = 5,
      seed = 1,
      pos_label = NULL
    )

#### Arguments

- `n_repeats`:

  number of shuffles per feature

- `seed`:

  seed for the shuffles; the caller's random stream is restored
  afterwards

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$get_permutation_importances_df()`

Permutation importances, optionally only the top ones.

#### Usage

    BaseExplainer$get_permutation_importances_df(
      topx = NULL,
      cutoff = NULL,
      pos_label = NULL
    )

#### Arguments

- `topx`:

  keep the `topx` most important features

- `cutoff`:

  keep features with an importance of at least `cutoff`

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$get_importances_df()`

SHAP or permutation importances.

#### Usage

    BaseExplainer$get_importances_df(
      kind = c("shap", "permutation"),
      topx = NULL,
      cutoff = NULL,
      pos_label = NULL
    )

#### Arguments

- `kind`:

  "shap" (mean \|SHAP\|) or "permutation"

- `topx`:

  keep the `topx` most important features

- `cutoff`:

  keep features with an importance of at least `cutoff`

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$get_shap_values_df()`

SHAP values of the encoded columns as a data.frame.

#### Usage

    BaseExplainer$get_shap_values_df(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$get_shap_base_value()`

SHAP base value: the average prediction on the SHAP scale.

#### Usage

    BaseExplainer$get_shap_base_value(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$shap_values_df_cats()`

SHAP values with each one-hot group added up into one column.

#### Usage

    BaseExplainer$shap_values_df_cats(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$mean_abs_shap_df()`

Mean absolute SHAP value of every (merged) feature.

#### Usage

    BaseExplainer$mean_abs_shap_df(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$get_mean_abs_shap_df()`

Mean absolute SHAP values, largest first.

#### Usage

    BaseExplainer$get_mean_abs_shap_df(
      topx = NULL,
      cutoff = NULL,
      pos_label = NULL
    )

#### Arguments

- `topx`:

  keep the `topx` most important features

- `cutoff`:

  keep features with a mean \|SHAP\| of at least `cutoff`

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$columns_ranked_by_shap()`

Feature names, most important (mean \|SHAP\|) first.

#### Usage

    BaseExplainer$columns_ranked_by_shap(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$get_shap_row()`

SHAP values of one stored row (`index`) or of a what-if row (`X_row`):
`list(S = 1-row matrix, baseline =, X = merged row)`. A what-if row is
explained against the explainer's background data.

#### Usage

    BaseExplainer$get_shap_row(index = NULL, X_row = NULL, pos_label = NULL)

#### Arguments

- `index`:

  a row name

- `X_row`:

  a 1-row data.frame of encoded columns

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$top_shap_interactions()`

Features ranked by how much of the spread in `col`'s SHAP values goes
with their values (\|correlation\|, or eta squared for categories): a
cheap stand-in for SHAP interaction values, used to pick the colour of
the dependence plot.

#### Usage

    BaseExplainer$top_shap_interactions(col, topx = NULL, pos_label = NULL)

#### Arguments

- `col`:

  feature name

- `topx`:

  keep the first `topx` features

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$get_contrib_df()`

Contributions (SHAP values) of every feature to one prediction.
Attributes: `base_value`, `rest` (sum of the contributions left out by
`topx`/`cutoff`), `n_rest`, `prediction` (on the SHAP scale) and
`model_output`.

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

  a 1-row data.frame of encoded columns (what-if)

- `topx`:

  keep the `topx` largest contributions (after sorting)

- `cutoff`:

  keep contributions of at least `cutoff` in absolute value

- `sort`:

  "abs", "high-to-low", "low-to-high" or "importance" (overall mean
  \|SHAP\|)

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$get_contrib_summary_df()`

The contributions as a readable table: the average prediction, one row
per feature, the features left out, the prediction.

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

  a 1-row data.frame of encoded columns (what-if)

- `topx`:

  keep the `topx` largest contributions

- `round`:

  number of decimals

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$pdp_df()`

Partial dependence (average of the ICE lines) of `col`, optionally with
the line of one row.

#### Usage

    BaseExplainer$pdp_df(
      col,
      index = NULL,
      X_row = NULL,
      sample = 500,
      n_grid_points = 10,
      sort = c("freq", "alphabet"),
      pos_label = NULL
    )

#### Arguments

- `col`:

  feature name

- `index`:

  a row name to draw on top

- `X_row`:

  a 1-row data.frame to draw on top (what-if)

- `sample`:

  number of evenly spaced rows used for the ICE lines

- `n_grid_points`:

  number of grid values (levels for a categorical feature)

- `sort`:

  order of the levels of a categorical feature: "freq" or "alphabet"

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$interactions_available()`

Can SHAP interaction values be computed for this model? (xgboost, and
ranger/randomForest binary or regression models)

#### Usage

    BaseExplainer$interactions_available()

------------------------------------------------------------------------

### `BaseExplainer$shap_interactions_cats()`

SHAP interaction values with the one-hot groups merged: an array rows x
features x features, for at most `interaction_rows` evenly spaced rows
of `X`. Computed on first use (can be slow).

#### Usage

    BaseExplainer$shap_interactions_cats(pos_label = NULL)

#### Arguments

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$get_interactions_df()`

Mean absolute SHAP interaction value of `col` with every feature (itself
included: its main effect), largest first.

#### Usage

    BaseExplainer$get_interactions_df(col, topx = NULL, pos_label = NULL)

#### Arguments

- `col`:

  feature name

- `topx`:

  keep the first `topx` features

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$plot_importances()`

Bar chart of feature importances.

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

  plotly source id (for click events in Shiny)

------------------------------------------------------------------------

### `BaseExplainer$plot_shap_summary()`

SHAP summary: mean \|SHAP\| bars, or every row as a dot
(`detailed = TRUE`).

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

  dots per row instead of bars

- `pos_label`:

  class (classifiers)

- `max_points`:

  at most this many rows (evenly spaced) as dots

- `highlight_index`:

  row name to mark (always among the dots)

- `source`:

  plotly source id (for click events in Shiny)

------------------------------------------------------------------------

### `BaseExplainer$plot_dependence()`

SHAP dependence plot of one feature.

#### Usage

    BaseExplainer$plot_dependence(
      col,
      color_col = NULL,
      highlight_index = NULL,
      pos_label = NULL,
      max_points = 5000
    )

#### Arguments

- `col`:

  feature name

- `color_col`:

  feature that colours the dots (`NULL`: none)

- `highlight_index`:

  row name to mark (always among the dots)

- `pos_label`:

  class (classifiers)

- `max_points`:

  at most this many rows (evenly spaced) as dots

------------------------------------------------------------------------

### `BaseExplainer$plot_contributions()`

Waterfall chart of the contributions to one prediction.

#### Usage

    BaseExplainer$plot_contributions(
      index = NULL,
      X_row = NULL,
      topx = 10,
      sort = "abs",
      pos_label = NULL
    )

#### Arguments

- `index`:

  a row name

- `X_row`:

  a 1-row data.frame of encoded columns (what-if)

- `topx`:

  number of features shown; the rest is one "other features" bar

- `sort`:

  see `get_contrib_df()`

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$plot_pdp()`

Partial dependence plot.

#### Usage

    BaseExplainer$plot_pdp(
      col,
      index = NULL,
      X_row = NULL,
      sample = 300,
      n_grid_points = 10,
      pos_label = NULL
    )

#### Arguments

- `col`:

  feature name

- `index`:

  a row name to draw on top

- `X_row`:

  a 1-row data.frame to draw on top (what-if)

- `sample`:

  number of rows for the ICE lines

- `n_grid_points`:

  number of grid values

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$plot_interactions()`

Bar chart of the mean \|SHAP interaction\| of `col` with every feature.

#### Usage

    BaseExplainer$plot_interactions(col, topx = 10, pos_label = NULL)

#### Arguments

- `col`:

  feature name

- `topx`:

  number of features

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$plot_interaction_dependence()`

SHAP interaction dependence: the interaction value of `col` and
`interact_col` against the value of `col`, coloured by `interact_col`.

#### Usage

    BaseExplainer$plot_interaction_dependence(
      col,
      interact_col,
      highlight_index = NULL,
      pos_label = NULL
    )

#### Arguments

- `col`:

  feature name

- `interact_col`:

  the other feature

- `highlight_index`:

  row name to mark

- `pos_label`:

  class (classifiers)

------------------------------------------------------------------------

### `BaseExplainer$dump()`

Save the explainer with
[`saveRDS()`](https://rdrr.io/r/base/readRDS.html); read it back with
[`readRDS()`](https://rdrr.io/r/base/readRDS.html).

#### Usage

    BaseExplainer$dump(path)

#### Arguments

- `path`:

  file name

------------------------------------------------------------------------

### `BaseExplainer$print()`

Print a one-line summary.

#### Usage

    BaseExplainer$print(...)

#### Arguments

- `...`:

  ignored

------------------------------------------------------------------------

### `BaseExplainer$clone()`

The objects of this class are cloneable with this method.

#### Usage

    BaseExplainer$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.
