# Merge the interaction values of each group

Adds up the SHAP interaction values of each one-hot group into one
feature, in both directions.

## Usage

``` r
merge_interaction_columns(A, cats)
```

## Arguments

- A:

  array of SHAP interaction values: rows by columns by columns

- cats:

  named list of one-hot groups

## Value

array of rows by features by features

## Examples

``` r
cols <- c("Age", "Sex_female", "Sex_male")
A <- array(1, dim = c(2, 3, 3), dimnames = list(NULL, cols, cols))
M <- rexplainerdashboard:::merge_interaction_columns(
  A = A,
  cats = list(Sex = c("Sex_female", "Sex_male"))
)
M[1, , ]
#>     Age Sex
#> Age   1   2
#> Sex   2   4
```
