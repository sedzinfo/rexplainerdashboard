# Build a range slider

Builds a slider of a range that covers all the values of `x`, set to the
whole range.

## Usage

``` r
build_range_slider(input_id, label, x)
```

## Arguments

- input_id:

  id of the input

- label:

  label of the input

- x:

  numeric values

## Value

a shiny tag

## Examples

``` r
rexplainerdashboard:::build_range_slider(input_id="filter_y",label="Observed value:",
                                         x=c(1.234,5.678))
#> <div class="form-group shiny-input-container">
#>   <label class="control-label" id="filter_y-label" for="filter_y">Observed value:</label>
#>   <input class="js-range-slider" id="filter_y" data-skin="shiny" data-type="double" data-min="1.23" data-max="5.68" data-from="1.23" data-to="5.68" data-step="0.05" data-grid="true" data-grid-num="9.88888888888889" data-grid-snap="false" data-prettify-separator="," data-prettify-enabled="true" data-keyboard="true" data-drag-interval="true" data-data-type="number"/>
#> </div>
```
