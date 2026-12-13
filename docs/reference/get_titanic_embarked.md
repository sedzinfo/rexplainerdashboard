# Get the titanic port data

Gets the titanic demo data with the port of embarkation as a multiclass
outcome.

## Usage

``` r
get_titanic_embarked()
```

## Source

The Python 'explainerdashboard' library by Oege Dijk (MIT license),
<https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.

## Value

list with `X_train`, `y_train`, `X_test` and `y_test`; `y` is 0 for
Queenstown, 1 for Southampton, 2 for Cherbourg and 3 for unknown

## Examples

``` r
d <- get_titanic_embarked()
table(d$y_train)
#> 
#>   0   1   2 
#>  59 494 136 
```
