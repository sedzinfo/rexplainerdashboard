# Read a number

Reads one number, such as the value of a numeric input, or gives the
default when the value is missing, empty or not a number.

## Usage

``` r
read_number(value, default)
```

## Arguments

- value:

  value to read

- default:

  value when `value` is not one number

## Value

a number

## Examples

``` r
rexplainerdashboard:::read_number(value = 5, default = 10)
#> [1] 5
rexplainerdashboard:::read_number(value = NA, default = 10)
#> [1] 10
rexplainerdashboard:::read_number(value = NULL, default = 10)
#> [1] 10
```
