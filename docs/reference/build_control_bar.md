# Build a control bar

Builds a card without a header for the controls that change every view
of a tab.

## Usage

``` r
build_control_bar(...)
```

## Arguments

- ...:

  inputs

## Value

a [`bslib::card()`](https://rstudio.github.io/bslib/reference/card.html)

## Examples

``` r
cutoff <- shiny::sliderInput(
  inputId = "cutoff",
  label = "Cutoff:",
  min = 0,
  max = 1,
  value = 0.5
)
bar <- rexplainerdashboard:::build_control_bar(cutoff)
```
