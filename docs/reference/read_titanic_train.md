# Read the titanic training rows

Reads the training rows of the titanic demo data from the package.

## Usage

``` r
read_titanic_train()
```

## Value

data frame of 691 passengers: name, survival, fare, age, class, family
on board and the one-hot sex, deck and port columns

## Examples

``` r
d <- rexplainerdashboard:::read_titanic_train()
dim(d)
#> [1] 691  23
```
