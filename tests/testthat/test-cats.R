test_that("cats can be given as prefixes or as named groups", {
  X <- get_titanic_survival()$X_test
  from_prefix <- normalize_cats(c("Sex", "Deck", "Embarked"), X)
  expect_equal(from_prefix, titanic_cats)
  expect_equal(
    normalize_cats(list(Gender = c("Sex_female", "Sex_male")), X),
    list(Gender = c("Sex_female", "Sex_male"))
  )
  expect_warning(normalize_cats(c("Nope"), X), "no column")
  expect_equal(normalize_cats(NULL, X), list())
})

test_that("levels map to their own one-hot column", {
  lc <- get_cat_level_cols(titanic_cats, "Sex")
  expect_equal(unname(lc[c("female", "male", "nan")]), c("Sex_female", "Sex_male", "Sex_nan"))
  X <- get_titanic_survival()$X_test[1:3, ]
  Xg <- set_feature_value(X, "Sex", c("male", "female", "nan"), titanic_cats)
  expect_equal(unname(as.matrix(Xg[c("Sex_female", "Sex_male", "Sex_nan")])), diag(3)[c(2, 1, 3), ])
})

test_that("merge_categoricals gives NA for a row with no level set", {
  X <- get_titanic_survival()$X_test[1:2, ]
  X[1, c("Sex_female", "Sex_male", "Sex_nan")] <- 0
  merged <- merge_categoricals(X, titanic_cats)
  expect_true(is.na(merged$Sex[1]))
  expect_false(any(startsWith(names(merged), "Sex_")))
})

test_that("PDP of a categorical feature uses the right column per level", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  pdp <- ex$compute_pdp_df("Sex", sample = NULL)
  for (lvl in c("male", "female")) {
    Xl <- set_feature_value(ex$X, "Sex", lvl, ex$cats)
    expect_equal(unname(pdp$pdp[lvl]), mean(get_class_probability(predict_model(ex$model, Xl), 2)),
      tolerance = 1e-6
    )
  }
})

test_that("permutation importance: reproducible, keeps the caller's RNG, shuffles groups as one", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  set.seed(5)
  a <- stats::runif(1)
  set.seed(5)
  imp <- ex$compute_permutation_importances()
  b <- stats::runif(1)
  expect_equal(a, b)
  e2 <- build_explainer(ex$model, ex$X, ex$y, type = "classifier", cats = titanic_cats)
  expect_equal(e2$compute_permutation_importances(), imp)
  expect_setequal(imp$Feature, names(ex$X_cats))
})
