# Generate a color scale

Generates a plotly color scale from a ramp of colors, evenly spaced from
0 to 1.

## Usage

``` r
generate_ramp_scale(colors)
```

## Arguments

- colors:

  colors from low to high

## Value

list of position and color pairs

## Examples

``` r
rexplainerdashboard:::generate_ramp_scale(colors = c("#f2f7fe", "#338ced"))
#> [[1]]
#> [[1]][[1]]
#> [1] 0
#> 
#> [[1]][[2]]
#> [1] "#f2f7fe"
#> 
#> 
#> [[2]]
#> [[2]][[1]]
#> [1] 1
#> 
#> [[2]][[2]]
#> [1] "#338ced"
#> 
#> 
```
