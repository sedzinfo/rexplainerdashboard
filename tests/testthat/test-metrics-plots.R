test_that("threshold counts match a brute-force count, AUC matches the curve", {
  set.seed(3)
  p <- round(stats::runif(300), 2)
  y <- stats::rbinom(300, 1, p)
  cc <- compute_threshold_counts(p, y)
  for (k in seq_along(cc$thresholds)) {
    expect_equal(cc$tp[k], sum(p >= cc$thresholds[k] & y == 1))
    expect_equal(cc$fp[k], sum(p >= cc$thresholds[k] & y == 0))
  }
  fpr <- c(0, cc$fp / sum(y == 0))
  tpr <- c(0, cc$tp / sum(y == 1))
  trapezoid <- sum(diff(fpr) * (utils::head(tpr, -1) + utils::tail(tpr, -1)) / 2)
  expect_equal(trapezoid, compute_auc(y, p))
})

test_that("waterfall bars run from the base value to the prediction", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  idx <- mid_index(ex)
  cdf <- ex$get_contrib_df(index = idx, topx = 3)
  expect_equal(attr(cdf, "n_rest"), ex$n_features - 3)
  tr <- plotly::plotly_build(plot_contributions(cdf))$x$data[[1]]
  n <- length(tr$x)
  expect_equal(as.character(tr$y[n - 1]), paste0("other features (", ex$n_features - 3, ")"))
  expect_equal(tr$x[n], attr(cdf, "prediction"))
  expect_equal(tr$base[n - 1] + tr$x[n - 1], attr(cdf, "prediction"), tolerance = 1e-9)
  summary_df <- ex$get_contrib_summary_df(index = idx, topx = 3)
  expect_equal(summary_df$Reason[nrow(summary_df)], "Final prediction")
})

test_that("lift curve stays within 0-100%", {
  skip_if_not_installed("xgboost")
  fig <- plotly::plotly_build(xgb_classifier()$plot_lift_curve())
  for (tr in fig$x$data) {
    expect_true(max(tr$y) <= 100 && min(tr$y) >= 0)
  }
})

test_that("the missing-value fill is left out of dependence plots", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  tr <- plotly::plotly_build(ex$plot_dependence("Age"))$x$data[[1]]
  expect_false(any(tr$x == ex$na_fill))
  expect_equal(length(tr$x), sum(ex$X_cats$Age != ex$na_fill))
})

test_that("every plot method builds", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  idx <- ex$get_index_list()[2]
  figs <- list(
    ex$plot_importances(), ex$plot_importances("permutation"), ex$plot_shap_summary(),
    ex$plot_shap_summary(detailed = FALSE), ex$plot_dependence("Fare", color_col = "Age"),
    ex$plot_dependence("Sex"),
    ex$plot_dependence("Age", color_col = "Deck", highlight_index = idx),
    ex$plot_dependence("Fare", color_col = "Sex"), ex$plot_contributions(index = idx),
    ex$plot_pdp("Age", index = idx), ex$plot_pdp("Deck"), ex$plot_interactions("Sex"),
    ex$plot_interaction_dependence("Age", "Sex"), ex$plot_roc_auc(), ex$plot_pr_auc(),
    ex$plot_confusion_matrix(), ex$plot_precision(), ex$plot_lift_curve(),
    ex$plot_cumulative_precision(), ex$plot_classification(percentage = TRUE)
  )
  er <- xgb_regression()
  figs <- c(
    figs,
    list(
      er$plot_predicted_vs_actual(), er$plot_residuals(),
      er$plot_residuals(residuals = "log-ratio"), er$plot_y_vs_feature("Age"),
      er$plot_y_vs_feature("Deck", "difference"), er$plot_contributions(index = idx)
    )
  )
  for (fig in figs) {
    expect_s3_class(fig, "plotly")
    expect_no_warning(plotly::plotly_build(fig))
  }
})

test_that("large data is drawn as a sample that keeps the highlighted row", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  idx <- ex$get_index_list()[57]
  rows <- sample_plot_rows(ex$get_index_list(), 20, keep = idx)
  expect_true(idx %in% rows)
  expect_equal(length(rows), 21)
  fig <- plotly::plotly_build(ex$plot_dependence("Fare", highlight_index = idx, max_points = 20))
  expect_equal(length(fig$x$data[[1]]$x), 21)
  expect_false(anyNA(fig$x$data[[1]]$y))
  fig <- plotly::plotly_build(ex$plot_shap_summary(topx = 3, max_points = 20))
  expect_false(anyNA(fig$x$data[[1]]$x))
  expect_equal(length(fig$x$data[[1]]$x) + length(fig$x$data[[2]]$x %||% NULL), 3 * 20)
})
