# Build the filters of "Random" for regression

Builds the filters of a regression model: a range of the predicted or
the observed value, and of the residual or the absolute residual.

## Usage

``` r
build_regression_filters(ns, explainer)
```

## Arguments

- ns:

  namespace function of the module

- explainer:

  a `RegressionExplainer`

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "regression")
rexplainerdashboard:::build_regression_filters(
  ns = shiny::NS("index"),
  explainer = explainer
)
#> <div class="form-group shiny-input-container">
#>   <label class="control-label" id="index-filter_on-label" for="index-filter_on">Restrict by:</label>
#>   <div>
#>     <select id="index-filter_on" class="shiny-input-select"><option value="preds" selected>predicted value</option>
#> <option value="y">observed value</option></select>
#>     <script type="application/json" data-for="index-filter_on" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
#>   </div>
#> </div>
#> <div class="shiny-panel-conditional" data-display-if="input.filter_on!=&#39;y&#39;" data-ns-prefix="index-">
#>   <div class="form-group shiny-input-container">
#>     <label class="control-label" id="index-filter_preds-label" for="index-filter_preds">Predicted value:</label>
#>     <input class="js-range-slider" id="index-filter_preds" data-skin="shiny" data-type="double" data-min="-0.41" data-max="89.92" data-from="-0.41" data-to="89.92" data-step="1" data-grid="true" data-grid-num="9.033" data-grid-snap="false" data-prettify-separator="," data-prettify-enabled="true" data-keyboard="true" data-drag-interval="true" data-data-type="number"/>
#>   </div>
#> </div>
#> <div class="shiny-panel-conditional" data-display-if="input.filter_on==&#39;y&#39;" data-ns-prefix="index-">
#>   <div class="form-group shiny-input-container">
#>     <label class="control-label" id="index-filter_y-label" for="index-filter_y">Observed value:</label>
#>     <input class="js-range-slider" id="index-filter_y" data-skin="shiny" data-type="double" data-min="6.23" data-max="211.5" data-from="6.23" data-to="211.5" data-step="2" data-grid="true" data-grid-num="9.33045454545455" data-grid-snap="false" data-prettify-separator="," data-prettify-enabled="true" data-keyboard="true" data-drag-interval="true" data-data-type="number"/>
#>   </div>
#> </div>
#> <div class="form-group shiny-input-container">
#>   <label class="control-label" id="index-residuals_kind-label" for="index-residuals_kind">Residuals:</label>
#>   <div>
#>     <select id="index-residuals_kind" class="shiny-input-select"><option value="residuals" selected>residual</option>
#> <option value="abs_residuals">absolute residual</option></select>
#>     <script type="application/json" data-for="index-residuals_kind" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
#>   </div>
#> </div>
#> <div class="shiny-panel-conditional" data-display-if="input.residuals_kind!=&#39;abs_residuals&#39;" data-ns-prefix="index-">
#>   <div class="form-group shiny-input-container">
#>     <label class="control-label" id="index-filter_residuals-label" for="index-filter_residuals">Residual (observed minus predicted):</label>
#>     <input class="js-range-slider" id="index-filter_residuals" data-skin="shiny" data-type="double" data-min="-45.45" data-max="121.59" data-from="-45.45" data-to="121.59" data-step="2" data-grid="true" data-grid-num="9.28" data-grid-snap="false" data-prettify-separator="," data-prettify-enabled="true" data-keyboard="true" data-drag-interval="true" data-data-type="number"/>
#>   </div>
#> </div>
#> <div class="shiny-panel-conditional" data-display-if="input.residuals_kind==&#39;abs_residuals&#39;" data-ns-prefix="index-">
#>   <div class="form-group shiny-input-container">
#>     <label class="control-label" id="index-filter_abs_residuals-label" for="index-filter_abs_residuals">Absolute residual:</label>
#>     <input class="js-range-slider" id="index-filter_abs_residuals" data-skin="shiny" data-type="double" data-min="0.07" data-max="121.59" data-from="0.07" data-to="121.59" data-step="1" data-grid="true" data-grid-num="9.34769230769231" data-grid-snap="false" data-prettify-separator="," data-prettify-enabled="true" data-keyboard="true" data-drag-interval="true" data-data-type="number"/>
#>   </div>
#> </div>
```
