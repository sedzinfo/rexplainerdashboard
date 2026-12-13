# Compute the range of a slider

Computes the ends of a range slider: the lowest and the highest value,
rounded outward to two decimals, so the slider at its ends keeps every
row.

## Usage

``` r
compute_slider_range(x)
```

## Arguments

- x:

  numeric vector

## Value

two numbers

## Examples

``` r
rexplainerdashboard:::compute_slider_range(x = c(3.14159, 512.3291, NA))
#> [1]   3.14 512.33
```
