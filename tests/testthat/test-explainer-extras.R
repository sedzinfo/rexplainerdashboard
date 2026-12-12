# Explainer features added after the comparison with Python 0.5.8 (TODO.md section 8):
# rows from functions, SHAP values set from outside, chosen metrics, cross-validation and filters.

##########################################################################################
# GLM PARTS
##########################################################################################
# a fresh small glm classifier: the tests below change the explainer, so not the cached one
glm_parts <- function(n = 40) {
  d <- surv_data()
  cols <- c("Age", "PassengerClass", "Sex_male", "Fare")
  model <- stats::glm(y ~ ., data = cbind(d$X_train[cols], y = d$y_train), family = stats::binomial)
  ex <- build_explainer(model, d$X_test[seq_len(n), cols], d$y_test[seq_len(n)], type = "classifier")
  result <- list(d = d, cols = cols, model = model, ex = ex)
  return(result)
}

test_that("rows of set_X_row_func() work like stored rows", {
  g <- glm_parts()
  ex <- g$ex
  extra <- g$d$X_test[41, g$cols]
  ex$set_index_exists_func(function(index) identical(index, "extra"))
  ex$set_X_row_func(function(index) extra[, rev(g$cols)])
  ex$set_y_func(function(index) g$d$y_test[41])
  expect_equal(ex$check_index(c(ex$get_index(1), "extra", "nobody")), c(TRUE, TRUE, FALSE))
  expect_equal(names(ex$get_X_row(index = "extra")), g$cols)
  expect_equal(ex$get_y(index = "extra"), g$d$y_test[41])
  p <- predict_model(g$model, extra)
  expect_equal(ex$get_prediction(index = "extra"), p, tolerance = 1e-8)
  expect_equal(ex$get_prediction(index = ex$get_index(2)), unname(ex$get_pred_probas()[2]))
  res <- ex$get_prediction_result_df(index = "extra")
  expect_equal(res$Probability[2], round(p, 3))
  expect_equal(sum(res$Observed == "*"), 1)
  # kernel SHAP of the row adds up to its prediction
  cdf <- ex$get_contrib_df(index = "extra")
  expect_equal(attr(cdf, "base_value") + sum(cdf$Contribution), p, tolerance = 1e-6)
  pdp <- ex$compute_pdp_df("Age", index = "extra", n_grid_points = 3, sample = 10)
  expect_length(pdp$highlight, length(pdp$grid))
  expect_error(ex$get_X_row(index = "nobody"), "not found")
  expect_error(ex$get_y(index = "nobody"), "not found")
  ex$set_index_list_func(function() c(rownames(ex$X)[1:2], "extra"))
  expect_equal(ex$get_index_list(), c(rownames(ex$X)[1:2], "extra"))
  ex$set_X_row_func(function(index) extra[, 1:2])
  expect_error(ex$get_X_row(index = "extra"), "columns of X")
  expect_error(ex$set_y_func(func = "no function"), "function")
})

test_that("set_index_list_func() is read once until reset_index_list()", {
  ex <- glm_parts(n = 10)$ex
  n_calls <- 0
  ex$set_index_list_func(function() {
    n_calls <<- n_calls + 1
    c("a", "b")
  })
  expect_equal(ex$get_index_list(), c("a", "b"))
  expect_equal(ex$get_index_list(), c("a", "b"))
  expect_equal(n_calls, 1)
  expect_true(ex$check_index("b"))
  ex$reset_index_list()
  invisible(ex$get_index_list())
  expect_equal(n_calls, 2)
})

test_that("set_shap_values and set_shap_interaction_values replace the computed values", {
  d <- fare_data()
  cols <- c("Age", "PassengerClass", "Sex_male")
  model <- stats::lm(y ~ ., data = cbind(d$X_train[cols], y = d$y_train))
  ex <- build_explainer(model, d$X_test[1:50, cols], d$y_test[1:50], type = "regression")
  S <- shapviz::get_shap_values(ex$shap)
  invisible(ex$get_shap_values_df_cats())
  ex$set_shap_values(base_value = 1, shap_values = 2 * S)
  expect_equal(unname(as.matrix(ex$get_shap_values_df())), unname(2 * S))
  expect_equal(unname(as.matrix(ex$get_shap_values_df_cats())), unname(2 * S))
  expect_equal(ex$get_shap_base_value(), 1)
  expect_error(ex$set_shap_values(base_value = 1, shap_values = S[, 1:2]), "columns")
  expect_error(ex$set_shap_values(base_value = c(1, 2), shap_values = S), "one number")
  expect_false(ex$check_interactions_available())
  A <- array(0, dim = c(50, 3, 3))
  A[, 1, 2] <- 0.5
  A[, 2, 1] <- 0.5
  ex$set_shap_interaction_values(shap_interaction_values = A)
  expect_true(ex$check_interactions_available())
  expect_equal(ex$get_interactions_df(col = "Age")$Feature[1], "PassengerClass")
  expect_error(
    ex$set_shap_interaction_values(shap_interaction_values = array(0, dim = c(2, 2, 2))),
    "array"
  )
  exc <- glm_parts()$ex
  Sc <- shapviz::get_shap_values(exc$shap)
  b <- exc$get_shap_base_value(pos_label = 2)
  exc$set_shap_values(base_value = c(1 - b, b), shap_values = list(-Sc, Sc))
  expect_s3_class(exc$shap, "mshapviz")
  expect_equal(unname(as.matrix(exc$get_shap_values_df(pos_label = 1))), unname(-Sc))
  expect_equal(exc$get_shap_base_value(pos_label = 1), 1 - b)
  expect_error(exc$set_shap_values(base_value = 1, shap_values = list(Sc)), "each of the 2 classes")
})

