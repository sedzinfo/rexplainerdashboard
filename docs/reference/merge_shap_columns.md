# Add up the SHAP values of each group

Adds up the SHAP columns of each one-hot group into one column.

## Usage

``` r
merge_shap_columns(S, cats)
```

## Arguments

- S:

  matrix or data frame of SHAP values of the encoded columns

- cats:

  named list of one-hot groups

## Value

data frame with one column per feature

## Details

SHAP values are additive, so the value of a group is the sum of its
columns.

## Examples

``` r
S <- data.frame(
  Age = c(0.1, -0.2),
  Sex_female = c(0.3, -0.1),
  Sex_male = c(0.2, -0.1)
)
rexplainerdashboard:::merge_shap_columns(
  S = S,
  cats = list(Sex = c("Sex_female", "Sex_male"))
)
#>    Age  Sex
#> 1  0.1  0.5
#> 2 -0.2 -0.2
```
