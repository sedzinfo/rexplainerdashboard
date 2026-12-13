# Pick evenly spaced rows

Picks up to `n` evenly spaced rows of a data frame.

## Usage

``` r
spread_rows(X, n = 50)
```

## Arguments

- X:

  data frame

- n:

  number of rows; `NULL` for all rows

## Value

data frame of at most `n` rows of `X`

## Details

The background sample is the same on every run, and the random stream is
not used.

## Examples

``` r
rexplainerdashboard:::spread_rows(X = mtcars, n = 4)
#>                   mpg cyl  disp  hp drat   wt  qsec vs am gear carb
#> Mazda RX4        21.0   6 160.0 110 3.90 2.62 16.46  0  1    4    4
#> Merc 280C        17.8   6 167.6 123 3.92 3.44 18.90  1  0    4    4
#> Dodge Challenger 15.5   8 318.0 150 2.76 3.52 16.87  0  0    3    2
#> Volvo 142E       21.4   4 121.0 109 4.11 2.78 18.60  1  1    4    2
```
