# Wrap long labels

Breaks the labels that are longer than `width` characters into lines,
for the ticks of a plot.

## Usage

``` r
wrap_labels(x, width = 20)
```

## Arguments

- x:

  character vector of labels

- width:

  most characters on a line

## Value

character vector of labels

## Details

A line ends after "\_", a space, "." or "-" where it can, so a long
feature name such as "No_of_siblings_plus_spouses_on_board" does not
squeeze the bars on a phone. The lines are joined by "  
", which plotly draws as a line break.

## Examples

``` r
rexplainerdashboard:::wrap_labels(
  x = c("Age", "No_of_siblings_plus_spouses_on_board"),
  width = 20
)
#> [1] "Age"                                      "No_of_siblings_plus_<br>spouses_on_board"
```
