# Set the value of a feature

Sets feature `col` of every row of `X` to `values`, one value per row.

## Usage

``` r
set_feature_value(X, col, values, cats)
```

## Arguments

- X:

  data frame of encoded features

- col:

  feature name, or the name of a one-hot group

- values:

  new values, or levels of the group

- cats:

  named list of one-hot groups

## Value

`X` with the new values

## Details

For a one-hot group the column of the level becomes 1 and the other
columns of the group 0. Any other column keeps its type: a factor keeps
its levels, so the model sees the coding it was fitted on, and a logical
or character column stays so.

## Examples

``` r
X <- get_titanic_survival()$X_test[1:2, c("Age", "Sex_female", "Sex_male")]
rexplainerdashboard:::set_feature_value(
  X = X, col = "Sex", values = c("male", "female"),
  cats = list(Sex = c("Sex_female", "Sex_male"))
)
#>                                                     Age Sex_female Sex_male
#> Cumings, Mrs. John Bradley (Florence Briggs Thayer)  38          0        1
#> Futrelle, Mrs. Jacques Heath (Lily May Peel)         35          1        0
X <- data.frame(Sex = factor(c("female", "male")), Alone = c(TRUE, FALSE))
str(rexplainerdashboard:::set_feature_value(
  X = X,
  col = "Sex",
  values = "male",
  cats = list()
))
#> 'data.frame':    2 obs. of  2 variables:
#>  $ Sex  : Factor w/ 2 levels "female","male": 2 2
#>  $ Alone: logi  TRUE FALSE
```
