##########################################################################################
# PREDICT MODEL
##########################################################################################
#' @title Predict with a fitted model
#' @description Predicts with any of the supported models in the form the explainers use.
#' @details It gives numbers for regression, the probability of the second class for binary
#'   xgboost, lightgbm and glm models, and a matrix with one probability column per class for
#'   randomForest, ranger probability forests and multiclass boosters. For any other model class,
#'   pass your own `predict_fn=function(model,X)` to [build_explainer()].
#' @param m a fitted model
#' @param X data frame of encoded features
#' @return numeric vector, or matrix with one column per class
#' @importFrom stats predict
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' p <- predict_model(m = explainer$model, X = explainer$X)
#' head(p)
predict_model <- function(m, X) {
  if (inherits(m, c("xgb.Booster", "lgb.Booster"))) {
    p <- stats::predict(m, as.matrix(X))
    return(if (is.matrix(p)) p else as.numeric(p))
  }
  if (inherits(m, "ranger")) {
    p <- stats::predict(m, X)$predictions
    return(if (is.matrix(p)) p else as.numeric(p))
  }
  if (inherits(m, "randomForest")) {
    if (identical(m$type, "classification")) {
      return(stats::predict(m, X, type = "prob"))
    }
    return(as.numeric(stats::predict(m, X)))
  }
  result <- as.numeric(stats::predict(m, X, type = "response"))
  return(result)
}

##########################################################################################
# GUESS SHAP METHOD
##########################################################################################
#' @title Guess the SHAP method
#' @description Guesses the SHAP method that fits the class of a model.
#' @details It follows the `guess_shap()` table of the Python library: tree models get exact tree
#'   SHAP, linear models with an identity link exact linear SHAP, and any other model kernel SHAP,
#'   which is slower.
#' @param model a fitted model
#' @return "xgboost", "lightgbm", "ranger", "randomForest", "linear" or "kernel"
#' @keywords internal
#' @examples
#' model <- stats::lm(mpg ~ wt, data = mtcars)
#' rexplainerdashboard:::guess_shap_method(model = model)
guess_shap_method <- function(model) {
  if (inherits(model, "xgb.Booster")) {
    return("xgboost")
  }
  if (inherits(model, "lgb.Booster")) {
    return("lightgbm")
  }
  if (inherits(model, "ranger")) {
    return("ranger")
  }
  if (inherits(model, "randomForest")) {
    return("randomForest")
  }
  if (inherits(model, "glm")) {
    is_identity <- identical(model$family$family, "gaussian") && identical(model$family$link, "identity")
    return(if (is_identity) "linear" else "kernel")
  }
  if (inherits(model, "lm")) {
    return("linear")
  }
  result <- "kernel"
  return(result)
}

##########################################################################################
# GET SHAP OUTPUT SCALE
##########################################################################################
#' @title Get the scale of the SHAP values
#' @description Gets the scale that the SHAP values of a method are on.
#' @details Boosters explain the raw margin, log-odds for classifiers; the other methods explain
#'   the output of `predict_fn`.
#' @param method SHAP method, see [compute_shap()]
#' @param is_classifier `TRUE` for a classifier
#' @return "raw", "logodds" or "probability"
#' @keywords internal
#' @examples
#' rexplainerdashboard:::get_shap_output_scale(
#'   method = "xgboost",
#'   is_classifier = TRUE
#' )
#' rexplainerdashboard:::get_shap_output_scale(
#'   method = "kernel",
#'   is_classifier = TRUE
#' )
get_shap_output_scale <- function(method, is_classifier) {
  if (!is_classifier) {
    return("raw")
  }
  result <- if (method %in% c("xgboost", "lightgbm")) "logodds" else "probability"
  return(result)
}

