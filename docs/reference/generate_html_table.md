# Generate an HTML table

Generates an HTML table from a data frame.

## Usage

``` r
generate_html_table(df)
```

## Arguments

- df:

  data frame

## Value

an htmltools tag

## Details

A cell may break after each "\_", so a long feature name does not make
the table wider than a phone.

## Examples

``` r
rexplainerdashboard:::generate_html_table(df = head(mtcars[, 1:3], n = 3))
#> <table>
#>   <thead>
#>     <tr>
#>       <th>mpg</th>
#>       <th>cyl</th>
#>       <th>disp</th>
#>     </tr>
#>   </thead>
#>   <tbody>
#>     <tr>
#>       <td>21</td>
#>       <td>6</td>
#>       <td>160</td>
#>     </tr>
#>     <tr>
#>       <td>21</td>
#>       <td>6</td>
#>       <td>160</td>
#>     </tr>
#>     <tr>
#>       <td>22.8</td>
#>       <td>4</td>
#>       <td>108</td>
#>     </tr>
#>   </tbody>
#> </table>
```
