# Compute an association score

Computes how much of the spread of the SHAP values `sv` goes with the
values of another feature `v`.

## Usage

``` r
compute_association_score(v, sv, na_fill = NULL)
```

## Arguments

- v:

  values of the other feature

- sv:

  SHAP values of one feature

- na_fill:

  value that stands for a missing value in `v`

## Value

number from 0 to 1

## Details

The score is the absolute correlation for numbers and eta squared for
categories: a cheap stand-in for SHAP interaction values.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
sv <- explainer$get_shap_values_df_cats()$Age
rexplainerdashboard:::compute_association_score(
  v = explainer$X_cats$Sex,
  sv = sv
)
#> [1] 0.002115177
```
