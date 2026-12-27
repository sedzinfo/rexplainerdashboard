# Build a column of inputs

Builds column `i` of the what-if inputs.

## Usage

``` r
build_widget_column(widgets, i, per_col, n_cols)
```

## Arguments

- widgets:

  list of inputs

- i:

  number of the column

- per_col:

  number of inputs per column

- n_cols:

  number of columns

## Value

a [`shiny::column()`](https://rdrr.io/pkg/shiny/man/column.html)

## Examples

``` r
widgets <- list(
  shiny::numericInput(inputId = "a", label = "a", value = 1),
  shiny::numericInput(inputId = "b", label = "b", value = 2)
)
rexplainerdashboard:::build_widget_column(
  widgets = widgets,
  i = 1,
  per_col = 1,
  n_cols = 2
)
#> <div class="col-sm-6">
#>   <div class="form-group shiny-input-container">
#>     <label class="control-label" id="a-label" for="a">a</label>
#>     <input id="a" type="number" class="shiny-input-number form-control" value="1" data-update-on="change"/>
#>   </div>
#> </div>
```
