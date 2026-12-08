##########################################################################################
# PREDICT MODEL
##########################################################################################
#' Default prediction function of an explainer
#'
#' Returns numeric predictions (regression), the probability of the second
#' class (binary xgboost/lightgbm/glm) or a matrix with one probability column
#' per class (randomForest, ranger probability forests, multiclass boosters).
#' Pass your own `predict_fn = function(model, X)` to [build_explainer()] for
#' any other model class.
#' @param m a fitted model
#' @param X data.frame of the encoded feature columns
#' @export
predict_model<-function(m,X) {
  if(inherits(m,c("xgb.Booster","lgb.Booster"))) {
    p<-stats::predict(m,as.matrix(X))
    return(if(is.matrix(p)) p else as.numeric(p))
  }
  if(inherits(m,"ranger")) {
    p<-stats::predict(m,X)$predictions
    return(if(is.matrix(p)) p else as.numeric(p))
  }
  if(inherits(m,"randomForest")) {
    if(identical(m$type,"classification"))
      return(stats::predict(m,X,type="prob"))
    return(as.numeric(stats::predict(m,X)))
  }
  result<-as.numeric(stats::predict(m,X,type="response"))
  return(result)
}

##########################################################################################
# GUESS SHAP METHOD
##########################################################################################
#' Guess the appropriate SHAP backend for a fitted model
#'
#' Mirrors the Python library's `guess_shap()` decision table: tree models get
#' an exact tree-SHAP algorithm, linear models with an identity link get exact
#' linear SHAP, and anything else falls back to the model-agnostic (slower)
#' kernel SHAP.
#' @param model a fitted model
#' @return one of "xgboost", "lightgbm", "ranger", "randomForest", "linear", "kernel"
#' @keywords internal
guess_shap_method<-function(model) {
  if(inherits(model,"xgb.Booster"))
    return("xgboost")
  if(inherits(model,"lgb.Booster"))
    return("lightgbm")
  if(inherits(model,"ranger"))
    return("ranger")
  if(inherits(model,"randomForest"))
    return("randomForest")
  if(inherits(model,"glm")) {
    is_identity<-identical(model$family$family,"gaussian")&&identical(model$family$link,"identity")
    return(if(is_identity) "linear" else "kernel")
  }
  if(inherits(model,"lm"))
    return("linear")
  result<-"kernel"
  return(result)
}

##########################################################################################
# SHAP OUTPUT SCALE
##########################################################################################
# Scale the SHAP values of a backend are on: boosters explain the raw margin
# (log-odds for classifiers), the other backends explain predict_fn's output.
shap_output_scale<-function(method,is_classifier) {
  if(!is_classifier)
    return("raw")
  result<-if(method%in%c("xgboost","lightgbm")) "logodds" else "probability"
  return(result)
}

