# Run the decision path server

Runs the table of the splits that one row meets in one tree.

## Usage

``` r
mod_decisionpath_table_server(id, explainer, index, tree_idx, pos_label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of a tree model

- index:

  reactive of a row name

- tree_idx:

  reactive of the tree, from 1

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

## Value

nothing useful; the module fills `output$table`

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
args <- list(
  explainer = explainer,
  index = shiny::reactive(explainer$get_index(idx = 3)),
  tree_idx = shiny::reactive(1)
)
shiny::testServer(app = mod_decisionpath_table_server, args = args, expr = {
  # the table, as HTML
  html <- output$table
})
```
