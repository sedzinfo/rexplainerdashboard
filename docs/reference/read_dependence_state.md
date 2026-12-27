# Read the selections of a dependence plot

Reads the marked row, the outliers and the categories of the SHAP or
interaction dependence plot of a tab.

## Usage

``` r
read_dependence_state(input)
```

## Arguments

- input:

  `input` of the tab module

## Value

named list

## Examples

``` r
rexplainerdashboard:::read_dependence_state(
  input = list("dependence-remove_outliers" = TRUE)
)
#> $index
#> NULL
#> 
#> $remove_outliers
#> [1] TRUE
#> 
#> $cats_topx
#> NULL
#> 
#> $cats_sort
#> NULL
#> 
```
