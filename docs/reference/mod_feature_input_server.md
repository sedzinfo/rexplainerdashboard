# Run the what-if inputs server

Runs the what-if editor and returns the edited row in the encoded
columns of the model.

## Usage

``` r
mod_feature_input_server(id, explainer, load_from = NULL)
```

## Arguments

- id:

  module id

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- load_from:

  reactive of a row name whose values fill the inputs when it changes,
  or `NULL`

## Value

reactive of a data frame with one row of encoded features

## Details

The row has the one-hot columns again, ready to pass as `X_row` to the
methods of the explainer, such as `get_contrib_df()`, `compute_pdp_df()`
and `get_prediction_result_df()`. `load_from` mirrors the
`IndexConnector` of the Python what-if tab.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_feature_input_server,
  args = list(explainer = explainer),
  expr = {
    session$setInputs(
      feat_Age = 30,
      feat_PassengerClass = 1,
      feat_Fare = 50,
      feat_Sex = "female",
      feat_No_of_siblings_plus_spouses_on_board = 0
    )
    session$returned()
  }
)
```
