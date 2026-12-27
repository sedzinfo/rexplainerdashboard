# Check a login

Checks whether a request carries an accepted login, or the cookie that
the page of the dashboard sets after a login.

## Usage

``` r
check_login(req, auth, secret = NULL)
```

## Arguments

- req:

  the request: the `req` of a UI function, or `session$request`

- auth:

  accepted Authorization headers, from
  [`check_logins()`](https://sedzinfo.github.io/rexplainerdashboard/reference/check_logins.md)

- secret:

  value of the cookie; `NULL` to accept only the Authorization header

## Value

`TRUE` or `FALSE`

## Examples

``` r
auth <- rexplainerdashboard:::check_logins(logins = c("ann", "first-secret"))
rexplainerdashboard:::check_login(
  req = list(HTTP_AUTHORIZATION = auth),
  auth = auth,
  secret = NULL
)
#> [1] TRUE
rexplainerdashboard:::check_login(
  req = list(HTTP_COOKIE = "rexplainerdashboard_login=abc"),
  auth = auth, secret = "abc"
)
#> [1] TRUE
```
