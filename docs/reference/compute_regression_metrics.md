# Compute the metrics of a regression model

Computes the MSE, RMSE, MAE, MAPE and R-squared of predicted values.

## Usage

``` r
compute_regression_metrics(y, p)
```

## Arguments

- y:

  observed values

- p:

  predicted values

## Value

named list: mse, rmse, mae, mape and r2

## Details

The MAPE leaves out the rows with an observed 0.

## Examples

``` r
rexplainerdashboard:::compute_regression_metrics(
  y = c(1, 2, 3, 4),
  p = c(1.5, 2, 2.5, 4.5)
)
#> $mse
#> [1] 0.1875
#> 
#> $rmse
#> [1] 0.4330127
#> 
#> $mae
#> [1] 0.375
#> 
#> $mape
#> [1] 0.1979167
#> 
#> $r2
#> [1] 0.85
#> 
```
