# Build the filters of "Random" for a classifier

Builds the filters of a classifier: the observed classes, and a range of
the predicted probability or of its percentile.

## Usage

``` r
build_classifier_filters(ns, explainer)
```

## Arguments

- ns:

  namespace function of the module

- explainer:

  a `ClassifierExplainer`

## Value

a shiny tag list

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
rexplainerdashboard:::build_classifier_filters(
  ns = shiny::NS("index"),
  explainer = explainer
)
#> <div class="form-group shiny-input-container">
#>   <label class="control-label" id="index-filter_labels-label" for="index-filter_labels">Restrict to observed label:</label>
#>   <div>
#>     <select id="index-filter_labels" class="shiny-input-select" multiple="multiple"><option value="Not survived" selected>Not survived</option>
#> <option value="Survived" selected>Survived</option></select>
#>     <script type="application/json" data-for="index-filter_labels">{"plugins":["selectize-plugin-a11y"]}</script>
#>   </div>
#> </div>
#> <div class="form-group shiny-input-container">
#>   <label class="control-label" id="index-filter_on-label" for="index-filter_on">Restrict by:</label>
#>   <div>
#>     <select id="index-filter_on" class="shiny-input-select"><option value="proba" selected>predicted probability</option>
#> <option value="percentile">percentile</option></select>
#>     <script type="application/json" data-for="index-filter_on" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
#>   </div>
#> </div>
#> <div class="shiny-panel-conditional" data-display-if="input.filter_on!=&#39;percentile&#39;" data-ns-prefix="index-">
#>   <div class="form-group shiny-input-container">
#>     <label class="control-label" id="index-filter_proba-label" for="index-filter_proba">Predicted probability:</label>
#>     <input class="js-range-slider" id="index-filter_proba" data-skin="shiny" data-type="double" data-min="0" data-max="1" data-from="0" data-to="1" data-step="0.01" data-grid="true" data-grid-num="10" data-grid-snap="false" data-prettify-separator="," data-prettify-enabled="true" data-keyboard="true" data-drag-interval="true" data-data-type="number"/>
#>   </div>
#> </div>
#> <div class="shiny-panel-conditional" data-display-if="input.filter_on==&#39;percentile&#39;" data-ns-prefix="index-">
#>   <div class="form-group shiny-input-container">
#>     <label class="control-label" id="index-filter_percentile-label" for="index-filter_percentile">Percentile of the prediction:</label>
#>     <input class="js-range-slider" id="index-filter_percentile" data-skin="shiny" data-type="double" data-min="0" data-max="1" data-from="0" data-to="1" data-step="0.01" data-grid="true" data-grid-num="10" data-grid-snap="false" data-prettify-separator="," data-prettify-enabled="true" data-keyboard="true" data-drag-interval="true" data-data-type="number"/>
#>   </div>
#> </div>
```
