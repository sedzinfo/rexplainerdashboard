# Generate the report CSS

Generates the CSS rules of the HTML report, for wide screens and phones.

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
#> @media (max-width: 600px) { body { margin: 0.75em; } }
#> .facts span { display: inline-block; margin-right: 1.5em; }
#> .facts b { margin-right: 0.4em; }
#> .grid { display: grid; gap: 1em;
#>   grid-template-columns: repeat(auto-fill, minmax(min(560px, 100%), 1fr)); }
#> .card { min-width: 0; padding: 0.75em; border: 1px solid #e3e3e3;
#>   border-radius: 6px; }
#> .card h3 { margin: 0 0 0.5em 0; font-size: 1.05em; }
#> .table { overflow-x: auto; }
#> table { border-collapse: collapse; margin: 0.5em 0; }
#> td, th { border-bottom: 1px solid #ddd; padding: 4px 10px; text-align: left; }
#> section { margin-bottom: 2em; }
```
