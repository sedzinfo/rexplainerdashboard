# Get the number of a booster tree

Gets the number of the tree of one round and class, from 0 as boosters
number them.

## Usage

``` r
get_booster_tree_id(tree_idx, pl, n_class, trees_per_round)
```

## Arguments

- tree_idx:

  boosting round, from 1

- pl:

  class number

- n_class:

  number of classes with their own trees

- trees_per_round:

  number of trees per round

## Value

tree number, from 0

## Details

Multiclass boosters grow one tree per class per round, times
`num_parallel_tree` for xgboost.

## Examples

``` r
rexplainerdashboard:::get_booster_tree_id(
  tree_idx = 2,
  pl = 3,
  n_class = 3,
  trees_per_round = 3
)
#> [1] 5
```
