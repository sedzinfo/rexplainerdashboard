# Compute color positions

Computes the position from 0 to 1 of each value on a color scale.

## Usage

``` r
compute_color_position(v, na_fill = NULL)
```

## Arguments

- v:

  feature values

- na_fill:

  value that stands for a missing value

## Value

numeric vector from 0 to 1, `NA` for missing values

## Details

Numbers are clipped to their 5th and 95th percentiles, so a few extreme
values do not wash out the rest; categories go by level. Missing values
and the `na_fill` value get `NA`.

## Examples

``` r
rexplainerdashboard:::compute_color_position(
  v = c(1, 5, 10, -999),
  na_fill = -999
)
#> [1] 0.0000000 0.4444444 1.0000000        NA
```
