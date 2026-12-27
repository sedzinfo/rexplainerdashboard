# Generate a vertical line

Generates a vertical line for the `shapes` of a plotly layout.

## Usage

``` r
generate_vline(x)
```

## Arguments

- x:

  position of the line

## Value

list that describes the line

## Examples

``` r
line <- rexplainerdashboard:::generate_vline(x = 2)
fig <- plotly::plot_ly(
  x = 1:3,
  y = c(2, 1, 3),
  type = "scatter",
  mode = "lines"
)
fig <- plotly::layout(p = fig, shapes = list(line))
```
