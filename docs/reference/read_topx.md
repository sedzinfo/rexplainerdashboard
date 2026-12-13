# Read a number of categories

Reads the value of a "Categories" input: `NULL` (all categories) when it
is empty or less than 1.

## Usage

``` r
read_topx(value)
```

## Arguments

- value:

  value of the input

## Value

whole number, or `NULL`

## Examples

``` r
rexplainerdashboard:::read_topx(value = NA)
#> NULL
```
