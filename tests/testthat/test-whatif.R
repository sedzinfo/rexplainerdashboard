##########################################################################################
# EXPECT WHATIF MATCHES STORED
##########################################################################################
expect_whatif_matches_stored <- function(ex, idx) {
  stored <- ex$get_contrib_df(index = idx)
  whatif <- ex$get_contrib_df(X_row = ex$get_X_row(index = idx))
  expect_equal(attr(whatif, "base_value"), attr(stored, "base_value"), tolerance = 1e-6)
  result <- expect_equal(whatif$Contribution, stored$Contribution, tolerance = 1e-6)
  return(result)
}

test_that("a what-if row is explained against the background, as a stored row", {
  skip_if_not_installed("randomForest")
  expect_whatif_matches_stored(rf_classifier(), mid_index(rf_classifier()))
})

test_that("what-if rows: ranger, linear and kernel SHAP", {
  skip_if_not_installed("ranger")
  expect_whatif_matches_stored(ranger_classifier(), mid_index(ranger_classifier()))
  expect_whatif_matches_stored(lm_regression(), lm_regression()$get_index_list()[3])
  ex <- glm_classifier()
  idx <- ex$get_index_list()[2]
  whatif <- ex$get_contrib_df(X_row = ex$get_X_row(index = idx))
  expect_equal(attr(whatif, "prediction"), unname(ex$get_pred_probas()[2]), tolerance = 1e-6)
})

test_that("the what-if editor rebuilds the encoded row exactly", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  for (idx in ex$get_index_list()[2:6]) {
    row <- ex$get_X_row(index = idx)
    rebuilt <- expand_cats_row(ex$get_X_cats_row(index = idx), ex)
    expect_equal(unlist(rebuilt), unlist(row), ignore_attr = TRUE)
  }
  # an emptied number input becomes the missing-value fill
  row_cats <- ex$get_X_cats_row(index = ex$get_index_list()[2])
  row_cats$Age <- NA
  expect_equal(expand_cats_row(row_cats, ex)$Age, ex$na_fill)
})
