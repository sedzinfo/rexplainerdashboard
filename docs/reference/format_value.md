# Format a feature value

Formats one feature value as text, with the `na_fill` value shown as
"missing".

## Usage

``` r
format_value(v, na_fill = NULL)
```

## Arguments

- v:

  a feature value

- na_fill:

  value that stands for a missing value

## Value

character string

## Examples

``` r
rexplainerdashboard:::format_value(v = 3.14159265, na_fill = -999)
#> [1] "3.14159"
rexplainerdashboard:::format_value(v = -999, na_fill = -999)
#> [1] "missing"
```
