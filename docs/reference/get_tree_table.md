# One tree of the ensemble as a table of nodes

The common representation behind decision paths and tree diagrams of all
four backends: one row per node with `id`, `feature`, `split`, `op`
("\<", "\<=" or "=="), `yes` (child when `value op split` holds), `no`,
`missing` (child for a missing value), `leaf`, `value` (leaf prediction;
classifiers: for `pos_label`) and `label` (leaf text). The first row is
the root.

## Usage

``` r
get_tree_table(explainer, tree_idx, pos_label = NULL)
```

## Arguments

- explainer:

  an explainer of an xgboost, lightgbm, ranger or randomForest model

- tree_idx:

  1-based tree (forests) or boosting round (boosters)

- pos_label:

  class (classifiers); multiclass boosters have one tree per class and
  round
