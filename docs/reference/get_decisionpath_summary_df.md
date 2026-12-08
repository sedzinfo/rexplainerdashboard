# Human-readable decision path (one row of text per split)

Human-readable decision path (one row of text per split)

## Usage

``` r
get_decisionpath_summary_df(
  explainer,
  tree_idx,
  index = NULL,
  X_row = NULL,
  round = 2,
  pos_label = NULL
)
```

## Arguments

- explainer:

  a ClassifierExplainer/RegressionExplainer built on a tree model

- tree_idx:

  1-based tree (forests) or boosting round (boosters)

- index:

  stored row index, or supply `X_row` directly

- X_row:

  a 1-row data.frame of encoded columns

- round:

  number of decimals

- pos_label:

  class (classifiers)
