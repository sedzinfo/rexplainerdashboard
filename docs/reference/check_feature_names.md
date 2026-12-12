# Check a list of feature names

Checks that feature names are known and given once, and stops with an
error otherwise.

## Usage

``` r
check_feature_names(x, features, name)
```

## Arguments

- x:

  feature names to check

- features:

  the features of the explainer

- name:

  name of the argument, for the error message

## Value

`x` as a character vector

## Examples

``` r
rexplainerdashboard:::check_feature_names(x=c("Age","Fare"),features=c("Age","Fare","Sex"),
                                          name="input_features")
#> [1] "Age"  "Fare"
```
