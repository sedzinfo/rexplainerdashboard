# Decision-tree Shiny modules (xgboost, lightgbm, ranger and randomForest models)

Decision-tree Shiny modules (xgboost, lightgbm, ranger and randomForest
models)

## Usage

``` r
mod_tree_predictions_ui(id)

mod_tree_predictions_server(id, explainer, index, pos_label = NULL)

mod_decisionpath_table_ui(id)

mod_decisionpath_table_server(id, explainer, index, tree_idx, pos_label = NULL)

mod_decisionpath_graph_ui(id)

mod_decisionpath_graph_server(id, explainer, index, tree_idx, pos_label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of a tree-ensemble model

- index:

  reactive() of a stored index

- pos_label:

  reactive() of the positive class (classifiers), or NULL

- tree_idx:

  reactive() of the (1-based) tree index to show

## Functions

- `mod_tree_predictions_ui()`: UI: bar chart of every individual tree's
  prediction for one observation, click a bar to highlight that tree

- `mod_tree_predictions_server()`: server: returns a reactive
  highlighted tree index (1-based)

- `mod_decisionpath_table_ui()`: UI: decision-path table for one
  tree/observation

- `mod_decisionpath_table_server()`: server

- `mod_decisionpath_graph_ui()`: UI: interactive tree diagram
  (visNetwork approximation of Python's dtreeviz SVG - see package
  README)

- `mod_decisionpath_graph_server()`: server
