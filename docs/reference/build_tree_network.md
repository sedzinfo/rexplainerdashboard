# Build a tree diagram

Builds the nodes and edges of one tree for visNetwork, with the path of
one row in orange.

## Usage

``` r
build_tree_network(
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

list with the data frames `nodes` and `edges`

## Details

The closest R counterpart of the dtreeviz picture of a tree in the
Python library: an approximation, not the same picture.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
net <- build_tree_network(
  explainer = explainer,
  tree_idx = 1,
  index = explainer$get_index(idx = 1)
)
graph <- visNetwork::visNetwork(nodes = net$nodes, edges = net$edges)
if (interactive()) graph
```
