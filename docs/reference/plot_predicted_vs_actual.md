# Plot predicted against observed values

Plots the predicted against the observed values of a regression model.

## Usage

``` r
plot_predicted_vs_actual(y, preds, target = "", units = "")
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

## Value

plotly figure

## Examples

``` r
explainer<-build_demo_explainer(type="regression")
fig<-plot_predicted_vs_actual(y=explainer$y,preds=explainer$preds,target="Fare",units="$")
if(interactive()) fig
```
