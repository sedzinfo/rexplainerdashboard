# Get the titanic survival data

Gets the titanic demo data with survival as a binary outcome.

## Usage

``` r
get_titanic_survival()
```

## Source

The Python 'explainerdashboard' library by Oege Dijk (MIT license),
<https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.

## Value

list with `X_train`, `y_train`, `X_test` and `y_test`; `y` is 1 for a
passenger who survived and 0 otherwise

## Examples

``` r
d <- get_titanic_survival()
dim(d$X_train)
#> [1] 691  21
table(d$y_train)
#> 
#>   0   1 
#> 422 269 
```
