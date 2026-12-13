# Read an optional reactive

Reads the value of an optional reactive argument of a module.

## Usage

``` r
read_reactive(r)
```

## Arguments

- r:

  a reactive, or `NULL`

## Value

the value of `r`, or `NULL`

## Examples

``` r
rexplainerdashboard:::read_reactive(r = NULL)
#> NULL
shiny::isolate(rexplainerdashboard:::read_reactive(r = shiny::reactive(5)))
#> [1] 5
```
