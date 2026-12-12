test_that("ClassifierExplainer: sane metrics, importances and contributions on titanic data", {
  skip_if_not_installed("xgboost")
  d <- get_titanic_survival()
  dtrain <- xgboost::xgb.DMatrix(data = as.matrix(d$X_train), label = d$y_train)
  model <- xgboost::xgb.train(
    params = list(objective = "binary:logistic", max_depth = 3, eta = 0.3),
    data = dtrain, nrounds = 25
  )
  exp <- build_explainer(model, d$X_test, d$y_test,
    type = "classifier",
    labels = c("Not survived", "Survived"), cats = titanic_cats,
    descriptions = feature_descriptions
  )

  expect_s3_class(exp, "ClassifierExplainer")
  expect_equal(exp$pos_label_str, "Survived")

  m <- exp$compute_metrics(cutoff = 0.5)
  expect_true(m$accuracy > 0.6 && m$accuracy <= 1)
  expect_true(m$roc_auc > 0.7 && m$roc_auc <= 1)

  imp <- exp$get_mean_abs_shap_df()
  expect_true("Sex" %in% imp$Feature) # onehot Sex_* columns should be merged into one row
  expect_true(all(imp$MeanAbsShap >= 0))
  expect_true(imp$MeanAbsShap[1] == max(imp$MeanAbsShap)) # sorted descending

  idx <- exp$get_index_list()[1]
  cdf <- exp$get_contrib_df(index = idx)
  base <- attr(cdf, "base_value")
  # shap contributions + base value must reconstruct the model's margin
  # prediction for that row (standard additive-SHAP guarantee)
  margin_pred <- log(exp$get_pred_probas()[1] / (1 - exp$get_pred_probas()[1]))
  expect_equal(base + sum(cdf$Contribution), margin_pred, tolerance = 1e-6)

  cm <- exp$compute_confusion_matrix(cutoff = 0.5)
  expect_equal(sum(cm), nrow(d$X_test))
})

test_that("get_tree_predictions and decision paths work for an xgboost classifier", {
  skip_if_not_installed("xgboost")
  d <- get_titanic_survival()
  dtrain <- xgboost::xgb.DMatrix(data = as.matrix(d$X_train), label = d$y_train)
  model <- xgboost::xgb.train(
    params = list(objective = "binary:logistic", max_depth = 3, eta = 0.3),
    data = dtrain, nrounds = 10
  )
  exp <- build_explainer(model, d$X_test, d$y_test, type = "classifier", cats = titanic_cats)
  idx <- exp$get_index_list()[1]

  tp <- get_tree_predictions(exp, index = idx)
  expect_equal(nrow(tp), 10)
  expect_equal(tp$prediction[10], exp$get_pred_probas()[1], tolerance = 1e-6)

  path <- get_decisionpath_df(exp, tree_idx = 1, index = idx)
  expect_true(nrow(path) >= 1)
  expect_equal(utils::tail(path$Feature, 1), "Leaf")
})
