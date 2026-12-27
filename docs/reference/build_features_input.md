# Build the number of features input

Builds the "Number of features" input of several plots.

## Usage

``` r
build_features_input(input_id, explainer, label = "Number of features:")
```

## Arguments

- input_id:

  id of the input

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- label:

  label of the input

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
rexplainerdashboard:::build_features_input(
  input_id = "depth",
  explainer = explainer
)
#> <div class="form-group shiny-input-container">
#>   <label class="control-label" id="depth-label" for="depth">Number of features:</label>
#>   <input id="depth" type="number" class="shiny-input-number form-control" value="5" data-update-on="change" min="1" max="5"/>
#> </div>
```
