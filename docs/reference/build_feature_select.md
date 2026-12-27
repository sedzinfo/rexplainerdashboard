# Build a feature dropdown

Builds a dropdown of the features, the most important first.

## Usage

``` r
build_feature_select(
  input_id,
  explainer,
  label = "Feature:",
  none = FALSE,
  selected = NULL
)
```

## Arguments

- input_id:

  id of the input

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- label:

  label of the dropdown

- none:

  put "None" first

- selected:

  the feature selected at the start; `NULL` for the first

## Value

a shiny tag

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
rexplainerdashboard:::build_feature_select(
  input_id = "col",
  explainer = explainer,
  none = TRUE
)
#> <div class="form-group shiny-input-container">
#>   <label class="control-label" id="col-label" for="col">Feature:</label>
#>   <div>
#>     <select id="col" class="shiny-input-select"><option value="None" selected>None</option>
#> <option value="Sex">Sex</option>
#> <option value="PassengerClass">PassengerClass</option>
#> <option value="No_of_siblings_plus_spouses_on_board">No_of_siblings_plus_spouses_on_board</option>
#> <option value="Fare">Fare</option>
#> <option value="Age">Age</option></select>
#>     <script type="application/json" data-for="col" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
#>   </div>
#> </div>
```