test_that("show_metrics picks, renames and adds metrics", {
  ex <- glm_classifier()
  all <- ex$compute_metrics(cutoff = 0.5)
  acc <- function(y, p, cutoff, pos_label) {
    is_pos <- y == sort(unique(y))[pos_label]
    return(mean((p[, pos_label] >= cutoff) == is_pos))
  }
  m <- ex$compute_metrics(
    cutoff = 0.5,
    show_metrics = list("f1",
      AUC = "roc_auc", err = function(y, p) mean(y != p),
      auc = function(y, p, cutoff) compute_auc(y, p), acc = acc
    )
  )
  expect_equal(names(m), c("f1", "AUC", "err", "auc", "acc"))
  expect_equal(m$f1, all$f1)
  expect_equal(m$AUC, all$roc_auc)
  expect_equal(m$err, 1 - all$accuracy)
  expect_equal(m$auc, all$roc_auc)
  expect_equal(m$acc, all$accuracy)
  expect_named(ex$compute_metrics(show_metrics = list(function(y, p) 1)), "custom_1")
  expect_error(ex$compute_metrics(show_metrics = "auc"), "Unknown metric")
  tab <- ex$report_metrics(show_metrics = list("accuracy", own = function(y, p) 0.5))
  expect_equal(tab$Metric, c("accuracy", "own"))
  expect_equal(tab$Description[2], "Metric of your own")
  reg <- lm_regression()
  mr <- reg$compute_metrics(show_metrics = list("rmse", max_error = function(y, p) max(abs(y - p))))
  expect_equal(mr$max_error, max(abs(reg$y - reg$preds)))
  expect_equal(reg$report_metrics(show_metrics = "r2")$Metric, "r2")
})

test_that("permutation_metric scores the permutation importances", {
  d <- fare_data()
  cols <- c("Age", "PassengerClass", "Sex_male")
  model <- stats::lm(y ~ ., data = cbind(d$X_train[cols], y = d$y_train))
  X <- d$X_test[1:80, cols]
  y <- d$y_test[1:80]
  r2 <- function(y, p) 1 - sum((y - p)^2) / sum((y - mean(y))^2)
  ex <- build_explainer(model, X, y, type = "regression")
  ex_r2 <- build_explainer(model, X, y, type = "regression", permutation_metric = r2)
  expect_equal(
    ex_r2$compute_permutation_importances(n_repeats = 2),
    ex$compute_permutation_importances(n_repeats = 2)
  )
  ex_flat <- build_explainer(model, X, y, type = "regression", permutation_metric = function(y, p) 1)
  expect_true(all(ex_flat$compute_permutation_importances(n_repeats = 2)$Importance == 0))
  expect_error(build_explainer(model, X, y, type = "regression", permutation_metric = "r2"), "function")
})

test_that("cv averages the metrics and importances over refitted folds", {
  d <- fare_data()
  cols <- c("Age", "PassengerClass", "Sex_male")
  X <- d$X_train[cols]
  y <- d$y_train
  fit <- function(X, y) stats::lm(y ~ ., data = cbind(X, y = y))
  n_fits <- 0
  fit_count <- function(X, y) {
    n_fits <<- n_fits + 1
    return(fit(X, y))
  }
  ex <- build_explainer(fit(X, y), X, y, type = "regression", cv = 3, fit_fn = fit_count)
  m <- ex$compute_metrics()
  expect_equal(n_fits, 3)
  folds <- run_with_seed(1, generate_cv_folds(y, 3))
  by_hand <- mean(vapply(1:3, function(k) {
    p <- predict_model(fit(X[folds != k, ], y[folds != k]), X[folds == k, ])
    sqrt(mean((y[folds == k] - p)^2))
  }, numeric(1)))
  expect_equal(m$rmse, by_hand)
  imp <- ex$compute_permutation_importances(n_repeats = 2)
  expect_equal(n_fits, 3)
  expect_setequal(imp$Feature, cols)
  expect_error(build_explainer(fit(X, y), X, y, type = "regression", cv = 3), "fit_fn")
  expect_error(build_explainer(fit(X, y), X, NULL, type = "regression", cv = 3, fit_fn = fit), "outcome")
  g <- glm_parts(n = 120)
  fit_glm <- function(X, y) stats::glm(y ~ ., data = cbind(X, y = y), family = stats::binomial)
  exc <- build_explainer(g$model, g$ex$X, g$ex$y, type = "classifier", cv = 4, fit_fn = fit_glm)
  mc <- exc$compute_metrics(show_metrics = list("roc_auc", err = function(y, p) mean(y != p)))
  expect_true(mc$roc_auc > 0.5 && mc$roc_auc <= 1)
  expect_true(mc$err >= 0 && mc$err <= 1)
  # stratified folds: each class spread evenly
  sf <- generate_cv_folds(y = rep(c(0, 1), c(30, 10)), k = 5, stratify = TRUE)
  expect_true(all(table(sf[31:40]) == 2))
})

