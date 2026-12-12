# Get the features of the what-if inputs

Gets the features that get a visible what-if input, in their order.

## Usage

``` r
get_input_features(
  explainer,
  input_features = NULL,
  hide_features = NULL,
  sort_features = "shap"
)
```

## Arguments

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- input_features:

  features to show, in this order; `NULL` for all

- hide_features:

  features not to show

- sort_features:

  "shap" (the most important first) or "alphabet", when `input_features`
  is `NULL`

## Value

character vector of features

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
rexplainerdashboard:::get_input_features(explainer=explainer,hide_features="Fare",
                                         sort_features="alphabet")
#> [1] "Age"                                 
#> [2] "No_of_siblings_plus_spouses_on_board"
#> [3] "PassengerClass"                      
#> [4] "Sex"                                 
```
