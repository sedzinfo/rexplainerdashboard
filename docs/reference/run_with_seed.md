# Run code with a fixed seed

Runs code with a fixed seed and puts the random stream of the caller
back afterwards.

## Usage

``` r
run_with_seed(seed, code)
```

## Arguments

- seed:

  seed for [`set.seed()`](https://rdrr.io/r/base/Random.html), or `NULL`
  to run the code as it is

- code:

  code to run

## Value

the value of `code`

## Details

The results are reproducible, and the random numbers of the user do not
change.

## Examples

``` r
rexplainerdashboard:::run_with_seed(seed = 1, code = sample(10, 3))
#> [1] 9 4 7
rexplainerdashboard:::run_with_seed(seed = 1, code = sample(10, 3))
#> [1] 9 4 7
```
