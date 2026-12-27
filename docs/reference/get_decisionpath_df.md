# Get the decision path of a row

Gets the split conditions that one row meets in one tree.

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

  an explainer of a tree model

- tree_idx:

  tree (forests) or boosting round (boosters), from 1

- index:

  row name; or give `X_row`

- X_row:

  data frame with one row of encoded features

- pos_label:

  class (classifiers)

## Value

data frame with `Feature` ("Leaf" in the last row), `Split`, `Value`,
`Direction`, `LeafValue`, `LeafLabel` and `NodeID`

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
get_decisionpath_df(
  explainer = explainer,
  tree_idx = 1,
  index = explainer$get_index(idx = 1)
)
#>                                Feature   Split   Value Direction   LeafValue LeafLabel NodeID
#> 1                           Sex_female       1  0.0000         <          NA      <NA>    0-0
#> 2                                 Fare 15.2458 71.2833        >=          NA      <NA>    0-1
#> 3 No_of_siblings_plus_spouses_on_board       3  1.0000         <          NA      <NA>    0-4
#> 4                                 Leaf    <NA>      NA      <NA> -0.06879101  -0.06879    0-9
```
