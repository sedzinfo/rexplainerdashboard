# Read the selections of a summary plot

Reads the summary type, the number of features and the marked row of the
SHAP or interaction summary of a tab.

## Usage

``` r
read_summary_state(input)
```

## Arguments

- input:

  `input` of the tab module

## Value

named list

## Examples

``` r
rexplainerdashboard:::read_summary_state(
  input = list("summary-summary_type" = "detailed")
)
#> $summary_type
#> [1] "detailed"
#> 
#> $depth
#> NULL
#> 
#> $summary_index
#> NULL
#> 
```
