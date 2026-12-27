# Set the passenger names as row names

Sets the passenger names as the row names of a data frame, made unique.

## Usage

``` r
set_passenger_index(X, names)
```

## Arguments

- X:

  data frame with one row per passenger

- names:

  passenger names, one per row; a repeated name gets a number

## Value

`X` with the names as row names

## Examples

``` r
X <- data.frame(Age = c(22, 38, 22))
rexplainerdashboard:::set_passenger_index(
  X = X,
  names = c("Ann", "Bob", "Ann")
)
#>       Age
#> Ann    22
#> Bob    38
#> Ann.1  22
```
