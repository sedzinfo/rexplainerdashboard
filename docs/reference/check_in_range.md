# Check values against a range

Checks which values lie between a lowest and a highest value, both
included.

## Usage

``` r
check_in_range(x, lo = NULL, hi = NULL)
```

## Arguments

- x:

  numeric vector

- lo:

  lowest value; `NULL` for no lower end

- hi:

  highest value; `NULL` for no upper end

## Value

logical vector; `FALSE` for missing values

## Examples

``` r
rexplainerdashboard:::check_in_range(x = c(1, 5, NA, 9), lo = 2, hi = 9)
#> [1] FALSE  TRUE FALSE  TRUE
```
