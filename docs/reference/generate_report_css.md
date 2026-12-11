# Generate the report CSS

Generates the CSS rules of the HTML report.

## Usage

``` r
generate_report_css()
```

## Value

character string of CSS rules

## Examples

``` r
cat(rexplainerdashboard:::generate_report_css())
#> body { font-family: system-ui, sans-serif; margin: 2em; color: #222; }
#> .facts span { margin-right: 1.5em; } .facts b { margin-right: 0.4em; }
#> .grid { display: grid; gap: 1em;
#>   grid-template-columns: repeat(auto-fill, minmax(560px, 1fr)); }
#> table { border-collapse: collapse; margin: 1em 0; }
#> td, th { border-bottom: 1px solid #ddd; padding: 4px 10px; text-align: left; }
#> section { margin-bottom: 2em; }
```
