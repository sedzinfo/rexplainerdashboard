# Check the logins

Checks the usernames and passwords of
[`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)
and turns them into the Authorization headers that a browser sends after
the login.

## Usage

``` r
check_logins(logins)
```

## Arguments

- logins:

  `NULL`, one pair `c("username","password")` or a list of pairs

## Value

`NULL`, or character vector of the accepted Authorization headers

## Examples

``` r
rexplainerdashboard:::check_logins(
  logins = list(c("ann", "secret-1"), c("bob", "secret-2"))
)
#> [1] "Basic YW5uOnNlY3JldC0x" "Basic Ym9iOnNlY3JldC0y"
```
