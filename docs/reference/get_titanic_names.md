# Get the titanic passenger names

Gets the passenger names of the titanic demo data.

## Usage

``` r
get_titanic_names(train_only = FALSE, test_only = FALSE)
```

## Source

The Python 'explainerdashboard' library by Oege Dijk (MIT license),
<https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.

## Arguments

- train_only:

  only the names of the training rows

- test_only:

  only the names of the test rows

## Value

character vector of names, or a list with `train` and `test`

## Examples

``` r
passengers <- get_titanic_names(test_only = TRUE)
head(passengers)
#> [1] "Cumings, Mrs. John Bradley (Florence Briggs Thayer)" "Futrelle, Mrs. Jacques Heath (Lily May Peel)"        "Palsson, Master. Gosta Leonard"                     
#> [4] "Johnson, Mrs. Oscar W (Elisabeth Vilhelmina Berg)"   "Nasser, Mrs. Nicholas (Adele Achem)"                 "Saundercock, Mr. William Henry"                     
```
