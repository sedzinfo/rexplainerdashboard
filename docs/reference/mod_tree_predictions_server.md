# Run the tree predictions server

Runs the bar chart of the prediction of every tree for one row; a click
on a bar picks that tree.

## Usage

``` r
mod_tree_predictions_server(id, explainer, index, pos_label = NULL)
```

## Arguments

- id:

  module id

- explainer:

  an explainer of a tree model

- index:

  reactive of a row name

- pos_label:

  reactive of the positive class (classifiers), or `NULL`

## Value

reactive of the picked tree, from 1

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
args <- list(
  explainer = explainer,
  index = shiny::reactive(explainer$get_index(idx = 3))
)
shiny::testServer(app = mod_tree_predictions_server, args = args, expr = {
  # the plot, as plotly JSON
  json <- output$plot
  session$returned()
})
```
