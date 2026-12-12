# Check rows against feature filters

Checks which rows have the feature values that the filters ask for.

## Usage

``` r
check_feature_filters(X_cats, feature_filters = NULL, na_fill = NULL)
```

## Arguments

- X_cats:

  data frame of features, with the one-hot groups merged

- feature_filters:

  named list: feature -\> filter; `NULL` for none

- na_fill:

  value that stands for a missing value

## Value

logical vector, one value per row

## Details

A filter `list(min=,max=)` keeps a range of a numeric feature, both ends
included and either end optional. Any other filter is the set of values
to keep; `NA` among them keeps the missing values (`NA` or `na_fill`).

## Examples

``` r
X<-data.frame(Age=c(20,35,-999,50),Sex=factor(c("male","female","female","male")))
rexplainerdashboard:::check_feature_filters(X_cats=X,
                                            feature_filters=list(Age=list(min=30),Sex="male"),
                                            na_fill=-999)
#> [1] FALSE FALSE FALSE  TRUE
```
