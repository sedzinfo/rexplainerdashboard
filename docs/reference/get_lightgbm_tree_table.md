# Get a lightgbm tree as a table

Gets one tree of a lightgbm model in the form of
[`get_tree_table()`](get_tree_table.md).

## Usage

``` r
get_lightgbm_tree_table(explainer, tree_idx, pos_label = NULL)
```

## Arguments

- explainer:

  an explainer of a lightgbm model

- tree_idx:

  boosting round, from 1

- pos_label:

  class (multiclass models)

## Value

data frame with one row per node

## Examples

``` r
explainer<-build_demo_explainer(type="classifier",model="lightgbm")
rexplainerdashboard:::get_lightgbm_tree_table(explainer=explainer,tree_idx=1)
#>    id                              feature   split   op  yes   no missing  leaf
#> 1  S0                           Sex_female   1e-35   <=   S3   S1      S3 FALSE
#> 2  S3                                 Fare 15.1479   <=   L0   S5      L0 FALSE
#> 3  L0                                 <NA>    <NA> <NA> <NA> <NA>    <NA>  TRUE
#> 4  S5 No_of_siblings_plus_spouses_on_board     2.5   <=   S6   L6      S6 FALSE
#> 5  S6                                  Age     9.5   <=   L4   L7      L4 FALSE
#> 6  L4                                 <NA>    <NA> <NA> <NA> <NA>    <NA>  TRUE
#> 7  L7                                 <NA>    <NA> <NA> <NA> <NA>    <NA>  TRUE
#> 8  L6                                 <NA>    <NA> <NA> <NA> <NA>    <NA>  TRUE
#> 9  S1                       PassengerClass     2.5   <=   L1   S2      L1 FALSE
#> 10 L1                                 <NA>    <NA> <NA> <NA> <NA>    <NA>  TRUE
#> 11 S2                                 Fare  23.725   <=   S4   L3      S4 FALSE
#> 12 S4                                  Age    16.5   <=   L2   L5      L2 FALSE
#> 13 L2                                 <NA>    <NA> <NA> <NA> <NA>    <NA>  TRUE
#> 14 L5                                 <NA>    <NA> <NA> <NA> <NA>    <NA>  TRUE
#> 15 L3                                 <NA>    <NA> <NA> <NA> <NA>    <NA>  TRUE
#>          value   label
#> 1           NA    <NA>
#> 2           NA    <NA>
#> 3  -0.77901332  -0.779
#> 4           NA    <NA>
#> 5           NA    <NA>
#> 6  -0.24750084 -0.2475
#> 7  -0.61280522 -0.6128
#> 8  -0.94152613 -0.9415
#> 9           NA    <NA>
#> 10  0.23683232  0.2368
#> 11          NA    <NA>
#> 12          NA    <NA>
#> 13  0.01749063 0.01749
#> 14 -0.44264960 -0.4426
#> 15 -0.94152613 -0.9415
```
