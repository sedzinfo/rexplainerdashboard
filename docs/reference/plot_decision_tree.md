# Plot a decision tree

Plots one tree as an interactive network, with the path of one row in
orange.

## Usage

``` r
plot_decision_tree(
  explainer,
  tree_idx,
  index = NULL,
  X_row = NULL,
  pos_label = NULL,
  height = "500px"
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

- height:

  height of the diagram, as CSS

## Value

a visNetwork htmlwidget

## Details

The diagram of the trees tab and of the HTML report.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
graph <- plot_decision_tree(
  explainer = explainer,
  tree_idx = 1,
  index = explainer$get_index(idx = 1)
)
if (interactive()) graph
```
