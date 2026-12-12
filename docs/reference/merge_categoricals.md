# Merge one-hot columns into factors

Merges the one-hot columns of each group into one factor column.

## Usage

``` r
merge_categoricals(X, cats, notencoded = NULL)
```

## Arguments

- X:

  data frame of encoded features

- cats:

  named list of one-hot groups

- notencoded:

  named list: group -\> level of the rows with none of its columns set

## Value

`X` with one factor column per group instead of its one-hot columns

## Details

A row with none of the columns of a group set gets the level of the
group in `notencoded`, or `NA`.

## Examples

``` r
X<-get_titanic_survival()$X_test[1:3,]
rexplainerdashboard:::merge_categoricals(X=X,cats=titanic_cats)
#>                                                        Fare Age PassengerClass
#> Cumings, Mrs. John Bradley (Florence Briggs Thayer) 71.2833  38              1
#> Futrelle, Mrs. Jacques Heath (Lily May Peel)        53.1000  35              1
#> Palsson, Master. Gosta Leonard                      21.0750   2              3
#>                                                     No_of_siblings_plus_spouses_on_board
#> Cumings, Mrs. John Bradley (Florence Briggs Thayer)                                    1
#> Futrelle, Mrs. Jacques Heath (Lily May Peel)                                           1
#> Palsson, Master. Gosta Leonard                                                         3
#>                                                     No_of_parents_plus_children_on_board
#> Cumings, Mrs. John Bradley (Florence Briggs Thayer)                                    0
#> Futrelle, Mrs. Jacques Heath (Lily May Peel)                                           0
#> Palsson, Master. Gosta Leonard                                                         1
#>                                                        Sex   Deck    Embarked
#> Cumings, Mrs. John Bradley (Florence Briggs Thayer)   <NA>      C   Cherbourg
#> Futrelle, Mrs. Jacques Heath (Lily May Peel)        female      C Southampton
#> Palsson, Master. Gosta Leonard                        male Unkown Southampton
```
