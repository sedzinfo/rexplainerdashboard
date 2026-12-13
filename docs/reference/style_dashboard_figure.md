# Style a dashboard figure

Prepares a plotly figure for a dashboard card: no title, small margins,
and a toolbar without the buttons the dashboard does not use.

## Usage

``` r
style_dashboard_figure(fig)
```

## Arguments

- fig:

  a plotly figure

## Value

the styled figure

## Details

The header of the card names the plot, so the plot needs no title.

## Examples

``` r
fig <- plotly::plot_ly(x = 1:3, y = c(2, 1, 3), type = "bar")
fig <- rexplainerdashboard:::style_dashboard_figure(fig = fig)
```
