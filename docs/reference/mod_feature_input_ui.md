# Build the what-if inputs UI

Builds the UI of the what-if editor: an input per feature and a control
to load the values of a row.

## Usage

``` r
mod_feature_input_ui(
  id,
  explainer,
  n_cols = 3,
  input_features = NULL,
  hide_features = NULL,
  sort_features = c("shap", "alphabet"),
  fill_row_first = TRUE,
  feature_input_ranges = NULL,
  round = 2
)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- n_cols:

  number of columns of inputs

- input_features:

  features to show, in this order; `NULL` for all

- hide_features:

  features not to show

- sort_features:

  order of the features when `input_features` is `NULL`: "shap" (the
  most important first) or "alphabet"

- fill_row_first:

  fill the inputs row by row, the most important on the top row; `FALSE`
  fills them column by column

- feature_input_ranges:

  named list: numeric feature -\> its lowest and highest value

- round:

  number of decimals of the ranges and of the step

## Value

a shiny tag list

## Details

The features not shown (`input_features`, `hide_features`) keep inputs
out of sight: the model needs every feature, so they take their values
from the loaded row. A number input gets its lowest and highest value
from the data, leaving out `na_fill`, or from `feature_input_ranges`,
with the range under it; whole numbers step by 1, others by `10^-round`.

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
ui<-bslib::page_fluid(mod_feature_input_ui(id="features",explainer=explainer,n_cols=3,
                                           hide_features="Fare",
                                           feature_input_ranges=list(Age=c(0,100))))
server<-function(input,output,session) {
  mod_feature_input_server(id="features",explainer=explainer)
}
if(interactive()) shiny::shinyApp(ui=ui,server=server)
```
