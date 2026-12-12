# Normalize the levels of rows without a level

Turns the `cats_notencoded` argument into a named list of one label per
group.

## Usage

``` r
normalize_cats_notencoded(cats_notencoded, cats)
```

## Arguments

- cats_notencoded:

  `NULL`, or a named list or vector: group -\> label

- cats:

  named list of one-hot groups

## Value

named list: group -\> label

## Details

The rows that have none of the one-hot columns of a group set show this
label instead of `NA`, and the what-if inputs offer it.

## Examples

``` r
rexplainerdashboard:::normalize_cats_notencoded(cats_notencoded=list(Deck="Unknown"),
                                                cats=titanic_cats)
#> $Deck
#> [1] "Unknown"
#> 
```
