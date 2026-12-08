# Lift curve (cumulative gains)

Share of all positives found when the rows with the highest predicted
probability are taken first, against a random order and a perfect model.

## Usage

``` r
plotly_lift_curve(lift_df, percentile = NULL, add_wizard = TRUE)
```

## Arguments

- lift_df:

  output of `get_liftcurve_df()`

- percentile:

  share of rows above the cutoff, drawn as a vertical line

- add_wizard:

  also draw the perfect model
