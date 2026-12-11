# Build the input of a feature

Builds the what-if input of one feature: a number that starts at the
median, or a dropdown of the levels of a category.

## Usage

``` r
build_feature_input_widget(input_id, col, v, na_fill = NULL)
```

## Arguments

- input_id:

  id of the input

- col:

  feature name, the label of the input

- v:

  values of the feature

- na_fill:

  value that stands for a missing value

## Value

a shiny tag

## Details

The median leaves out the `na_fill` value.

## Examples

``` r
explainer<-build_demo_explainer(type="classifier")
rexplainerdashboard:::build_feature_input_widget(input_id="feat_Age",col="Age",
                                                 v=explainer$X_cats$Age,na_fill=-999)
#> <div class="form-group shiny-input-container">
#>   <label class="control-label" id="feat_Age-label" for="feat_Age">Age</label>
#>   <input id="feat_Age" type="number" class="shiny-input-number form-control" value="27" data-update-on="change"/>
#> </div>
```
