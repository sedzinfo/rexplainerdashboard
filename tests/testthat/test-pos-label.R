test_that("SHAP values follow pos_label: binary log-odds model mirrors the other class", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  idx <- mid_index(ex)
  s2 <- ex$get_shap_values_df(pos_label = "Survived")
  s1 <- ex$get_shap_values_df(pos_label = "Not survived")
  expect_equal(as.matrix(s1), -as.matrix(s2))
  expect_equal(ex$get_shap_base_value(1), -ex$get_shap_base_value(2))

  i <- ex$get_idx(idx)
  for (pl in 1:2) {
    cdf <- ex$get_contrib_df(index = idx, pos_label = pl)
    expect_equal(attr(cdf, "base_value") + sum(cdf$Contribution),
      stats::qlogis(ex$get_pred_probas(pl)[i]),
      tolerance = 1e-6
    )
  }
})

test_that("SHAP values follow pos_label: binary probability model gives 1 - baseline", {
  skip_if_not_installed("randomForest")
  ex <- rf_classifier()
  idx <- mid_index(ex)
  i <- ex$get_idx(idx)
  expect_equal(ex$get_shap_base_value(1), 1 - ex$get_shap_base_value(2))
  for (pl in c("Not survived", "Survived")) {
    cdf <- ex$get_contrib_df(index = idx, pos_label = pl)
    expect_equal(attr(cdf, "prediction"), unname(ex$get_pred_probas(pl)[i]), tolerance = 1e-8)
  }
})

test_that("passing pos_label does not change the explainer", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  before <- ex$pos_label
  ex$get_contrib_df(index = ex$get_index_list()[1], pos_label = 1)
  ex$compute_metrics(pos_label = 1)
  ex$compute_pdp_df("Age", pos_label = 1, sample = 20, n_grid_points = 3)
  expect_equal(ex$pos_label, before)
})

test_that("multiclass xgboost: each class's contributions add up to its margin", {
  skip_if_not_installed("xgboost")
  ex <- xgb_multiclass()
  idx <- ex$get_index_list()[1]
  margin <- stats::predict(ex$model, as.matrix(ex$X[1, , drop = FALSE]), outputmargin = TRUE)
  for (pl in seq_along(ex$labels)) {
    cdf <- ex$get_contrib_df(index = idx, pos_label = pl)
    expect_equal(attr(cdf, "prediction"), as.numeric(margin)[pl], tolerance = 1e-5)
  }
  expect_equal(rowSums(ex$pred_probas_raw), rep(1, nrow(ex$X)), tolerance = 1e-6, ignore_attr = TRUE)
  expect_true(ex$compute_metrics(pos_label = "Cherbourg")$roc_auc > 0.5)
  cm <- ex$compute_confusion_matrix(binary = FALSE)
  expect_equal(dim(cm), c(3, 3))
  expect_equal(sum(cm), nrow(ex$X))
  expect_equal(sum(diag(cm)) / sum(cm), mean(max.col(ex$pred_probas_raw, ties.method = "first") - 1 == ex$y))
  expect_no_warning(plotly::plotly_build(ex$plot_confusion_matrix(binary = FALSE)))
})

test_that("classifier without y works for predictions and SHAP", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  e <- build_explainer(ex$model, ex$X, NULL, type = "classifier", cats = titanic_cats)
  expect_equal(e$labels, c("0", "1"))
  expect_equal(e$pos_label, 2)
  expect_equal(e$get_pred_probas(), ex$get_pred_probas())
  expect_error(e$compute_metrics(), "observed outcome")
  expect_false("model_summary" %in% get_default_tabs(e))
})

test_that("a ranger classification forest without probabilities is refused", {
  skip_if_not_installed("ranger")
  d <- surv_data()
  model <- ranger::ranger(x = d$X_train, y = factor(d$y_train), num.trees = 5, num.threads = 1)
  expect_error(build_explainer(model, d$X_test, d$y_test, type = "classifier"), "probability = TRUE")
})
