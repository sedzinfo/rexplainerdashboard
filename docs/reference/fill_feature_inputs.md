# Fill the what-if inputs

Puts the values of a stored row into the what-if inputs.

## Usage

``` r
fill_feature_inputs(session, explainer, index)
```

## Arguments

- session:

  shiny session of the what-if module

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- index:

  row name

## Value

`NULL`, invisibly

## Details

A missing category selects "NA".

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
shiny::testServer(
  app = mod_feature_input_server,
  args = list(explainer = explainer),
  expr = {
    rexplainerdashboard:::fill_feature_inputs(
      session = session,
      explainer = explainer,
      index = explainer$get_index(idx = 3)
    )
  }
)
#> Loading required package: shiny
```
