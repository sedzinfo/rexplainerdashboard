# Get the dashboard theme

Gets the look of the dashboard: Bootstrap 5 with the flatly theme, the
system font, and white cards on a light gray page.

## Usage

``` r
get_dashboard_theme()
```

## Value

a
[`bslib::bs_theme()`](https://rstudio.github.io/bslib/reference/bs_theme.html)
object

## Details

It is the default theme of
[`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md),
as on the pkgdown sites. To change it, pass your own
[`bslib::bs_theme()`](https://rstudio.github.io/bslib/reference/bs_theme.html)
as `bootstrap` to
[`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md).

## Examples

``` r
theme <- get_dashboard_theme()
bslib::theme_bootswatch(theme)
#> [1] "flatly"
```
