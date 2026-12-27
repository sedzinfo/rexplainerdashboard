# Get the server of a tab

Gets the module server function of one tab.

## Usage

``` r
get_tab_server(tab_id, is_clf)
```

## Arguments

- tab_id:

  id of the tab, such as "importances"; "simple" for the page of
  `run_app(simple=TRUE)`

- is_clf:

  `TRUE` for a classifier

## Value

module server function

## Examples

``` r
server <- rexplainerdashboard:::get_tab_server(
  tab_id = "importances",
  is_clf = TRUE
)
identical(server, mod_tab_importances_server)
#> [1] TRUE
```
