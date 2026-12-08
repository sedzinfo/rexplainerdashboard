# Cumulative precision plot (precision as you sample the top-N% highest-scored)

Cumulative precision plot (precision as you sample the top-N%
highest-scored)

## Usage

``` r
plotly_cumulative_precision_plot(lift_df, percentile = NULL)
```

## Arguments

- lift_df:

  output of `get_liftcurve_df()`

- percentile:

  share of rows above the cutoff, drawn as a vertical line
