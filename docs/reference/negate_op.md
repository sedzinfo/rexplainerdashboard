# Negate a comparison

Gives the comparison that holds when `op` does not.

## Usage

``` r
negate_op(op)
```

## Arguments

- op:

  "\<", "\<=" or "=="

## Value

"\>=", "\>" or "!="

## Examples

``` r
rexplainerdashboard:::negate_op(op = "<=")
#> [1] ">"
```
