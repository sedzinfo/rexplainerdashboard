# Generate the dashboard CSS

Generates the CSS rules of the dashboard.

## Usage

``` r
generate_dashboard_css()
```

## Value

character string of CSS rules

## Details

The page is light gray, the cards white with a hairline border, and
notes and labels have the secondary ink of the plots.

## Examples

``` r
cat(rexplainerdashboard:::generate_dashboard_css())
#> body { background-color: #f5f6f8; }
#> .card { border: 1px solid #e7e7e7; box-shadow: 0 1px 2px rgba(0, 0, 0, 0.04); }
#> .card-header { background-color: #ffffff; font-weight: 600;
#>   border-bottom: 1px solid #efefef; }
#> .card-header .ed-note { font-weight: 400; font-size: 0.85em; color: #666666; }
#> .ed-hero { margin-bottom: 0.75rem; }
#> .ed-hero-value { font-size: 2.2rem; font-weight: 600; line-height: 1.15;
#>   color: #191919; }
#> .ed-hero-label { color: #666666; }
#> .navbar .ed-pos-label { display: flex; align-items: center; gap: 0.5rem;
#>   color: #ffffff; }
#> .navbar .ed-pos-label .form-group { margin-bottom: 0; }
#> .navbar .ed-pos-label .selectize-control { margin-bottom: 0; }
#> .shiny-table { margin-bottom: 0; }
#> .ed-controls .card-body { padding-bottom: 0; }
```
