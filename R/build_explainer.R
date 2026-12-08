##########################################################################################
# BUILD EXPLAINER
##########################################################################################
#' Build a ClassifierExplainer or RegressionExplainer for a fitted model
#'
#' The R equivalent of Python's `ClassifierExplainer()`/`RegressionExplainer()`
#' auto-detecting the tree backend at runtime: this factory inspects the
#' fitted model's class and constructs the right R6 subclass directly.
#'
#' @param model a fitted model (xgb.Booster, lgb.Booster, ranger, randomForest,
#'   lm/glm, or anything else exposing a `predict()` method; for other model
#'   classes pass `predict_fn`)
#' @param X data.frame of encoded feature columns the model was trained on
#' @param y optional response vector (needed for performance metrics and
#'   permutation importances)
#' @param type "classifier" or "regression"
#' @param labels for classifiers: character vector of class labels, in the
#'   same order as `sort(unique(y))` by default
#' @param cats one-hot groups shown as one categorical feature: a named list
#'   such as `list(Sex = c("Sex_female", "Sex_male"))`, or plain prefixes such
#'   as `c("Sex", "Deck")`
#' @param ... passed on to [ClassifierExplainer]/[RegressionExplainer]$new()
#'   (e.g. `shap`, `X_background`, `descriptions`, `pos_label`, `target`,
#'   `units`, `index_name`, `na_fill`, `predict_fn`)
#' @return a `ClassifierExplainer` or `RegressionExplainer` R6 object
#' @export
build_explainer<-function(model,X,y=NULL,type=c("classifier","regression"),labels=NULL,cats=NULL,
                          ...) {
  type<-match.arg(type)
  if(identical(type,"classifier"))
    return(ClassifierExplainer$new(model,X,y,labels=labels,cats=cats,...))
  result<-RegressionExplainer$new(model,X,y,cats=cats,...)
  return(result)
}
