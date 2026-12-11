# Build two columns

Builds a row of two half-width columns, each with an optional heading
above it.

## Usage

``` r
build_two_columns(left_title, left, right_title, right, heading = shiny::h5)
```

## Arguments

- left_title:

  heading of the left column; `NULL` for none

- left:

  content of the left column

- right_title:

  heading of the right column; `NULL` for none

- right:

  content of the right column

- heading:

  function that makes a heading

## Value

a [`shiny::fluidRow()`](https://rdrr.io/pkg/shiny/man/fluidPage.html)

## Examples

``` r
rexplainerdashboard:::build_two_columns(left_title="Left",left=shiny::p("one"),
                                        right_title=NULL,right=shiny::p("two"))
#> <div class="row">
#>   <div class="col-sm-6">
#>     <h5>Left</h5>
#>     <p>one</p>
#>   </div>
#>   <div class="col-sm-6">
#>     <p>two</p>
#>   </div>
#> </div>
```
