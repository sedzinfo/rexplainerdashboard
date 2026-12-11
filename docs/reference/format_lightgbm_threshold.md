# Format lightgbm thresholds

Formats the thresholds of lightgbm splits as text.

## Usage

``` r
format_lightgbm_threshold(threshold, decision_type)
```

## Arguments

- threshold:

  thresholds of the splits

- decision_type:

  "\<=" or "==" for each split

## Value

character vector

## Details

The numbers of "\<=" splits get 6 digits, so the 1e-35 of a 0/1 column
does not show as 1.00000001800251e-35; "==" splits keep their lists of
categories such as "1\|\|4".

## Examples

``` r
rexplainerdashboard:::format_lightgbm_threshold(threshold=c("1.00000001800251e-35","1||4"),
                                                decision_type=c("<=","=="))
#> [1] "1e-35" "1||4" 
```
