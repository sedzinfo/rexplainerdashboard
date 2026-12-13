# Expand a row into the encoded columns

Turns one row with the one-hot groups merged back into the encoded
columns of `explainer$X`, with their types.

## Usage

``` r
expand_cats_row(row_cats, explainer)
```

## Arguments

- row_cats:

  data frame with one row, one-hot groups merged

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

## Value

data frame with one row and the columns of `explainer$X`

## Details

An emptied number input (`NA`) becomes the `na_fill` value, and "NA" in
a dropdown a missing value. A factor keeps its levels and a logical
column stays logical.

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
row <- explainer$get_X_cats_row(index = explainer$get_index(idx = 3))
rexplainerdashboard:::expand_cats_row(row_cats = row, explainer = explainer)
#>         Age PassengerClass No_of_siblings_plus_spouses_on_board Sex_female Sex_male   Fare
#> what-if   2              3                                    3          0        1 21.075
```
