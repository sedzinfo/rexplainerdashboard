# Get a randomForest tree as a table

Gets one tree of a randomForest model in the form of
[`get_tree_table()`](get_tree_table.md).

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
explainer<-build_demo_explainer(type="classifier",model="randomForest")
rexplainerdashboard:::get_randomforest_tree_table(explainer=explainer,tree_idx=1)
#>    id                              feature   split op yes no missing  leaf
#> 1   1                           Sex_female     0.5 <=   2  3    <NA> FALSE
#> 2   2 No_of_siblings_plus_spouses_on_board     1.5 <=   4  5    <NA> FALSE
#> 3   3                                 Fare    48.2 <=   6  7    <NA> FALSE
#> 4   4 No_of_siblings_plus_spouses_on_board     0.5 <=   8  9    <NA> FALSE
#> 5   5                                  Age  -498.5 <=  10 11    <NA> FALSE
#> 6   6 No_of_siblings_plus_spouses_on_board     2.5 <=  12 13    <NA> FALSE
#> 7   7                       PassengerClass     1.5 <=  14 15    <NA> FALSE
#> 8   8                                 Fare 26.1438 <=  16 17    <NA> FALSE
#> 9   9                                  Age    11.5 <=  18 19    <NA> FALSE
#> 10 10                                 Fare    46.4 <=  20 21    <NA> FALSE
#> 11 11                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 12 12                                  Age      37 <=  22 23    <NA> FALSE
#> 13 13                       PassengerClass     2.5 <=  24 25    <NA> FALSE
#> 14 14                                 Fare 143.592 <=  26 27    <NA> FALSE
#> 15 15                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 16 16                                  Age    45.5 <=  28 29    <NA> FALSE
#> 17 17                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 18 18                                 Fare 20.2708 <=  30 31    <NA> FALSE
#> 19 19                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 20 20                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 21 21                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 22 22                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 23 23                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 24 24                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 25 25                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 26 26                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 27 27                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 28 28                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 29 29                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 30 30                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#> 31 31                                 <NA>    <NA> <=   0  0    <NA>  TRUE
#>    value label
#> 1     NA  <NA>
#> 2     NA  <NA>
#> 3     NA  <NA>
#> 4     NA  <NA>
#> 5     NA  <NA>
#> 6     NA  <NA>
#> 7     NA  <NA>
#> 8     NA  <NA>
#> 9     NA  <NA>
#> 10    NA  <NA>
#> 11     0     0
#> 12    NA  <NA>
#> 13    NA  <NA>
#> 14    NA  <NA>
#> 15     1     1
#> 16    NA  <NA>
#> 17     0     0
#> 18    NA  <NA>
#> 19     0     0
#> 20     1     1
#> 21     0     0
#> 22     1     1
#> 23     1     1
#> 24     1     1
#> 25     0     0
#> 26     1     1
#> 27     1     1
#> 28     0     0
#> 29     0     0
#> 30     0     0
#> 31     1     1
```
