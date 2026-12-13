# Normalize the categorical groups

Turns the `cats` argument into a named list of the one-hot columns of
each group.

## Usage

``` r
normalize_cats(cats, X)
```

## Arguments

- cats:

  `NULL`, a character vector of prefixes, or a list of groups

- X:

  data frame of encoded features

## Value

named list: group -\> its one-hot columns in `X`

## Details

It takes the forms the Python library takes: `NULL`, prefixes such as
`c("Sex","Deck")` (every column that starts with `Sex_` joins the group
`Sex`), or a list of named groups such as
`list(Gender=c("Sex_female","Sex_male"))`, unnamed prefixes allowed too.
Columns that are not in `X` are left out, and a group without columns
gives a warning.

## Examples

``` r
X <- get_titanic_survival()$X_test
rexplainerdashboard:::normalize_cats(cats = c("Sex", "Deck"), X = X)
#> $Sex
#> [1] "Sex_female" "Sex_male"   "Sex_nan"   
#> 
#> $Deck
#> [1] "Deck_A"      "Deck_B"      "Deck_C"      "Deck_D"      "Deck_E"      "Deck_F"      "Deck_G"      "Deck_T"      "Deck_Unkown"
#> 
```
