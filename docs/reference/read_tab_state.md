# Read the state of a tab

Reads the selections of a tab from the reactive that its server returns.

## Usage

``` r
read_tab_state(state)
```

## Arguments

- state:

  the value that the server of the tab returned

## Value

named list; empty when the server returned no reactive, or when the
reactive fails

## Examples

``` r
rexplainerdashboard:::read_tab_state(state = NULL)
#> list()
shiny::isolate(rexplainerdashboard:::read_tab_state(
  state = shiny::reactive(list(depth = 5))
))
#> $depth
#> [1] 5
#> 
```
