# Group the one-hot titanic columns

Lists the one-hot columns of each categorical feature of the titanic
demo data.

## Usage

``` r
titanic_cats
```

## Format

named list: feature name -\> its one-hot columns

## Source

The Python 'explainerdashboard' library by Oege Dijk (MIT license),
<https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.

## Details

Passed as `cats` to
[`build_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md),
it shows `Sex_female`, `Sex_male` and `Sex_nan` as one feature `Sex`.

## Examples

``` r
names(titanic_cats)
#> [1] "Sex"      "Deck"     "Embarked"
titanic_cats$Sex
#> [1] "Sex_female" "Sex_male"   "Sex_nan"   
```
