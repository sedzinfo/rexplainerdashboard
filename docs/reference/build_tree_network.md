# Full tree structure plus the path one observation takes, as visNetwork `nodes`/`edges` data.frames

The closest R equivalent of Python's dtreeviz single-tree SVG (an
approximation, not a faithful visual match; see the package README).

## Usage

``` r
build_tree_network(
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
