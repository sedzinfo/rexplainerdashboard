# Build a row of cards

Builds a row of cards, side by side on a wide screen and one below the
other on a narrow one.

## Usage

``` r
build_card_row(..., widths = c(6, 6))
```

## Arguments

- ...:

  cards

- widths:

  widths of the cards on a wide screen, out of 12

## Value

a
[`bslib::layout_columns()`](https://rstudio.github.io/bslib/reference/layout_columns.html)

## Examples

``` r
left <- rexplainerdashboard:::build_panel_card(
  title = "Left",
  shiny::p("one")
)
right <- rexplainerdashboard:::build_panel_card(
  title = "Right",
  shiny::p("two")
)
row <- rexplainerdashboard:::build_card_row(left, right, widths = c(7, 5))
```
