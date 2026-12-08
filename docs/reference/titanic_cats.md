# Onehot-encoded categorical groups in the titanic demo data

Onehot-encoded categorical groups in the titanic demo data

## Usage

``` r
titanic_cats
```

## Source

The Python 'explainerdashboard' library by Oege Dijk (MIT license),
<https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.

Passed as the `cats` argument to
[`build_explainer()`](build_explainer.md) so that e.g.
`Sex_female`/`Sex_male`/`Sex_nan` are treated (and displayed) as one
categorical feature `Sex`.
