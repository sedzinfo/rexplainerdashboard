# Build the input of the order of the categories

Builds the dropdown of the order of the categories of a feature.

## Usage

``` r
build_cats_sort_input(input_id, selected = "freq", shap = TRUE)
```

## Arguments

- input_id:

  id of the input

- selected:

  order to start with: "freq", "alphabet" or "shap"

- shap:

  offer the order by mean absolute SHAP value

## Value

a shiny tag

## Examples

``` r
rexplainerdashboard:::build_cats_sort_input(
  input_id = "cats_sort",
  selected = "alphabet"
)
#> <div class="form-group shiny-input-container">
#>   <label class="control-label" id="cats_sort-label" for="cats_sort">Sort categories:</label>
#>   <div>
#>     <select id="cats_sort" class="shiny-input-select"><option value="freq">most frequent first</option>
#> <option value="alphabet" selected>alphabetical</option>
#> <option value="shap">largest SHAP first</option></select>
#>     <script type="application/json" data-for="cats_sort" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
#>   </div>
#> </div>
```
