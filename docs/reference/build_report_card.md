# Build a card of the report

Builds one card of the HTML report: a title and a figure, a table or
other HTML.

## Usage

``` r
build_report_card(title, content)
```

## Arguments

- title:

  title of the card; `NULL`, `NA` or "" for none

- content:

  a plotly figure, a data frame, an htmlwidget, an htmltools tag or text

## Value

an htmltools tag

## Examples

``` r
rexplainerdashboard:::build_report_card(
  title = "Cars",
  content = head(mtcars[, 1:3], n = 3)
)
#> <div class="card">
#>   <h3>Cars</h3>
#>   <div class="table">
#>     <table>
#>       <thead>
#>         <tr>
#>           <th>mpg</th>
#>           <th>cyl</th>
#>           <th>disp</th>
#>         </tr>
#>       </thead>
#>       <tbody>
#>         <tr>
#>           <td>21</td>
#>           <td>6</td>
#>           <td>160</td>
#>         </tr>
#>         <tr>
#>           <td>21</td>
#>           <td>6</td>
#>           <td>160</td>
#>         </tr>
#>         <tr>
#>           <td>22.8</td>
#>           <td>4</td>
#>           <td>108</td>
#>         </tr>
#>       </tbody>
#>     </table>
#>   </div>
#> </div>
```
