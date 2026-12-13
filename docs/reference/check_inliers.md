# Check which values are not outliers

Checks which values lie within 1.5 times the interquartile range of the
quartiles.

## Usage

``` r
check_inliers(x, na_fill = NULL)
```

## Arguments

- x:

  numeric vector

- na_fill:

  value that stands for a missing value

## Value

logical vector, `TRUE` for the values to keep

## Details

The quartiles leave out the missing values and the `na_fill` value.
Those values are kept (`TRUE`): the plots show them as missing.

## Examples

``` r
rexplainerdashboard:::check_inliers(x = c(1:10, 100, -999), na_fill = -999)
#>  [1]  TRUE  TRUE  TRUE  TRUE  TRUE  TRUE  TRUE  TRUE  TRUE  TRUE FALSE  TRUE
```
