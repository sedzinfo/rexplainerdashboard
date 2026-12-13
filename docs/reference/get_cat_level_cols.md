# Get the column of each level

Maps each level of a categorical group to its one-hot column.

## Usage

``` r
get_cat_level_cols(cats, group)
```

## Arguments

- cats:

  named list of one-hot groups

- group:

  name of one group

## Value

named character vector: level -\> column

## Details

The level is the column name without the prefix `<group>_` (`Sex_male`
gives `male`); a column without that prefix keeps its full name.
[`merge_categoricals()`](https://sedzinfo.github.io/rexplainerdashboard/reference/merge_categoricals.md),
the PDP grid and the what-if editor all map levels to columns with this
function.

## Examples

``` r
rexplainerdashboard:::get_cat_level_cols(cats = titanic_cats, group = "Sex")
#>       female         male          nan 
#> "Sex_female"   "Sex_male"    "Sex_nan" 
```
