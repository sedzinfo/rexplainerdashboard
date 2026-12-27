# Get the colors of the levels

Gets the color of each level of
[`fold_levels()`](https://sedzinfo.github.io/rexplainerdashboard/reference/fold_levels.md):
the palette in order, and gray for "other" and "missing".

## Usage

``` r
get_level_colors(groups)
```

## Arguments

- groups:

  factor from
  [`fold_levels()`](https://sedzinfo.github.io/rexplainerdashboard/reference/fold_levels.md)

## Value

character vector of colors, one per level

## Examples

``` r
groups <- rexplainerdashboard:::fold_levels(
  x = c("a", "a", "b", "c", "d", NA),
  n = 2
)
rexplainerdashboard:::get_level_colors(groups = groups)
#> [1] "#257de0" "#f47230" "#c2c2c2" "#c2c2c2"
```
