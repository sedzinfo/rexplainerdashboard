# Get the id of a feature input

Gets the input id of the what-if input of a feature.

## Usage

``` r
get_feature_input_id(col)
```

## Arguments

- col:

  feature name

## Value

character string

## Examples

``` r
rexplainerdashboard:::get_feature_input_id(
  col = "No_of_siblings_plus_spouses_on_board"
)
#> [1] "feat_No_of_siblings_plus_spouses_on_board"
```
