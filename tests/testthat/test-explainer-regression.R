test_that("RegressionExplainer computes sane metrics/residuals/contributions on titanic demo data", {
  skip_if_not_installed("xgboost")
  d <- get_titanic_fare()
  dtrain <- xgboost::xgb.DMatrix(data = as.matrix(d$X_train), label = d$y_train)
  model <- xgboost::xgb.train(
    params = list(objective = "reg:squarederror", max_depth = 3, eta = 0.3),
    data = dtrain, nrounds = 30
  )
  exp <- build_explainer(model, d$X_test, d$y_test,
    type = "regression", cats = titanic_cats,
    descriptions = feature_descriptions
  )

  expect_s3_class(exp, "RegressionExplainer")

  m <- exp$compute_metrics()
  expect_true(m$rmse > 0)
  expect_equal(m$rmse, sqrt(m$mse), tolerance = 1e-9)
  expect_equal(exp$residuals, exp$y - exp$preds)

  idx <- exp$get_index_list()[1]
  cdf <- exp$get_contrib_df(index = idx)
  base <- attr(cdf, "base_value")
  expect_equal(base + sum(cdf$Contribution), exp$preds[1], tolerance = 1e-6)

  pdp <- exp$compute_pdp_df("Age", sample = 50, n_grid_points = 5)
  expect_equal(length(pdp$grid), length(pdp$pdp))
})
