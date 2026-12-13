# Describe the titanic features

Describes each feature of the titanic demo data in one sentence.

## Usage

``` r
feature_descriptions
```

## Format

named list: feature name -\> description

## Source

The Python 'explainerdashboard' library by Oege Dijk (MIT license),
<https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.

## Examples

``` r
feature_descriptions$Age
#> [1] "Age of the passenger"
explainer <- build_demo_explainer(type = "classifier")
explainer$get_description(col = "PassengerClass")
#> [1] "The class of the ticket: 1st, 2nd or 3rd class"
```
