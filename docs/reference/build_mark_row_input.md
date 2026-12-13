# Build the input of a row to mark

Builds a dropdown of the row names, empty at the start, to mark one row
in a plot.

## Usage

``` r
build_mark_row_input(input_id, label = "Mark a row:")
```

## Arguments

- input_id:

  id of the input

- label:

  label of the dropdown

## Value

a shiny tag

## Details

The choices come from the server, with
[`fill_index_choices()`](https://sedzinfo.github.io/rexplainerdashboard/reference/fill_index_choices.md).
The cross clears it.

## Examples

``` r
rexplainerdashboard:::build_mark_row_input(input_id = "index")
#> <div class="form-group shiny-input-container">
#>   <label class="control-label" id="index-label" for="index">Mark a row:</label>
#>   <div>
#>     <select class="shiny-input-select form-control" id="index"></select>
#>     <script type="application/json" data-for="index">{"placeholder":"None","plugins":["remove_button","selectize-plugin-a11y"]}</script>
#>   </div>
#> </div>
```
