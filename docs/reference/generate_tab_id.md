# Generate the id of a tab

Generates a module id from the title of a tab: lowercase letters, digits
and `_`.

## Usage

``` r
generate_tab_id(title)
```

## Arguments

- title:

  title of the tab

## Value

character string

## Examples

``` r
rexplainerdashboard:::generate_tab_id(title = "ROC curve (test data)")
#> [1] "roc_curve_test_data"
rexplainerdashboard:::generate_tab_id(title = "2024")
#> [1] "tab_2024"
```
