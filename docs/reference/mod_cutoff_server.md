# Run the cutoff server

Runs the cutoff slider and returns the chosen cutoff.

## Usage

``` r
mod_cutoff_server(id)
```

## Arguments

- id:

  module id

## Value

reactive of the cutoff

## Examples

``` r
shiny::testServer(app=mod_cutoff_server,expr={
  session$setInputs(cutoff=0.3)
  session$returned()
})
```
