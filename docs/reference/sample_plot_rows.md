# Sample the rows to plot

Picks the row names to draw: all of them, or `max_points` evenly spaced
ones and the highlighted row.

## Usage

``` r
sample_plot_rows(rows, max_points = NULL, keep = NULL)
```

## Arguments

- rows:

  row names

- max_points:

  largest number of rows; `NULL` for all

- keep:

  row names to draw in any case

## Value

character vector of row names

## Details

A clicked point must stay in the plot, so the rows in `keep` are always
drawn.

## Examples

``` r
rows <- paste0("row", 1:10)
rexplainerdashboard:::sample_plot_rows(
  rows = rows,
  max_points = 3,
  keep = "row2"
)
#> [1] "row1"  "row6"  "row10" "row2" 
```
