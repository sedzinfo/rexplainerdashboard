# Build the input of a feature

Builds the what-if input of one feature: a number that starts at the
median, or a dropdown of the levels of a category.

## Usage

``` r
build_feature_input_widget(
  input_id,
  col,
  v,
  na_fill = NULL,
  range = NULL,
  round = 2
)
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

- range:

  lowest and highest value of a number; `NULL` for those of the data

- round:

  number of decimals of the range and of the step

## Value

a shiny tag

## Details

The median and the range leave out the `na_fill` value. The range goes
under the number. The dropdown offers the levels that occur, since a
model may not know a level that no row has. A category with missing
values, such as a one-hot group with rows that have none of its columns
set, also offers "NA".

## Examples

``` r
explainer <- build_demo_explainer(type = "classifier")
rexplainerdashboard:::build_feature_input_widget(
  input_id = "feat_Age", col = "Age",
  v = explainer$X_cats$Age, na_fill = -999
)
#> <div class="form-group shiny-input-container">
#>   <label class="control-label" id="feat_Age-label" for="feat_Age">Age</label>
#>   <input id="feat_Age" type="number" class="shiny-input-number form-control" value="27" data-update-on="change" min="2" max="63" step="0.01"/>
#>   <div class="form-text">Range: 2 to 63</div>
#> </div>
```
