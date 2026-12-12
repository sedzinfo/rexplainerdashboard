# Plot predicted against observed values

Plots the predicted against the observed values of a regression model.

## Usage

``` r
plot_predicted_vs_actual(
  y,
  preds,
  target = "",
  units = "",
  log_x = FALSE,
  log_y = FALSE
)
```

## Arguments

- y:

  observed values

- preds:

  predicted values

- target:

  name of the outcome

- units:

  units of the outcome

- log_x:

  log scale for the observed values

- log_y:

  log scale for the predicted values

## Value

plotly figure

## Details

On a log axis the values of 0 or less are left out.

## Examples

``` r
explainer<-build_demo_explainer(type="regression")
fig<-plot_predicted_vs_actual(y=explainer$y,preds=explainer$preds,target="Fare",units="$",
                              log_x=TRUE,log_y=TRUE)
if(interactive()) fig
```