test_that("cats_notencoded names the rows without a level", {
  X <- data.frame(a = c(1, 2, 3, 4, 5), g_x = c(1, 0, 0, 0, 1), g_y = c(0, 1, 0, 0, 0))
  y <- c(1, 2, 3, 5, 4)
  model <- stats::lm(y ~ ., data = cbind(X, y = y))
  ex <- build_explainer(model, X, y, type = "regression", cats = c("g"), cats_notencoded = list(g = "none"))
  expect_equal(as.character(ex$X_cats$g), c("x", "y", "none", "none", "x"))
  expect_equal(levels(ex$X_cats$g), c("x", "y", "none"))
  expect_true("none" %in% ex$compute_pdp_df("g")$grid)
  Xs <- set_feature_value(X, "g", "none", ex$cats)
  expect_equal(sum(Xs[c("g_x", "g_y")]), 0)
  plain <- build_explainer(model, X, y, type = "regression", cats = c("g"))
  expect_true(is.na(plain$X_cats$g[3]))
  expect_error(build_explainer(model, X, y,
    type = "regression", cats = c("g"),
    cats_notencoded = list(h = "none")
  ), "not in cats")
})

test_that("shap_kwargs reach the SHAP backend", {
  d <- fare_data()
  cols <- c("Age", "PassengerClass")
  model <- stats::lm(y ~ ., data = cbind(d$X_train[cols], y = d$y_train))
  X <- d$X_test[1:20, cols]
  ex <- build_explainer(model, X, d$y_test[1:20],
    type = "regression", shap = "kernel",
    shap_kwargs = list(bg_X = X[1:5, ])
  )
  expect_equal(ex$get_shap_base_value(), mean(predict_model(model, X[1:5, ])))
})

test_that("compute_memory_usage lists the parts of the explainer", {
  ex <- glm_classifier()
  invisible(ex$preds)
  mu <- ex$compute_memory_usage()
  expect_named(mu, c("property", "type", "bytes", "size"))
  expect_true(all(c("model", "X") %in% mu$property))
  expect_false(is.unsorted(rev(mu$bytes)))
  expect_true(all(ex$compute_memory_usage(cutoff = 1e4)$bytes > 1e4))
})

test_that("get_random_index filters by percentile, residuals and features", {
  ex <- glm_classifier()
  pc <- ex$get_pred_percentiles()
  expect_true(all(pc > 0 & pc <= 1))
  expect_equal(max(pc), 1)
  for (i in 1:5) {
    idx <- ex$get_random_index(pred_percentile_min = 0.9)
    expect_true(pc[ex$get_idx(idx)] >= 0.9)
  }
  idx <- ex$get_random_index(feature_filters = list(Sex_male = 1, Age = list(min = 40)))
  expect_equal(ex$X[idx, "Sex_male"], 1)
  expect_true(ex$X[idx, "Age"] >= 40)
  expect_equal(ex$X[ex$get_random_index(feature_filters = list(Age = NA)), "Age"], -999)
  expect_error(ex$get_random_index(feature_filters = list(Age = list(min = 1000))), "No observations")
  expect_error(ex$get_random_index(feature_filters = list(Nope = 1)), "unknown feature")
  reg <- lm_regression()
  idx <- reg$get_random_index(abs_residuals_min = 50)
  expect_true(reg$abs_residuals[reg$get_idx(idx)] >= 50)
  idx <- reg$get_random_index(residuals_max = -10, pred_min = 20)
  expect_true(reg$residuals[reg$get_idx(idx)] <= -10)
  X <- data.frame(Age = c(20, 35, -999, 50), Sex = factor(c("male", "female", "female", "male")))
  expect_equal(
    check_feature_filters(X, list(Age = list(min = 30), Sex = "male"), na_fill = -999),
    c(FALSE, FALSE, FALSE, TRUE)
  )
  expect_equal(check_feature_filters(X, list(Age = c(20, NA)), na_fill = -999), c(TRUE, FALSE, TRUE, FALSE))
  expect_error(check_feature_filters(X, list(Sex = list(min = 1))), "numeric")
})

test_that("compute_pdp_df leaves na_fill out with drop_na", {
  ex <- glm_classifier()
  pdp <- ex$compute_pdp_df("Age", sample = NULL, n_grid_points = 5)
  expect_false(-999 %in% pdp$grid)
  expect_equal(nrow(pdp$ice), sum(ex$X$Age != -999))
  pdp_na <- ex$compute_pdp_df("Age", sample = NULL, n_grid_points = 5, drop_na = FALSE)
  expect_true(-999 %in% pdp_na$grid)
  expect_equal(nrow(pdp_na$ice), nrow(ex$X))
})
