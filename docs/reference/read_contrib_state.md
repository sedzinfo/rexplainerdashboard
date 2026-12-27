# Read the selections of the contributions plot

Reads the number of features, the order and the bars of the
contributions plot of a tab.

## Usage

``` r
read_contrib_state(input)
```

## Arguments

- input:

  `input` of the tab module

## Value

named list

## Examples

``` r
rexplainerdashboard:::read_contrib_state(
  input = list("contrib_graph-depth" = 5)
)
#> $depth
#> [1] 5
#> 
#> $sort
#> NULL
#> 
#> $orientation
#> NULL
#> 
```
