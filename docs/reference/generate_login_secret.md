# Generate the secret of the login cookie

Generates a random string for the login cookie of a dashboard, without
changing the random numbers of the user.

## Usage

``` r
generate_login_secret()
```

## Value

character string of 40 letters and digits

## Examples

``` r
set.seed(1)
rexplainerdashboard:::generate_login_secret()
#> [1] "jH78b2fFSIAPRqzba9bRDp9fqcA43SsJqhq4gSVU"
runif(1) # the same as right after set.seed(1)
#> [1] 0.2655087
```
