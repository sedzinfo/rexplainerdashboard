# Write a self-contained HTML file

Writes a page as one HTML file with every script and stylesheet it needs
inside it.

## Usage

``` r
write_selfcontained_html(page, file)
```

## Arguments

- page:

  an htmltools tag or tag list

- file:

  path of the file to write

## Value

`NULL`, invisibly

## Details

Inlining with pandoc reads the page as Markdown and can break the JSON
data of the plots, so the dependencies are inlined here.

## Examples

``` r
fig <- plotly::plot_ly(x = 1:3, y = c(2, 1, 3), type = "bar")
page <- htmltools::tagList(htmltools::tags$h1("A plot"), fig)
file <- tempfile(fileext = ".html")
rexplainerdashboard:::write_selfcontained_html(page = page, file = file)
file.exists(file)
#> [1] TRUE
```
