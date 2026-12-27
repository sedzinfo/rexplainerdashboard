# Build the cards of a section

Builds one card of the HTML report for each item of what a report
function returns.

## Usage

``` r
build_report_cards(content)
```

## Arguments

- content:

  plotly figures, data frames, htmlwidgets or htmltools tags, alone or
  in a list; the names of the list are the titles of the cards

## Value

list of htmltools tags

## Examples

``` r
cards <- rexplainerdashboard:::build_report_cards(
  content = list(Cars = head(mtcars[, 1:3], n = 3))
)
```
