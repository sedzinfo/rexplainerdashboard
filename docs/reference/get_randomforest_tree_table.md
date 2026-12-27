# Get a randomForest tree as a table

Gets one tree of a randomForest model in the form of
[`get_tree_table()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_tree_table.md).

## Usage

``` r
get_randomforest_tree_table(explainer, tree_idx, pos_label = NULL)
```

## Arguments

- explainer:

  an explainer of a randomForest model

- tree_idx:

  tree, from 1

- pos_label:

  class (classifiers)

## Value

data frame with one row per node

## Details

A classification tree votes for one class: the value of a leaf is 1 for
`pos_label` and 0 otherwise.

## Examples

``` r
explainer <- build_demo_explainer(
  type = "classifier",
  model = "randomForest"
)
rexplainerdashboard:::get_randomforest_tree_table(
  explainer = explainer,
  tree_idx = 1
)
#>    id                              feature   split op yes no missing  leaf value label
#> 1   1                           Sex_female     0.5 <=   2  3    <NA> FALSE    NA  <NA>
#> 2   2 No_of_siblings_plus_spouses_on_board     1.5 <=   4  5    <NA> FALSE    NA  <NA>
#> 3   3                                 Fare    48.2 <=   6  7    <NA> FALSE    NA  <NA>
#> 4   4 No_of_siblings_plus_spouses_on_board     0.5 <=   8  9    <NA> FALSE    NA  <NA>
#> 5   5                                  Age  -498.5 <=  10 11    <NA> FALSE    NA  <NA>
#> 6   6 No_of_siblings_plus_spouses_on_board     2.5 <=  12 13    <NA> FALSE    NA  <NA>
#> 7   7                       PassengerClass     1.5 <=  14 15    <NA> FALSE    NA  <NA>
#> 8   8                                 Fare 26.1438 <=  16 17    <NA> FALSE    NA  <NA>
#> 9   9                                  Age    11.5 <=  18 19    <NA> FALSE    NA  <NA>
#> 10 10                                 Fare    46.4 <=  20 21    <NA> FALSE    NA  <NA>
#> 11 11                                 <NA>    <NA> <=   0  0    <NA>  TRUE     0     0
#> 12 12                                  Age      37 <=  22 23    <NA> FALSE    NA  <NA>
#> 13 13                       PassengerClass     2.5 <=  24 25    <NA> FALSE    NA  <NA>
#> 14 14                                 Fare 143.592 <=  26 27    <NA> FALSE    NA  <NA>
#> 15 15                                 <NA>    <NA> <=   0  0    <NA>  TRUE     1     1
#> 16 16                                  Age    45.5 <=  28 29    <NA> FALSE    NA  <NA>
#> 17 17                                 <NA>    <NA> <=   0  0    <NA>  TRUE     0     0
#> 18 18                                 Fare 20.2708 <=  30 31    <NA> FALSE    NA  <NA>
#> 19 19                                 <NA>    <NA> <=   0  0    <NA>  TRUE     0     0
#> 20 20                                 <NA>    <NA> <=   0  0    <NA>  TRUE     1     1
#> 21 21                                 <NA>    <NA> <=   0  0    <NA>  TRUE     0     0
#> 22 22                                 <NA>    <NA> <=   0  0    <NA>  TRUE     1     1
#> 23 23                                 <NA>    <NA> <=   0  0    <NA>  TRUE     1     1
#> 24 24                                 <NA>    <NA> <=   0  0    <NA>  TRUE     1     1
#> 25 25                                 <NA>    <NA> <=   0  0    <NA>  TRUE     0     0
#> 26 26                                 <NA>    <NA> <=   0  0    <NA>  TRUE     1     1
#> 27 27                                 <NA>    <NA> <=   0  0    <NA>  TRUE     1     1
#> 28 28                                 <NA>    <NA> <=   0  0    <NA>  TRUE     0     0
#> 29 29                                 <NA>    <NA> <=   0  0    <NA>  TRUE     0     0
#> 30 30                                 <NA>    <NA> <=   0  0    <NA>  TRUE     0     0
#> 31 31                                 <NA>    <NA> <=   0  0    <NA>  TRUE     1     1
```
