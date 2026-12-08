# Decision path: the split conditions one observation meets in one tree

Decision path: the split conditions one observation meets in one tree

## Usage

``` r
get_decisionpath_df(
  explainer,
  tree_idx,
  index = NULL,
  X_row = NULL,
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

- pos_label:

  class (classifiers)

## Value

data.frame with `Feature` ("Leaf" in the last row), `Split`, `Value`,
`Direction`, `LeafValue`, `LeafLabel` and `NodeID`
