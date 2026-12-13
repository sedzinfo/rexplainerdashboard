# Read the row to mark

Reads the value of a dropdown of rows: `NULL` when it is empty.

## Usage

``` r
read_mark_row(value)
```

## Arguments

- value:

  value of the input

## Value

row name, or `NULL`

## Examples

``` r
rexplainerdashboard:::read_mark_row(value = "")
#> NULL
```
