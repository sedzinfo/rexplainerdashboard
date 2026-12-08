# Partial dependence plot (ICE lines + average), from `$pdp_df()`'s output

Partial dependence plot (ICE lines + average), from `$pdp_df()`'s output

## Usage

``` r
plotly_pdp(pdp, feature_name = "", y_title = "Predicted", n_ice = 100)
```

## Arguments

- pdp:

  output of `$pdp_df()`

- feature_name:

  feature name

- y_title:

  y axis title

- n_ice:

  number of ICE lines to draw
