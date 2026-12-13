# Build the UI behind a login

Builds the UI function of a dashboard with logins: the browser asks for
a username and a password until the request carries an accepted one.

## Usage

``` r
build_login_ui(page, auth, secret, realm)
```

## Arguments

- page:

  the UI of the dashboard

- auth:

  accepted Authorization headers, from
  [`check_logins()`](https://sedzinfo.github.io/rexplainerdashboard/reference/check_logins.md)

- secret:

  value of the cookie, from
  [`generate_login_secret()`](https://sedzinfo.github.io/rexplainerdashboard/reference/generate_login_secret.md)

- realm:

  text that the browser shows when it asks for the login

## Value

a function of the request, for
[`shiny::shinyApp()`](https://rdrr.io/pkg/shiny/man/shinyApp.html)

## Details

The page sets a cookie with `secret`, which the server also accepts:
Safari does not send the login with the WebSocket of the app.

## Examples

``` r
auth <- rexplainerdashboard:::check_logins(logins = c("ann", "first-secret"))
ui <- rexplainerdashboard:::build_login_ui(
  page = shiny::p("The dashboard"), auth = auth, secret = "abc",
  realm = "Titanic"
)
ui(req = list())$status
#> [1] 401
ui(req = list(HTTP_AUTHORIZATION = auth))
#> <p>The dashboard</p>
```
