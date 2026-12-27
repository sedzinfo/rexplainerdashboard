# Get a ranger tree as a table

Gets one tree of a ranger model in the form of
[`get_tree_table()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_tree_table.md).

## Usage

``` r
get_ranger_tree_table(explainer, tree_idx, pos_label = NULL)
```

## Arguments

- explainer:

  an explainer of a ranger model

- tree_idx:

  tree, from 1

- pos_label:

  class (classifiers)

## Value

data frame with one row per node

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "ranger")
rexplainerdashboard:::get_ranger_tree_table(
  explainer = explainer,
  tree_idx = 1
)
#>    id        feature   split op  yes   no missing  leaf      value   label
#> 1   0           Fare  10.825 <=    1    2    <NA> FALSE         NA    <NA>
#> 2   1       Sex_male     0.5 <=    3    4    <NA> FALSE         NA    <NA>
#> 3   2 PassengerClass     2.5 <=    5    6    <NA> FALSE         NA    <NA>
#> 4   3 PassengerClass     2.5 <=    7    8    <NA> FALSE         NA    <NA>
#> 5   4           Fare  9.8354 <=    9   10    <NA> FALSE         NA    <NA>
#> 6   5     Sex_female     0.5 <=   11   12    <NA> FALSE         NA    <NA>
#> 7   6           Fare  20.825 <=   13   14    <NA> FALSE         NA    <NA>
#> 8   7           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 0.88888889  0.8889
#> 9   8           Fare  8.0396 <=   15   16    <NA> FALSE         NA    <NA>
#> 10  9           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 0.12135922  0.1214
#> 11 10           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 0.00000000       0
#> 12 11           Fare 387.665 <=   17   18    <NA> FALSE         NA    <NA>
#> 13 12           Fare 149.035 <=   19   20    <NA> FALSE         NA    <NA>
#> 14 13     Sex_female     0.5 <=   21   22    <NA> FALSE         NA    <NA>
#> 15 14     Sex_female     0.5 <=   23   24    <NA> FALSE         NA    <NA>
#> 16 15           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 0.80000000     0.8
#> 17 16           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 0.20000000     0.2
#> 18 17           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 0.33802817   0.338
#> 19 18           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 1.00000000       1
#> 20 19           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 0.98305085  0.9831
#> 21 20           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 0.85714286  0.8571
#> 22 21           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 0.25000000    0.25
#> 23 22           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 0.66666667  0.6667
#> 24 23           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 0.09090909 0.09091
#> 25 24           <NA>    <NA> <= <NA> <NA>    <NA>  TRUE 0.03846154 0.03846
```
