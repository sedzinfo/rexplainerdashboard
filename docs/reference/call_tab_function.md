# Call a function of a tab

Calls the UI, server or report function of a tab with the arguments it
takes: a function with `...` gets every argument and every option,
another one only those it names.

## Usage

``` r
call_tab_function(f, args, options = list())
```

## Arguments

- f:

  function to call

- args:

  named list of the arguments, such as `id` and `explainer`

- options:

  named list of the options of the tabs, from
  [`get_tab_options()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_tab_options.md)

## Value

the value of `f`

## Examples

``` r
f <- function(id, cutoff = 0.5) paste(id, cutoff)
rexplainerdashboard:::call_tab_function(
  f = f, args = list(id = "roc", explainer = NULL),
  options = list(cutoff = 0.3, round = 2)
)
#> [1] "roc 0.3"
```
