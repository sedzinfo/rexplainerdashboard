# Get one tree as a table

Gets one tree of the ensemble as a table of nodes.

## Usage

``` r
get_tree_table(explainer, tree_idx, pos_label = NULL)
```

## Arguments

- explainer:

  an explainer of an xgboost, lightgbm, ranger or randomForest model

- tree_idx:

  tree (forests) or boosting round (boosters), from 1

- pos_label:

  class (classifiers); multiclass boosters have one tree per class and
  round

## Value

data frame with one row per node

## Details

The common form behind the decision paths and tree diagrams of all four
backends: one row per node with `id`, `feature`, `split`, `op` ("\<",
"\<=" or "=="), `yes` (the child when `value op split` holds), `no`,
`missing` (the child for a missing value), `leaf`, `value` (the
prediction of a leaf; classifiers: for `pos_label`) and `label` (the
text of a leaf). The first row is the root.

## Examples

``` r
explainer<-build_demo_explainer(type="classifier",model="xgboost")
get_tree_table(explainer=explainer,tree_idx=1)
#>      id                              feature   split op  yes   no missing  leaf
#> 1   0-0                           Sex_female       1  <  0-1  0-2     0-2 FALSE
#> 2   0-1                                 Fare 15.2458  <  0-3  0-4     0-4 FALSE
#> 3   0-2                       PassengerClass       3  <  0-5  0-6     0-6 FALSE
#> 4   0-3                                 Fare   7.925  <  0-7  0-8     0-8 FALSE
#> 5   0-4 No_of_siblings_plus_spouses_on_board       3  <  0-9 0-10    0-10 FALSE
#> 6   0-5                                 <NA>    <NA>  < <NA> <NA>    <NA>  TRUE
#> 7   0-6                                 Fare   23.45  < 0-11 0-12    0-12 FALSE
#> 8   0-7                                 <NA>    <NA>  < <NA> <NA>    <NA>  TRUE
#> 9   0-8                                 <NA>    <NA>  < <NA> <NA>    <NA>  TRUE
#> 10  0-9                                 <NA>    <NA>  < <NA> <NA>    <NA>  TRUE
#> 11 0-10                                 <NA>    <NA>  < <NA> <NA>    <NA>  TRUE
#> 12 0-11                                 <NA>    <NA>  < <NA> <NA>    <NA>  TRUE
#> 13 0-12                                 <NA>    <NA>  < <NA> <NA>    <NA>  TRUE
#>          value    label
#> 1           NA     <NA>
#> 2           NA     <NA>
#> 3           NA     <NA>
#> 4           NA     <NA>
#> 5           NA     <NA>
#> 6   0.66651237   0.6665
#> 7           NA     <NA>
#> 8  -0.36134717  -0.3613
#> 9  -0.27184659  -0.2718
#> 10 -0.06879101 -0.06879
#> 11 -0.39379722  -0.3938
#> 12  0.25163832   0.2516
#> 13 -0.41528532  -0.4153
```
