# Describe the decision path of a row

Describes each split of the decision path of one row in one line of
text.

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

  an explainer of a tree model

- tree_idx:

  tree (forests) or boosting round (boosters), from 1

- index:

  row name; or give `X_row`

- X_row:

  data frame with one row of encoded features

- round:

  number of decimals

- pos_label:

  class (classifiers)

## Value

data frame with `Step` and `Description`

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
get_decisionpath_summary_df(
  explainer = explainer,
  tree_idx = 1,
  index = explainer$get_index(idx = 1)
)
#>   Step                                  Description
#> 1    1                           Sex_female = 0 < 1
#> 2    2                      Fare = 71.28 >= 15.2458
#> 3    3 No_of_siblings_plus_spouses_on_board = 1 < 3
#> 4    4                 Leaf: value added = -0.06879
```
