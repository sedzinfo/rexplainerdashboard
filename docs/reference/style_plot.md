# Style a plot

Gives a plotly figure the common look of the package.

## Usage

``` r
style_plot(fig)
```

## Arguments

- fig:

  a plotly figure

## Value

the styled figure

## Details

The look: the system font, a quiet solid hairline grid and axes, the
legend above the plot, and room between bars.

## Examples

``` r
fig <- plotly::plot_ly(x = 1:3, y = c(2, 1, 3), type = "bar")
fig <- rexplainerdashboard:::style_plot(fig = fig)
```