##########################################################################################
# COMPUTE SHAP
##########################################################################################
#' Compute SHAP values for a fitted model, dispatching to the right backend
#'
#' @param model a fitted model object (xgb.Booster, lgb.Booster, ranger,
#'   randomForest, lm/glm, or anything else via the model-agnostic fallback)
#' @param X data.frame of feature values (the *encoded*, model-ready columns)
#' @param X_background reference data: the tree covers for ranger and
#'   randomForest, the mean for linear models and the background for kernel
#'   SHAP. Defaults to `X` (kernel SHAP: 50 evenly spaced rows of `X`). Pass it
#'   when `X` is a single what-if row.
#' @param method one of "guess", "xgboost", "lightgbm", "ranger",
#'   "randomForest", "linear", "kernel"
#' @param pred_wrapper `function(model, newdata)` returning the predictions SHAP
#'   should explain (a vector, or a matrix with one column per class); defaults
#'   to [predict_model()]
#' @param interactions also compute SHAP interaction values (xgboost, ranger
#'   and randomForest only)
#' @param unified ranger/randomForest: the model as unified by
#'   `treeshap::ranger.unify()`/`randomForest.unify()` on `X_background`, to
#'   skip unifying again (explainers keep it for what-if rows)
#' @return a `shapviz` object, or an `mshapviz` object (one per class) for
#'   multiclass models (see the `shapviz` package)
#' @export
compute_shap<-function(model,X,X_background=NULL,method="guess",pred_wrapper=NULL,
                       interactions=FALSE,unified=NULL) {
  if(identical(method,"guess"))
    method<-guess_shap_method(model)
  pw<-pred_wrapper%||%predict_model
  if(interactions&&!method%in%c("xgboost","ranger","randomForest"))
    stop("SHAP interaction values need an xgboost, ranger or randomForest model")

  if(method%in%c("xgboost","lightgbm")) {
    Xm<-as.matrix(X)
    storage.mode(Xm)<-"double"
    if(interactions)
      return(shapviz::shapviz(model,X_pred=Xm,X=X,interactions=TRUE))
    # no `interactions` argument here: shapviz passes it on to lightgbm's predict()
    return(shapviz::shapviz(model,X_pred=Xm,X=X))
  }
  if(method%in%c("ranger","randomForest")) {
    ref<-X_background%||%X
    p_ref<-pw(model,ref)
    if(is.matrix(p_ref)&&ncol(p_ref)>2) {
      # treeshap explains one output only; multiclass forests go through kernel SHAP
      method<-"kernel"
    } else {
      unified<-unified%||%unify_forest(model,ref,method)
      ts<-treeshap::treeshap(unified,X,interactions=interactions,verbose=FALSE)
      # treeshap values add up to f(x) minus the mean prediction over the data
      # the tree covers came from, which is `ref` (binary: second class)
      baseline<-mean(class_probability(p_ref,2))
      if(interactions)
        return(shapviz::shapviz(ts,X=X,baseline=baseline))
      return(shapviz::shapviz(as.matrix(ts$shaps),X=X,baseline=baseline))
    }
  }
  if(method=="linear") {
    # exact linear-model SHAP: phi_j(x) = beta_j * (x_j - mean(bg_j)), which
    # adds up exactly to pred(x) - mean(pred(bg)) for an additive linear model
    bg<-X_background%||%X
    beta<-stats::coef(model)
    beta<-beta[setdiff(names(beta),"(Intercept)")]
    missing_cols<-setdiff(names(beta),names(X))
    if(length(missing_cols)>0) {
      stop("Linear SHAP needs one coefficient per column of X; these coefficients have no column: ",
           paste(missing_cols,collapse=", "),
           ". Use shap = \"kernel\" for factors, interactions or poly().")
    }
    beta[is.na(beta)]<-0
    cols<-names(X)
    beta_all<-stats::setNames(rep(0,length(cols)),cols)
    beta_all[names(beta)]<-beta
    num<-vapply(bg,is.numeric,logical(1))
    bg_mean<-stats::setNames(rep(0,length(cols)),cols)
    bg_mean[num]<-vapply(bg[num],mean,numeric(1),na.rm=TRUE)
    S<-sweep(as.matrix(X[cols]),2,bg_mean,"-")
    S<-sweep(S,2,beta_all,"*")
    baseline<-mean(as.numeric(pw(model,bg)))
    return(shapviz::shapviz(S,X=X,baseline=baseline))
  }
  bg<-X_background%||%spread_rows(X,50)
  ks<-kernelshap::kernelshap(model,X=X,bg_X=bg,pred_fun=pw,verbose=FALSE)
  result<-shapviz::shapviz(ks)
  return(result)
}

##########################################################################################
# UNIFY FOREST
##########################################################################################
# treeshap's representation of a forest, with node covers from `ref`
unify_forest<-function(model,ref,method) {
  if(method=="ranger")
    return(treeshap::ranger.unify(model,ref))
  result<-treeshap::randomForest.unify(model,ref)
  return(result)
}
