# Fill a dropdown with the row names

Sends the row names to a dropdown of rows, from the server, so it stays
quick with many rows.

## Usage

``` r
fill_index_choices(session, input_id, explainer, selected = NULL)
```

## Arguments

- session:

  shiny session of the module

- input_id:

  id of the dropdown

- explainer:

  a `ClassifierExplainer` or `RegressionExplainer`

- selected:

  row name to select; `NULL` for none

## Value

`NULL`, invisibly

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
server <- function(input, output, session) {
  rexplainerdashboard:::fill_index_choices(
    session = session,
    input_id = "index",
    explainer = explainer
  )
}
```
