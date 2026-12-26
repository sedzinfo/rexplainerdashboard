##########################################################################################
# BUILD EXPLAINER
##########################################################################################
#' @title Build an explainer
#' @description Builds a `ClassifierExplainer` or `RegressionExplainer` for a fitted model.
#' @details The R counterpart of the Python `ClassifierExplainer()` and `RegressionExplainer()`:
#'   the class comes from `type`, and the SHAP method from the class of the model.
#' @param model a fitted model: xgb.Booster, lgb.Booster, ranger, randomForest, lm or glm, or any
#'   other model with a `predict()` method; for other model classes pass `predict_fn`
#' @param X data frame of the encoded features the model was trained on
#' @param y observed outcome, optional; the performance views and the permutation importances
#'   need it
#' @param type "classifier" or "regression"
#' @param labels names of the classes in the order of `sort(unique(y))` (classifiers)
#' @param cats one-hot groups shown as one feature: a named list such as
#'   `list(Sex=c("Sex_female","Sex_male"))`, or prefixes such as `c("Sex","Deck")`
#' @param ... passed on to `ClassifierExplainer$new()` or `RegressionExplainer$new()`: `shap`,
#'   `X_background`, `descriptions`, `pos_label`, `target`, `units`, `index_name`, `na_fill` or
#'   `predict_fn`
#' @return a `ClassifierExplainer` or `RegressionExplainer`
#' @export
#' @examples
#' d <- get_titanic_survival()
#' cols <- c("Age", "Fare", "PassengerClass", "Sex_female", "Sex_male")
#' model <- stats::glm(y ~ Age + Fare + PassengerClass + Sex_female,
#'   data = cbind(d$X_train[, cols], y = d$y_train),
#'   family = stats::binomial()
#' )
#' explainer <- build_explainer(
#'   model = model,
#'   X = d$X_test[1:50, cols],
#'   y = d$y_test[1:50],
#'   type = "classifier",
#'   labels = c("Not survived", "Survived"),
#'   cats = c("Sex"),
#'   target = "Survival"
#' )
#' explainer$get_contrib_df(index = explainer$get_index(idx = 1))
build_explainer <- function(model, X, y = NULL, type = c("classifier", "regression"), labels = NULL, cats = NULL,
                            ...) {
  type <- match.arg(type)
  if (identical(type, "classifier")) {
    return(ClassifierExplainer$new(model, X, y, labels = labels, cats = cats, ...))
  }
  result <- RegressionExplainer$new(model, X, y, cats = cats, ...)
  return(result)
}
