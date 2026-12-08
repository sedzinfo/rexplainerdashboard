# Default prediction function of an explainer

Returns numeric predictions (regression), the probability of the second
class (binary xgboost/lightgbm/glm) or a matrix with one probability
column per class (randomForest, ranger probability forests, multiclass
boosters). Pass your own `predict_fn = function(model, X)` to
[`build_explainer()`](build_explainer.md) for any other model class.

## Usage

``` r
predict_model(m, X)
```

## Arguments

- m:

  a fitted model

- X:

  data.frame of the encoded feature columns
