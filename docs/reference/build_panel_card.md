# Build a panel card

Builds a card with a header, and an optional note under it, around one
part of the dashboard.

## Usage

``` r
build_panel_card(title, ..., note = NULL, full_screen = TRUE)
```

## Arguments

- title:

  header of the card

- ...:

  content of the card

- note:

  text under the header; `NULL` for none

- full_screen:

  let the card open full screen

## Value

a [`bslib::card()`](https://rstudio.github.io/bslib/reference/card.html)

## Details

The card can be opened full screen.

## Examples

``` r
card<-rexplainerdashboard:::build_panel_card(title="Feature importances",shiny::p("A plot"),
                                             note="How much each feature moves the predictions")
```
