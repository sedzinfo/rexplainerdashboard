# Fold the rare levels

Keeps the most frequent levels of a category and folds the rest into
"other", with `NA` as "missing".

## Usage

``` r
fold_levels(x, n = 3)
```

## Arguments

- x:

  values of a category

- n:

  number of levels to keep

## Value

factor with at most `n` levels and "other" and "missing"

## Details

Dots of every color sit side by side in a scatter plot, and only the
first three colors of the palette stay distinguishable in every pair.

## Examples

``` r
rexplainerdashboard:::fold_levels(x = c("a", "a", "b", "c", "d", NA), n = 2)
#> [1] a       a       b       other   other   missing
#> Levels: a b other missing
```
