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
columns of the group 0.

## Examples

``` r
X<-get_titanic_survival()$X_test[1:2,c("Age","Sex_female","Sex_male")]
rexplainerdashboard:::set_feature_value(X=X,col="Sex",values=c("male","female"),
                                        cats=list(Sex=c("Sex_female","Sex_male")))
#>                                                     Age Sex_female Sex_male
#> Cumings, Mrs. John Bradley (Florence Briggs Thayer)  38          0        1
#> Futrelle, Mrs. Jacques Heath (Lily May Peel)         35          1        0
```
