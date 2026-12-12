test_that("compute_shap backends reconstruct model predictions additively", {
  d <- get_titanic_fare()
  X <- d$X_train[, c("Age", "PassengerClass", "Sex_male")]
  y <- d$y_train
  model <- lm(y ~ ., data = cbind(X, y = y))
  Xte <- d$X_test[1:15, c("Age", "PassengerClass", "Sex_male")]

  sv <- compute_shap(model, Xte, method = "linear")
  recon <- shapviz::get_baseline(sv) + rowSums(shapviz::get_shap_values(sv))
  expect_equal(as.numeric(recon), as.numeric(predict(model, Xte)), tolerance = 1e-8)
})

test_that("compute_shap ranger/randomForest backend reconstructs predicted probabilities", {
  skip_if_not_installed("randomForest")
  d <- get_titanic_survival()
  set.seed(1)
  model <- randomForest::randomForest(x = d$X_train, y = factor(d$y_train), ntree = 30)
  Xte <- d$X_test[1:15, ]

  sv <- compute_shap(model, Xte, method = "randomForest")
  recon <- shapviz::get_baseline(sv) + rowSums(shapviz::get_shap_values(sv))
  preds <- predict(model, Xte, type = "prob")[, 2]
  expect_equal(as.numeric(recon), as.numeric(preds), tolerance = 1e-8)
})

test_that("compute_shap guesses the right backend per model class", {
  skip_if_not_installed("xgboost")
  skip_if_not_installed("randomForest")
  d <- get_titanic_survival()
  xgb_model <- xgboost::xgb.train(
    params = list(objective = "binary:logistic"),
    data = xgboost::xgb.DMatrix(as.matrix(d$X_train), label = d$y_train),
    nrounds = 5
  )
  expect_equal(guess_shap_method(xgb_model), "xgboost")

  rf_model <- randomForest::randomForest(x = d$X_train, y = factor(d$y_train), ntree = 5)
  expect_equal(guess_shap_method(rf_model), "randomForest")

  lm_model <- lm(y ~ Age, data = data.frame(Age = d$X_train$Age, y = d$y_train))
  expect_equal(guess_shap_method(lm_model), "linear")
})
