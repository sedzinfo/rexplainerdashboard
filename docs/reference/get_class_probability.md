# Get the probability of one class

Gets the probability of class `pl` from a prediction.

## Usage

``` r
get_class_probability(p, pl)
```

## Arguments

- p:

  matrix of probabilities, or the probabilities of the second class

- pl:

  class number

## Value

numeric vector of probabilities

## Details

A matrix has one column per class; a vector is the probability of the
second of two classes.

## Examples

``` r
rexplainerdashboard:::get_class_probability(p = c(0.2, 0.9), pl = 1)
#> [1] 0.8 0.1
rexplainerdashboard:::get_class_probability(
  p = matrix(c(0.8, 0.1, 0.2, 0.9), ncol = 2),
  pl = 2
)
#> [1] 0.2 0.9
```
