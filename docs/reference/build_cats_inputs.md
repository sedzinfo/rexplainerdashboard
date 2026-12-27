# Build the inputs of the categories

Builds the inputs of the number and the order of the categories of a
feature.

## Usage

``` r
build_cats_inputs(ns, topx = 10, sort = "freq")
```

## Arguments

- ns:

  namespace function of the module

- topx:

  number of categories to start with

- sort:

  order to start with: "freq", "alphabet" or "shap"

## Value

a [`shiny::fluidRow()`](https://rdrr.io/pkg/shiny/man/fluidPage.html)

## Examples

``` r
rexplainerdashboard:::build_cats_inputs(
  ns = shiny::NS("dependence"),
  topx = 10,
  sort = "freq"
)
#> <div class="row">
#>   <div class="col-sm-6">
#>     <div class="form-group shiny-input-container">
#>       <label class="control-label" id="dependence-cats_topx-label" for="dependence-cats_topx">Categories:</label>
#>       <input id="dependence-cats_topx" type="number" class="shiny-input-number form-control" value="10" data-update-on="change" min="1"/>
#>     </div>
#>   </div>
#>   <div class="col-sm-6">
#>     <div class="form-group shiny-input-container">
#>       <label class="control-label" id="dependence-cats_sort-label" for="dependence-cats_sort">Sort categories:</label>
#>       <div>
#>         <select id="dependence-cats_sort" class="shiny-input-select"><option value="freq" selected>most frequent first</option>
#> <option value="alphabet">alphabetical</option>
#> <option value="shap">largest SHAP first</option></select>
#>         <script type="application/json" data-for="dependence-cats_sort" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
#>       </div>
#>     </div>
#>   </div>
#> </div>
```
