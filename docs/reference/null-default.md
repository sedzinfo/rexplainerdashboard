# Use a default for NULL

Returns `a`, or `b` when `a` is `NULL`.

## Usage

``` r
a %||% b
```

## Arguments

- a:

  a value or `NULL`

- b:

  the value to use when `a` is `NULL`

## Value

`a`, or `b` when `a` is `NULL`

## Details

Base R has this operator only from R 4.4 on; this package supports R 4.1
and later.

## Examples

``` r
rexplainerdashboard:::`%||%`(a = NULL, b = "default")
#> [1] "default"
rexplainerdashboard:::`%||%`(a = "given", b = "default")
#> [1] "given"
```
