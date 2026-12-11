# Read a text file

Reads a text file into one string.

## Usage

``` r
read_text(path)
```

## Arguments

- path:

  path of the file

## Value

character string

## Examples

``` r
file<-tempfile()
writeLines(text=c("a","b"),con=file)
rexplainerdashboard:::read_text(path=file)
#> [1] "a\nb"
```
