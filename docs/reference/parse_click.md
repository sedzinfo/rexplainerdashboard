# Parse a clicked point

Gets the feature and the row of a clicked point from its `customdata`.

## Usage

``` r
parse_click(customdata)
```

## Arguments

- customdata:

  `customdata` of the clicked point

## Value

list with `feature` and `index`; `index` is `NULL` for a bar

## Details

The dots of the SHAP summary hold "feature::index", the bars of the
importances only the feature.

## Examples

``` r
rexplainerdashboard:::parse_click(
  customdata = "Age::Palsson, Master. Gosta Leonard"
)
#> $feature
#> [1] "Age"
#> 
#> $index
#> [1] "Palsson, Master. Gosta Leonard"
#> 
rexplainerdashboard:::parse_click(customdata = "Age")
#> $feature
#> [1] "Age"
#> 
#> $index
#> NULL
#> 
```
