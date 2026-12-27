# Get the predictions of the trees

Gets the prediction of each tree for one row: per tree of a forest, or
after each round of a booster.

## Usage

``` r
get_tree_predictions(explainer, index = NULL, X_row = NULL, pos_label = NULL)
```

## Arguments

- explainer:

  an explainer of a tree model

- index:

  row name; or give `X_row`

- X_row:

  data frame with one row of encoded features

- pos_label:

  class (classifiers): the predictions are probabilities of this class

## Value

data frame with the columns `tree` and `prediction`

## Details

These are the data of the bar chart of the individual trees.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "ranger")
tree_df <- get_tree_predictions(
  explainer = explainer,
  index = explainer$get_index(idx = 1)
)
head(tree_df)
#>   tree prediction
#> 1    1  0.3380282
#> 2    2  0.9433962
#> 3    3  0.8076923
#> 4    4  0.8000000
#> 5    5  1.0000000
#> 6    6  0.2991071
```
