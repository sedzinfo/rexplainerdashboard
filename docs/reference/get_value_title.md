# Get the axis title of importances

Gets the axis title of an importance column.

## Usage

``` r
get_value_title(value_col)
```

## Arguments

- value_col:

  name of the column

## Value

character string

## Examples

``` r
rexplainerdashboard:::get_value_title(value_col = "MeanAbsShap")
#> [1] "mean |SHAP value|"
```
