# Get the titanic fare data

Gets the titanic demo data with the fare as a numeric outcome.

## Usage

``` r
get_titanic_fare()
```

## Source

The Python 'explainerdashboard' library by Oege Dijk (MIT license),
<https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.

## Value

list with `X_train`, `y_train`, `X_test` and `y_test`

## Examples

``` r
d <- get_titanic_fare()
summary(d$y_train)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>   0.000   7.925  14.458  32.967  31.275 512.329 
```
