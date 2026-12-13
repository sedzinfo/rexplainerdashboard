# Build rows of inputs

Builds the what-if inputs row by row, `n_cols` inputs per row.

## Usage

``` r
build_widget_rows(widgets, n_cols)
```

## Arguments

- widgets:

  list of inputs

- n_cols:

  number of inputs per row

## Value

a shiny tag list of
[`shiny::fluidRow()`](https://rdrr.io/pkg/shiny/man/fluidPage.html)

## Examples

``` r
widgets <- list(
  shiny::numericInput(inputId = "a", label = "a", value = 1),
  shiny::numericInput(inputId = "b", label = "b", value = 2),
  shiny::numericInput(inputId = "c", label = "c", value = 3)
)
rexplainerdashboard:::build_widget_rows(widgets = widgets, n_cols = 2)
#> <div class="row">
#>   <div class="col-sm-6">
#>     <div class="form-group shiny-input-container">
#>       <label class="control-label" id="a-label" for="a">a</label>
#>       <input id="a" type="number" class="shiny-input-number form-control" value="1" data-update-on="change"/>
#>     </div>
#>   </div>
#>   <div class="col-sm-6">
#>     <div class="form-group shiny-input-container">
#>       <label class="control-label" id="b-label" for="b">b</label>
#>       <input id="b" type="number" class="shiny-input-number form-control" value="2" data-update-on="change"/>
#>     </div>
#>   </div>
#> </div>
#> <div class="row">
#>   <div class="col-sm-6">
#>     <div class="form-group shiny-input-container">
#>       <label class="control-label" id="c-label" for="c">c</label>
#>       <input id="c" type="number" class="shiny-input-number form-control" value="3" data-update-on="change"/>
#>     </div>
#>   </div>
#> </div>
```
