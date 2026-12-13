# Read a text file

Reads a UTF-8 text file into one string, byte for byte.

## Usage

``` r
read_text(path)
```

## Arguments

- path:

  path of the file

## Value

character string

## Details

The file is read as bytes: on Windows a text connection stops a line at
the byte 0x1A, which plotly.js has in a string, and the page then draws
no plots. A byte order mark at the start is left out.

## Examples

``` r
file <- tempfile()
writeLines(text = c("a", "b"), con = file)
rexplainerdashboard:::read_text(path = file)
#> [1] "a\r\nb\r\n"
```
