# Check a split condition

Checks whether `value op split` holds.

## Usage

``` r
check_split(value, op, split)
```

## Arguments

- value:

  feature value

- op:

  "\<", "\<=" or "=="

- split:

  split value as text

## Value

`TRUE` or `FALSE`

## Details

"==" is the categorical split of lightgbm, with the categories of the
left branch written as "1\|\|4\|\|7".

## Examples

``` r
rexplainerdashboard:::check_split(value = 3, op = "<=", split = "3")
#> [1] TRUE
rexplainerdashboard:::check_split(value = 4, op = "==", split = "1||4||7")
#> [1] TRUE
```
