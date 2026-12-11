# Build the cutoff UI

Builds the UI of the cutoff: a slider of the probability cutoff of a
classifier.

## Usage

``` r
mod_cutoff_ui(id, value = 0.5)
```

## Arguments

- id:

  module id

- value:

  cutoff to start with

## Value

a shiny tag

## Examples

``` r
ui<-bslib::page_fluid(mod_cutoff_ui(id="cutoff",value=0.5))
server<-function(input,output,session) {
  mod_cutoff_server(id="cutoff")
}
if(interactive()) shiny::shinyApp(ui=ui,server=server)
```
