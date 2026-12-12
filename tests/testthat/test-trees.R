test_that("per-tree predictions average to the forest's prediction", {
  skip_if_not_installed("randomForest")
  skip_if_not_installed("ranger")
  for (ex in list(rf_classifier(), ranger_classifier())) {
    idx <- mid_index(ex)
    i <- ex$get_idx(idx)
    for (pl in 1:2) {
      tp <- get_tree_predictions(ex, index = idx, pos_label = pl)
      expect_equal(mean(tp$prediction), unname(ex$get_pred_probas(pl)[i]), tolerance = 1e-6)
    }
  }
})

test_that("the last boosting round predicts what the model predicts", {
  skip_if_not_installed("xgboost")
  ex <- xgb_multiclass()
  idx <- ex$get_index_list()[1]
  for (pl in seq_along(ex$labels)) {
    tp <- get_tree_predictions(ex, index = idx, pos_label = pl)
    expect_equal(nrow(tp), 10)
    expect_equal(utils::tail(tp$prediction, 1), unname(ex$get_pred_probas(pl)[1]), tolerance = 1e-6)
  }
})

test_that("decision paths end in a leaf for every backend", {
  skip_if_not_installed("xgboost")
  skip_if_not_installed("randomForest")
  skip_if_not_installed("ranger")
  for (ex in list(xgb_classifier(), rf_classifier(), ranger_classifier(), xgb_multiclass())) {
    idx <- ex$get_index_list()[2]
    path <- get_decisionpath_df(ex, tree_idx = 2, index = idx)
    expect_equal(utils::tail(path$Feature, 1), "Leaf")
    expect_true(all(path$Direction[-nrow(path)] %in% c("<", ">=", "<=", ">", "missing")))
    net <- build_tree_network(ex, tree_idx = 2, index = idx)
    expect_equal(nrow(net$edges), nrow(net$nodes) - 1)
    expect_equal(sum(net$nodes$color == "#f47230"), nrow(path))
    expect_equal(nrow(get_decisionpath_summary_df(ex, tree_idx = 2, index = idx)), nrow(path))
  }
})

test_that("a single tree's path gives that tree's own prediction", {
  skip_if_not_installed("ranger")
  ex <- ranger_classifier()
  idx <- mid_index(ex)
  tree1 <- get_tree_predictions(ex, index = idx)$prediction[1]
  expect_equal(utils::tail(get_decisionpath_df(ex, 1, index = idx)$LeafValue, 1), tree1)
})

test_that("xgboost follows the Missing branch for a missing value", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  row <- ex$get_X_row(index = ex$get_index_list()[2])
  row[] <- NA_real_
  path <- get_decisionpath_df(ex, tree_idx = 1, X_row = row)
  tt <- get_tree_table(ex, 1)
  expect_equal(path$Direction[1], "missing")
  expect_equal(path$NodeID[2], tt$missing[1])
})

test_that("lightgbm: tree predictions, paths and SHAP", {
  skip_if_not_installed("lightgbm")
  ex <- lgb_classifier()
  idx <- ex$get_index_list()[2]
  tp <- get_tree_predictions(ex, index = idx)
  expect_equal(utils::tail(tp$prediction, 1), unname(ex$get_pred_probas()[2]), tolerance = 1e-6)
  path <- get_decisionpath_df(ex, 1, index = idx)
  raw1 <- stats::predict(ex$model, as.matrix(ex$X[2, , drop = FALSE]), num_iteration = 1, type = "raw")
  expect_equal(utils::tail(path$LeafValue, 1), as.numeric(raw1), tolerance = 1e-6)
  cdf <- ex$get_contrib_df(index = idx)
  expect_equal(attr(cdf, "prediction"), stats::qlogis(unname(ex$get_pred_probas()[2])), tolerance = 1e-6)
})

test_that("get_n_trees counts boosting rounds", {
  skip_if_not_installed("xgboost")
  expect_equal(get_n_trees(xgb_multiclass()$model), 10)
  expect_error(get_n_trees(stats::lm(dist ~ speed, data = cars)), "Not a supported")
})