##########################################################################################
# COMPUTE SHAP
##########################################################################################
#' @title Compute SHAP values
#' @description Computes the SHAP values of a fitted model with the method that fits it.
#' @param model a fitted model: xgb.Booster, lgb.Booster, ranger, randomForest, lm or glm, or any
#'   other model through kernel SHAP
#' @param X data frame of encoded features
#' @param X_background reference data: the tree covers of ranger and randomForest, the means of a
#'   linear model and the background of kernel SHAP; `NULL` for `X` (kernel SHAP: 50 evenly spaced
#'   rows of `X`); pass it when `X` is one what-if row
#' @param method "guess", "xgboost", "lightgbm", "ranger", "randomForest", "linear" or "kernel"
#' @param pred_wrapper `function(model,newdata)` that gives the predictions to explain, a vector or
#'   a matrix with one column per class; `NULL` for [predict_model()]
#' @param interactions also compute SHAP interaction values (xgboost, ranger and randomForest)
#' @param unified ranger or randomForest: the model unified by `treeshap::ranger.unify()` or
#'   `treeshap::randomForest.unify()` on `X_background`, so it is not unified again
#' @param shap_kwargs named list of extra arguments: of `kernelshap::kernelshap()` for kernel SHAP,
#'   such as `list(exact=FALSE)`, or of the `predict()` of xgboost and lightgbm, such as
#'   `list(approxcontrib=TRUE)` for quicker approximate xgboost values; not used by the other
#'   methods
#' @return a `shapviz` object, or an `mshapviz` object with one `shapviz` per class for multiclass
#'   models
#' @importFrom kernelshap kernelshap
#' @importFrom shapviz shapviz
#' @importFrom stats coef setNames
#' @importFrom treeshap treeshap
#' @importFrom utils modifyList
#' @export
#' @examples
#' d <- get_titanic_fare()
#' cols <- c("Age", "PassengerClass")
#' model <- stats::lm(y ~ ., data = cbind(d$X_train[, cols], y = d$y_train))
#' sv <- compute_shap(
#'   model = model,
#'   X = d$X_test[1:20, cols],
#'   method = "linear"
#' )
#' head(shapviz::get_shap_values(sv))
compute_shap <- function(model, X, X_background = NULL, method = "guess", pred_wrapper = NULL,
                         interactions = FALSE, unified = NULL, shap_kwargs = NULL) {
  if (identical(method, "guess")) {
    method <- guess_shap_method(model)
  }
  pw <- pred_wrapper %||% predict_model
  if (interactions && !method %in% c("xgboost", "ranger", "randomForest")) {
    stop("SHAP interaction values need an xgboost, ranger or randomForest model")
  }

  if (method %in% c("xgboost", "lightgbm")) {
    Xm <- as.matrix(X)
    storage.mode(Xm) <- "double"
    # no `interactions` argument without interactions: shapviz passes it on to lightgbm's predict()
    # the data go in as names, so that an error message does not print them
    args <- list(object = quote(model), X_pred = quote(Xm), X = quote(X))
    if (interactions) {
      args$interactions <- TRUE
    }
    return(do.call(shapviz::shapviz, utils::modifyList(args, as.list(shap_kwargs))))
  }
  if (method %in% c("ranger", "randomForest")) {
    ref <- X_background %||% X
    p_ref <- pw(model, ref)
    if (is.matrix(p_ref) && ncol(p_ref) > 2) {
      # treeshap explains one output only; multiclass forests go through kernel SHAP
      method <- "kernel"
    } else {
      unified <- unified %||% unify_forest(model, ref, method)
      ts <- treeshap::treeshap(unified, X, interactions = interactions, verbose = FALSE)
      # treeshap values add up to f(x) minus the mean prediction over the data
      # the tree covers came from, which is `ref` (binary: second class)
      baseline <- mean(get_class_probability(p_ref, 2))
      if (interactions) {
        return(shapviz::shapviz(ts, X = X, baseline = baseline))
      }
      return(shapviz::shapviz(as.matrix(ts$shaps), X = X, baseline = baseline))
    }
  }
  if (method == "linear") {
    # exact linear-model SHAP: phi_j(x) = beta_j * (x_j - mean(bg_j)), which
    # adds up exactly to pred(x) - mean(pred(bg)) for an additive linear model
    bg <- X_background %||% X
    beta <- stats::coef(model)
    beta <- beta[setdiff(names(beta), "(Intercept)")]
    missing_cols <- setdiff(names(beta), names(X))
    if (length(missing_cols) > 0) {
      stop(
        "Linear SHAP needs one coefficient per column of X; these coefficients have no column: ",
        paste(missing_cols, collapse = ", "),
        ". Use shap = \"kernel\" for factors, interactions or poly()."
      )
    }
    beta[is.na(beta)] <- 0
    cols <- names(X)
    beta_all <- stats::setNames(rep(0, length(cols)), cols)
    beta_all[names(beta)] <- beta
    num <- vapply(bg, is.numeric, logical(1))
    bg_mean <- stats::setNames(rep(0, length(cols)), cols)
    bg_mean[num] <- vapply(bg[num], mean, numeric(1), na.rm = TRUE)
    S <- sweep(as.matrix(X[cols]), 2, bg_mean, "-")
    S <- sweep(S, 2, beta_all, "*")
    baseline <- mean(as.numeric(pw(model, bg)))
    return(shapviz::shapviz(S, X = X, baseline = baseline))
  }
  bg <- X_background %||% spread_rows(X, 50)
  args <- list(object = quote(model), X = quote(X), bg_X = quote(bg), pred_fun = quote(pw), verbose = FALSE)
  ks <- do.call(kernelshap::kernelshap, utils::modifyList(args, as.list(shap_kwargs)))
  result <- shapviz::shapviz(ks)
  return(result)
}

##########################################################################################
# UNIFY FOREST
##########################################################################################
#' @title Unify a forest for treeshap
#' @description Converts a ranger or randomForest model into the form that treeshap reads.
#' @param model a ranger or randomForest model
#' @param ref data frame that gives the node covers
#' @param method "ranger" or "randomForest"
#' @return a `model_unified` object of treeshap
#' @importFrom treeshap randomForest.unify ranger.unify
#' @keywords internal
#' @examplesIf requireNamespace("ranger", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "regression", model = "ranger")
#' unified <- rexplainerdashboard:::unify_forest(
#'   model = explainer$model, ref = explainer$X,
#'   method = "ranger"
#' )
#' class(unified)
unify_forest <- function(model, ref, method) {
  if (method == "ranger") {
    return(treeshap::ranger.unify(model, ref))
  }
  result <- treeshap::randomForest.unify(model, ref)
  return(result)
}
