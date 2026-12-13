# Read the titanic test rows

Reads the test rows of the titanic demo data from the package.

## Usage

``` r
read_titanic_test()
```

## Value

data frame of 200 passengers with the columns of the training rows

## Examples

``` r
d <- rexplainerdashboard:::read_titanic_test()
dim(d)
#> [1] 200  23
```
