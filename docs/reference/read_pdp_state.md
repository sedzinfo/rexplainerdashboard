# Read the selections of the partial dependence plot

Reads the feature and the options of the partial dependence plot of a
tab.

## Usage

``` r
read_pdp_state(input)
```

## Arguments

- input:

  `input` of the tab module

## Value

named list

## Examples

``` r
rexplainerdashboard:::read_pdp_state(
  input = list("pdp-col" = "Age", "pdp-sample" = 100)
)
#> $pdp_col
#> [1] "Age"
#> 
#> $sample
#> [1] 100
#> 
#> $gridpoints
#> NULL
#> 
#> $n_ice
#> NULL
#> 
#> $drop_na
#> NULL
#> 
#> $pdp_sort
#> NULL
#> 
```
