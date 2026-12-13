# Format feature values

Formats feature values as text, with the `na_fill` value shown as
"missing".

## Usage

``` r
format_value_text(v, na_fill = NULL)
```

## Arguments

- v:

  feature values

- na_fill:

  value that stands for a missing value

## Value

character vector

## Examples

``` r
rexplainerdashboard:::format_value_text(v = c(22, -999), na_fill = -999)
#> [1] "22"      "missing"
```
