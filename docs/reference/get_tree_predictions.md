# Per-tree (forests) or cumulative-after-N-rounds (boosters) predictions for one observation: the data of the "individual trees" bar chart

Per-tree (forests) or cumulative-after-N-rounds (boosters) predictions
for one observation: the data of the "individual trees" bar chart

## Usage

``` r
get_tree_predictions(explainer, index = NULL, X_row = NULL, pos_label = NULL)
```

## Arguments

- explainer:

  a ClassifierExplainer or RegressionExplainer of a tree model

- index:

  stored row index, or supply `X_row` directly

- X_row:

  a 1-row data.frame of encoded columns

- pos_label:

  class (classifiers); predictions are probabilities of this class

## Value

data.frame with `tree` and `prediction`
