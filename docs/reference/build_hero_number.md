# Build a large number

Builds one large number with what it is under it.

## Usage

``` r
build_hero_number(value, label)
```

## Arguments

- value:

  the number, as text

- label:

  what the number is

## Value

a
[`shiny::div()`](https://rstudio.github.io/htmltools/reference/builder.html)

## Examples

``` r
rexplainerdashboard:::build_hero_number(value="72%",label="predicted probability of Survived")
#> <div class="ed-hero">
#>   <div class="ed-hero-value">72%</div>
#>   <div class="ed-hero-label">predicted probability of Survived</div>
#> </div>
```
