##########################################################################################
# BASE EXPLAINER
##########################################################################################
#' @title Explain a fitted model
#' @description Holds a fitted model, its data and its SHAP values, and the methods that explain
#'   them.
#' @details Build one with [build_explainer()] or [build_demo_explainer()]: they give a
#'   `ClassifierExplainer` or a `RegressionExplainer`, which both inherit these fields and methods.
#'
#'   Every method that depends on the class takes a `pos_label` argument: a label such as
#'   "Survived", a class number, or `NULL` for the explainer's own `pos_label`. Regression
#'   explainers ignore it. The class is passed as an argument, not set in `explainer$pos_label`,
#'   so that one explainer can serve several dashboard sessions at once.
#' @field model the fitted model
#' @field X data frame of the encoded features the model takes
#' @field y observed outcome, or `NULL`
#' @field cats named list: categorical feature -> its one-hot columns of `X`
#' @field X_background reference data for SHAP; `NULL` for `X` (see [compute_shap()])
#' @field shap_method SHAP method, see [compute_shap()]
#' @field model_output scale of the SHAP values: "raw", "logodds" or "probability"
#' @field descriptions named list: feature -> description
#' @field index_name what one row is called, such as "Passenger"
#' @field target name of the outcome
#' @field units units of the outcome (regression)
#' @field na_fill value that stands for a missing value in `X`
#' @field predict_fn `function(model,X)` that gives the predictions, see [predict_model()]
#' @field is_tree_explainer `TRUE` for xgboost, lightgbm, ranger and randomForest models
#' @field tree_backend "xgboost", "lightgbm", "ranger", "randomForest" or `NA`
#' @field cache environment of the results computed once (merged SHAP values, tree tables)
#' @field interaction_rows SHAP interaction values are computed for at most this many evenly
#'   spaced rows
#' @importFrom R6 R6Class
#' @importFrom shapviz get_baseline get_shap_interactions get_shap_values
#' @importFrom stats quantile setNames
#' @importFrom utils head
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' explainer
#' inherits(explainer,"BaseExplainer")
BaseExplainer<-R6::R6Class("BaseExplainer",
  public=list(
    model=NULL,
    X=NULL,
    y=NULL,
    cats=NULL,
    X_background=NULL,
    shap_method=NULL,
    model_output="raw",
    descriptions=NULL,
    index_name="index",
    target="target",
    units="",
    na_fill=-999,
    predict_fn=NULL,
    is_tree_explainer=FALSE,
    tree_backend=NA_character_,
    cache=NULL,
    interaction_rows=2000,
    #' @description Creates an explainer; [build_explainer()] is the usual way.
    #' @param model a fitted model
    #' @param X data frame of the encoded features the model takes
    #' @param y observed outcome, optional
    #' @param cats one-hot groups: a named list such as `list(Sex=c("Sex_female","Sex_male"))`, or
    #'   prefixes such as `c("Sex","Deck")` (every column that starts with `Sex_` joins `Sex`)
    #' @param X_background reference data for SHAP; `NULL` for `X`
    #' @param shap SHAP method; "guess" picks one from the class of the model
    #' @param descriptions named list: feature -> description
    #' @param index_name what one row is called, such as "Passenger"
    #' @param target name of the outcome
    #' @param units units of the outcome (regression)
    #' @param na_fill value that stands for a missing value in `X`
    #' @param predict_fn `function(model,X)` that gives the predictions; `NULL` for
    #'   [predict_model()]
    #' @return a new explainer
    #' @examples
    #' d<-get_titanic_fare()
    #' cols<-c("Age","PassengerClass")
    #' model<-stats::lm(y~.,data=cbind(d$X_train[,cols],y=d$y_train))
    #' explainer<-RegressionExplainer$new(model=model,X=d$X_test[1:50,cols],y=d$y_test[1:50],
    #'                                    target="Fare",units="$")
    initialize=function(model,X,y=NULL,cats=NULL,X_background=NULL,shap="guess",descriptions=NULL,
                        index_name="index",target="target",units="",na_fill=-999,predict_fn=NULL) {
      X<-as.data.frame(X)
      if(!is.null(y)&&length(y)!=nrow(X))
        stop("y has ",length(y)," values but X has ",nrow(X)," rows",call.=FALSE)
      self$model<-model
      self$X<-X
      self$y<-y
      self$cats<-normalize_cats(cats,X)
      self$X_background<-if(is.null(X_background)) NULL else as.data.frame(X_background)
      self$shap_method<-if(identical(shap,"guess")) guess_shap_method(model) else shap
      self$model_output<-get_shap_output_scale(self$shap_method,
                                               inherits(self,"ClassifierExplainer"))
      self$descriptions<-as.list(descriptions%||%list())
      self$index_name<-index_name
      self$target<-target
      self$units<-units
      self$na_fill<-na_fill
      self$predict_fn<-predict_fn%||%predict_model
      self$tree_backend<-get_tree_backend(model)
      self$is_tree_explainer<-!is.na(self$tree_backend)
      {
        self$cache<-new.env(parent=emptyenv())
        return(invisible(self))
      }
    },
    #' @description Runs the slow computations now: predictions, SHAP values and permutation
    #'   importances.
    #' @details Run it before a dashboard starts, so that the first views are quick.
    #' @return the explainer, invisibly
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$calculate_properties()
    calculate_properties=function() {
      invisible(self$preds)
      invisible(self$shap)
      if(!is.null(self$y))
        invisible(self$compute_permutation_importances())
      return(invisible(self))
    },
    #' @description Gets the row number of a row name.
    #' @param index a row name of `X`
    #' @return row number
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_idx(index="Palsson, Master. Gosta Leonard")
    get_idx=function(index) {
      idx<-match(as.character(index),rownames(self$X))
      if(is.na(idx))
        stop("index not found: ",index,call.=FALSE)
      return(idx)
    },
    #' @description Gets the row name of a row number.
    #' @param idx row number
    #' @return row name
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_index(idx=3)
    get_index=function(idx) {
      result<-rownames(self$X)[idx]
      return(result)
    },
    #' @description Checks whether `index` is a row name of `X`.
    #' @param index a row name
    #' @return `TRUE` or `FALSE`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$check_index(index="Palsson, Master. Gosta Leonard")
    check_index=function(index) {
      result<-as.character(index)%in%rownames(self$X)
      return(result)
    },
    #' @description Gets all row names of `X`.
    #' @return character vector of row names
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' head(explainer$get_index_list())
    get_index_list=function() {
      result<-rownames(self$X)
      return(result)
    },
    #' @description Gets one row of `X`, the encoded features.
    #' @param index a row name; not used when `X_row` is given
    #' @param X_row data frame with one row, returned as it is
    #' @return data frame with one row
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_X_row(index=explainer$get_index(idx=3))
    get_X_row=function(index=NULL,X_row=NULL) {
      if(!is.null(X_row))
        return(X_row)
      result<-self$X[self$get_idx(index),,drop=FALSE]
      return(result)
    },
    #' @description Gets one row of `X_cats`, with the one-hot groups merged.
    #' @param index a row name; not used when `X_row` is given
    #' @param X_row data frame with one row of encoded features
    #' @return data frame with one row
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_X_cats_row(index=explainer$get_index(idx=3))
    get_X_cats_row=function(index=NULL,X_row=NULL) {
      if(!is.null(X_row))
        return(merge_categoricals(X_row,self$cats))
      result<-self$X_cats[self$get_idx(index),,drop=FALSE]
      return(result)
    },
    #' @description Gets the observed outcome of one row.
    #' @param index a row name
    #' @return the observed value, or `NA` without `y`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_y(index=explainer$get_index(idx=3))
    get_y=function(index) {
      if(is.null(self$y))
        return(NA)
      result<-self$y[self$get_idx(index)]
      return(result)
    },
    #' @description Gets one column of `X_cats`.
    #' @param col feature name
    #' @return vector of feature values
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' table(explainer$get_col(col="Sex"))
    get_col=function(col) {
      result<-self$X_cats[[col]]
      return(result)
    },
    #' @description Gets the description of a feature.
    #' @param col feature name
    #' @return character string; "" when there is none
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_description(col="Age")
    get_description=function(col) {
      d<-self$descriptions[[col]]
      result<-if(is.null(d)) "" else d
      return(result)
    },
    #' @description Gets the descriptions of several features.
    #' @param cols feature names
    #' @return named character vector
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_description_list(cols=c("Age","Sex"))
    get_description_list=function(cols) {
      result<-vapply(cols,self$get_description,character(1))
      return(result)
    },
    #' @description Gets a table of the features and their descriptions.
    #' @param sort "alphabet", or "shap" for the most important first
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `Description`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_descriptions_df(sort="shap")
    get_descriptions_df=function(sort=c("alphabet","shap"),pos_label=NULL) {
      sort<-match.arg(sort)
      cols<-names(self$X_cats)
      cols<-if(identical(sort,"shap")) self$get_columns_ranked_by_shap(pos_label) else sort(cols)
      result<-data.frame(Feature=cols,Description=self$get_description_list(cols),row.names=NULL,
                         stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Gets the levels of a categorical feature in a chosen order.
    #' @param col feature name
    #' @param topx keep the first `topx` levels; `NULL` for all
    #' @param sort "alphabet", "freq" (the most frequent first) or "shap" (the largest mean absolute
    #'   SHAP value first)
    #' @param pos_label class (classifiers)
    #' @return character vector of levels
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_ordered_cats(col="Sex",sort="freq")
    get_ordered_cats=function(col,topx=NULL,sort=c("alphabet","freq","shap"),pos_label=NULL) {
      sort<-match.arg(sort)
      x<-self$X_cats[[col]]
      if(identical(sort,"alphabet")) {
        lvls<-sort(unique(as.character(x[!is.na(x)])))
      } else if(identical(sort,"freq")) {
        lvls<-names(sort(table(x),decreasing=TRUE))
      } else {
        sv<-self$get_shap_values_df_cats(pos_label)[[col]]
        lvls<-names(sort(tapply(abs(sv),x,mean),decreasing=TRUE))
      }
      if(!is.null(topx))
        lvls<-utils::head(lvls,topx)
      return(lvls)
    },
    #' @description Picks a random row name.
    #' @param ... filters of the subclasses
    #' @return row name
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_random_index()
    get_random_index=function(...) {
      result<-sample(rownames(self$X),1)
      return(result)
    },
    #' @description Gets the numbers of up to `sample_size` evenly spaced rows, the same rows on
    #'   every call.
    #' @param sample_size number of rows; `NULL` for all rows
    #' @return row numbers
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_idx_sample(sample_size=5)
    get_idx_sample=function(sample_size=NULL) {
      n<-nrow(self$X)
      if(is.null(sample_size)||sample_size>=n)
        return(seq_len(n))
      result<-unique(round(seq(1,n,length.out=sample_size)))
      return(result)
    },
    #' @description Computes permutation importances: the drop in score when a feature is shuffled.
    #' @details The score is the ROC AUC for classifiers and R-squared for regression, averaged over
    #'   `n_repeats` shuffles. A one-hot group is shuffled as one feature. The results are cached
    #'   per class, `n_repeats` and `seed`.
    #' @param n_repeats number of shuffles per feature
    #' @param seed seed of the shuffles; the random stream of the caller is put back afterwards
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `Importance`, the most important first
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$compute_permutation_importances(n_repeats=3,seed=1)
    compute_permutation_importances=function(n_repeats=5,seed=1,pos_label=NULL) {
      key<-paste("perm",private$get_class_key(pos_label),n_repeats,seed%||%"none")
      if(is.null(self$cache[[key]])) {
        imp<-run_with_seed(seed,private$run_permutation_importances(n_repeats,pos_label))
        assign(key,imp,envir=self$cache)
      }
      result<-self$cache[[key]]
      return(result)
    },
    #' @description Gets the permutation importances, optionally only the top ones.
    #' @param topx keep the `topx` most important features; `NULL` for all
    #' @param cutoff keep the features with an importance of at least `cutoff`; `NULL` for all
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `Importance`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_permutation_importances_df(topx=3)
    get_permutation_importances_df=function(topx=NULL,cutoff=NULL,pos_label=NULL) {
      df<-self$compute_permutation_importances(pos_label=pos_label)
      if(!is.null(cutoff))
        df<-df[df$Importance>=cutoff,,drop=FALSE]
      if(!is.null(topx))
        df<-utils::head(df,topx)
      return(df)
    },
    #' @description Gets the SHAP or the permutation importances.
    #' @param kind "shap" (mean absolute SHAP value) or "permutation"
    #' @param topx keep the `topx` most important features; `NULL` for all
    #' @param cutoff keep the features with an importance of at least `cutoff`; `NULL` for all
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `MeanAbsShap` or `Importance`, the most important first
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_importances_df(kind="shap",topx=3)
    get_importances_df=function(kind=c("shap","permutation"),topx=NULL,cutoff=NULL,pos_label=NULL) {
      kind<-match.arg(kind)
      if(identical(kind,"shap"))
        return(self$get_mean_abs_shap_df(topx,cutoff,pos_label))
      result<-self$get_permutation_importances_df(topx,cutoff,pos_label)
      return(result)
    },
    #' @description Gets the SHAP values of the encoded columns.
    #' @param pos_label class (classifiers)
    #' @return data frame with a row per row and a column per column of `X`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' head(explainer$get_shap_values_df())
    get_shap_values_df=function(pos_label=NULL) {
      result<-as.data.frame(private$get_shap_parts(self$shap,pos_label)$S)
      return(result)
    },
    #' @description Gets the SHAP base value: the average prediction on the SHAP scale.
    #' @param pos_label class (classifiers)
    #' @return number
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_shap_base_value(pos_label="Survived")
    get_shap_base_value=function(pos_label=NULL) {
      result<-private$get_shap_parts(self$shap,pos_label)$baseline
      return(result)
    },
    #' @description Gets the SHAP values with each one-hot group added up into one column.
    #' @param pos_label class (classifiers)
    #' @return data frame with a column per feature of `X_cats`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' head(explainer$get_shap_values_df_cats())
    get_shap_values_df_cats=function(pos_label=NULL) {
      key<-paste("shap_cats",private$get_class_key(pos_label))
      if(is.null(self$cache[[key]]))
        assign(key,merge_shap_columns(self$get_shap_values_df(pos_label),self$cats),
               envir=self$cache)
      result<-self$cache[[key]]
      return(result)
    },
    #' @description Computes the mean absolute SHAP value of each feature.
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `MeanAbsShap`, in the order of `X_cats`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$compute_mean_abs_shap_df()
    compute_mean_abs_shap_df=function(pos_label=NULL) {
      sv<-self$get_shap_values_df_cats(pos_label)
      result<-data.frame(Feature=names(sv),MeanAbsShap=unname(colMeans(abs(as.matrix(sv)))),
                         row.names=NULL,stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Gets the mean absolute SHAP values, the largest first.
    #' @param topx keep the `topx` most important features; `NULL` for all
    #' @param cutoff keep the features with a mean absolute SHAP value of at least `cutoff`; `NULL`
    #'   for all
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `MeanAbsShap`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_mean_abs_shap_df(topx=3)
    get_mean_abs_shap_df=function(topx=NULL,cutoff=NULL,pos_label=NULL) {
      df<-self$compute_mean_abs_shap_df(pos_label)
      df<-df[order(-df$MeanAbsShap),,drop=FALSE]
      if(!is.null(cutoff))
        df<-df[df$MeanAbsShap>=cutoff,,drop=FALSE]
      if(!is.null(topx))
        df<-utils::head(df,topx)
      rownames(df)<-NULL
      return(df)
    },
    #' @description Gets the feature names, the most important first.
    #' @param pos_label class (classifiers)
    #' @return character vector of feature names
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_columns_ranked_by_shap()
    get_columns_ranked_by_shap=function(pos_label=NULL) {
      result<-self$get_mean_abs_shap_df(pos_label=pos_label)$Feature
      return(result)
    },
    #' @description Gets the SHAP values of one stored row, or of a what-if row.
    #' @details A what-if row is explained against the background data of the explainer.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param pos_label class (classifiers)
    #' @return list with `S` (a matrix with one row of SHAP values), `baseline` and `X` (the row
    #'   with the one-hot groups merged)
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' row<-explainer$get_shap_row(index=explainer$get_index(idx=3))
    #' row$S
    get_shap_row=function(index=NULL,X_row=NULL,pos_label=NULL) {
      if(!is.null(X_row)) {
        # the what-if tab asks for the same row more than once: keep the last one
        key<-paste(c(names(X_row),vapply(X_row,function(v) as.character(v[1]),"")),collapse="\r")
        if(!identical(self$cache[["whatif_key"]],key)) {
          sv<-compute_shap(self$model,X_row,X_background=self$background,method=self$shap_method,
                           pred_wrapper=self$predict_fn,unified=private$get_unified_forest())
          assign("whatif_sv",sv,envir=self$cache)
          assign("whatif_key",key,envir=self$cache)
        }
        parts<-private$get_shap_parts(self$cache[["whatif_sv"]],pos_label)
        return(list(S=parts$S,baseline=parts$baseline,X=merge_categoricals(X_row,self$cats)))
      }
      idx<-self$get_idx(index)
      parts<-private$get_shap_parts(self$shap,pos_label)
      result<-list(S=parts$S[idx,,drop=FALSE],baseline=parts$baseline,
                   X=self$X_cats[idx,,drop=FALSE])
      return(result)
    },
    #' @description Ranks the other features by how much of the spread in the SHAP values of `col`
    #'   goes with their values.
    #' @details The score is the absolute correlation, or eta squared for a categorical feature: a
    #'   cheap stand-in for SHAP interaction values, used to pick the color of the dependence plot.
    #' @param col feature name
    #' @param topx keep the first `topx` features; `NULL` for all
    #' @param pos_label class (classifiers)
    #' @return character vector of feature names
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_top_shap_interactions(col="Age",topx=2)
    get_top_shap_interactions=function(col,topx=NULL,pos_label=NULL) {
      sv<-self$get_shap_values_df_cats(pos_label)[[col]]
      others<-setdiff(names(self$X_cats),col)
      score<-stats::setNames(numeric(length(others)),others)
      for (oc in others)
        score[oc]<-compute_association_score(self$X_cats[[oc]],sv,self$na_fill)
      ord<-others[order(-score)]
      if(!is.null(topx))
        ord<-utils::head(ord,topx)
      return(ord)
    },
    #' @description Gets the contribution (SHAP value) of each feature to one prediction.
    #' @details The attributes hold `base_value`, `rest` (the sum of the contributions left out by
    #'   `topx` and `cutoff`), `n_rest`, `prediction` (on the SHAP scale) and `model_output`.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param topx keep the `topx` largest contributions, after sorting; `NULL` for all
    #' @param cutoff keep the contributions of at least `cutoff` in absolute value; `NULL` for all
    #' @param sort "abs", "high-to-low", "low-to-high" or "importance" (the overall mean absolute
    #'   SHAP value)
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature`, `Value` and `Contribution`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_contrib_df(index=explainer$get_index(idx=3),topx=3)
    get_contrib_df=function(index=NULL,X_row=NULL,topx=NULL,cutoff=NULL,
                            sort=c("abs","high-to-low","low-to-high","importance"),pos_label=NULL) {
      sort<-match.arg(sort)
      row<-self$get_shap_row(index=index,X_row=X_row,pos_label=pos_label)
      merged<-merge_shap_columns(row$S,self$cats)
      feats<-names(merged)
      values<-character(length(feats))
      for (i in seq_along(feats))
        values[i]<-format_value(row$X[[feats[i]]][1],self$na_fill)
      df<-data.frame(Feature=feats,Value=values,Contribution=unlist(merged[1,],use.names=FALSE),
                     row.names=NULL,stringsAsFactors=FALSE)
      df<-switch(sort,"abs"=df[order(-abs(df$Contribution)),,drop=FALSE],
                 "high-to-low"=df[order(-df$Contribution),,drop=FALSE],
                 "low-to-high"=df[order(df$Contribution),,drop=FALSE],
                 "importance"=df[match(self$get_columns_ranked_by_shap(pos_label),df$Feature),,
                                 drop=FALSE])
      total<-sum(df$Contribution)
      n_all<-nrow(df)
      if(!is.null(cutoff))
        df<-df[abs(df$Contribution)>=cutoff,,drop=FALSE]
      if(!is.null(topx))
        df<-utils::head(df,topx)
      rownames(df)<-NULL
      attr(df,"base_value")<-row$baseline
      attr(df,"rest")<-total-sum(df$Contribution)
      attr(df,"n_rest")<-n_all-nrow(df)
      attr(df,"prediction")<-row$baseline+total
      attr(df,"model_output")<-self$model_output
      return(df)
    },
    #' @description Gets the contributions as a readable table: the average prediction, a row per
    #'   feature, the features left out, and the prediction.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param topx keep the `topx` largest contributions; `NULL` for all
    #' @param round number of decimals
    #' @param pos_label class (classifiers)
    #' @return data frame with `Reason` and `Effect`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_contrib_summary_df(index=explainer$get_index(idx=3))
    get_contrib_summary_df=function(index=NULL,X_row=NULL,topx=NULL,round=3,pos_label=NULL) {
      df<-self$get_contrib_df(index=index,X_row=X_row,topx=topx,pos_label=pos_label)
      reason<-c("Average of population",paste0(df$Feature," = ",df$Value))
      effect<-c(attr(df,"base_value"),df$Contribution)
      if(attr(df,"n_rest")>0) {
        reason<-c(reason,paste0("Other features combined (",attr(df,"n_rest"),")"))
        effect<-c(effect,attr(df,"rest"))
      }
      shown<-formatC(effect,format="f",digits=round,flag="+")
      shown[1]<-formatC(effect[1],format="f",digits=round)
      result<-data.frame(Reason=c(reason,"Final prediction"),
                         Effect=c(shown,formatC(attr(df,"prediction"),format="f",digits=round)),
                         stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Computes the partial dependence of the prediction on `col`: the average of the
    #'   ICE lines, optionally with the line of one row.
    #' @param col feature name
    #' @param index a row name to draw on top
    #' @param X_row data frame with one row of encoded features to draw on top (what-if)
    #' @param sample number of evenly spaced rows for the ICE lines
    #' @param n_grid_points number of grid values (levels of a categorical feature)
    #' @param sort order of the levels of a categorical feature: "freq" or "alphabet"
    #' @param pos_label class (classifiers)
    #' @return list with `grid`, `ice` (a matrix of rows by grid values), `pdp`, `highlight` and
    #'   `is_cat`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' pdp<-explainer$compute_pdp_df(col="Age",n_grid_points=5)
    #' pdp$pdp
    compute_pdp_df=function(col,index=NULL,X_row=NULL,sample=500,n_grid_points=10,
                            sort=c("freq","alphabet"),pos_label=NULL) {
      sort<-match.arg(sort)
      Xs<-self$X[self$get_idx_sample(sample),,drop=FALSE]
      is_cat<-col%in%names(self$cats)
      if(is_cat) {
        grid<-self$get_ordered_cats(col,topx=n_grid_points,sort=sort)
      } else {
        v<-self$X_cats[[col]]
        v<-v[!is.na(v)&v!=self$na_fill] # na_fill marks a missing value, not a grid point
        grid<-unique(stats::quantile(v,probs=seq(0,1,length.out=n_grid_points),names=FALSE,type=1))
      }
      # one predict() call for all grid values: each grid value gets a copy of Xs
      n<-nrow(Xs)
      Xg<-Xs[rep(seq_len(n),length(grid)),,drop=FALSE]
      Xg<-set_feature_value(Xg,col,grid[rep(seq_along(grid),each=n)],self$cats)
      ice<-matrix(private$predict_numeric(Xg,pos_label),nrow=n,ncol=length(grid))
      colnames(ice)<-as.character(grid)
      highlight<-NULL
      if(!is.null(index)||!is.null(X_row)) {
        row<-self$get_X_row(index=index,X_row=X_row)
        Xh<-set_feature_value(row[rep(1,length(grid)),,drop=FALSE],col,grid,self$cats)
        highlight<-private$predict_numeric(Xh,pos_label)
      }
      result<-list(grid=grid,ice=ice,pdp=colMeans(ice),highlight=highlight,is_cat=is_cat)
      return(result)
    },
    #' @description Checks whether SHAP interaction values can be computed for the model.
    #' @details They can for xgboost models, and for binary or regression ranger and randomForest
    #'   models.
    #' @return `TRUE` or `FALSE`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$check_interactions_available()
    check_interactions_available=function() {
      if(!self$shap_method%in%c("xgboost","ranger","randomForest"))
        return(FALSE)
      result<-self$shap_method=="xgboost"||length(self$labels)<=2
      return(result)
    },
    #' @description Computes the SHAP interaction values with the one-hot groups merged.
    #' @details They are computed on first use, which can be slow, for at most `interaction_rows`
    #'   evenly spaced rows of `X`.
    #' @param pos_label class (classifiers)
    #' @return array of rows by features by features
    #' @examples
    #' if(requireNamespace("xgboost",quietly=TRUE)) {
    #'   explainer<-build_demo_explainer(type="classifier",model="xgboost")
    #'   A<-explainer$compute_shap_interactions_cats()
    #'   dim(A)
    #' }
    compute_shap_interactions_cats=function(pos_label=NULL) {
      if(!self$check_interactions_available())
        stop("SHAP interaction values need an xgboost, ranger or randomForest model",call.=FALSE)
      key<-paste("inter_cats",private$get_class_key(pos_label))
      if(is.null(self$cache[[key]])) {
        if(is.null(self$cache[["inter_raw"]])) {
          rows<-sample_plot_rows(rownames(self$X),self$interaction_rows)
          sv<-compute_shap(self$model,self$X[rows,,drop=FALSE],X_background=self$background,
                           method=self$shap_method,pred_wrapper=self$predict_fn,interactions=TRUE)
          assign("inter_raw",sv,envir=self$cache)
        }
        A<-private$get_interaction_parts(self$cache[["inter_raw"]],pos_label)
        assign(key,merge_interaction_columns(A,self$cats),envir=self$cache)
      }
      result<-self$cache[[key]]
      return(result)
    },
    #' @description Gets the mean absolute SHAP interaction value of `col` with each feature, the
    #'   largest first.
    #' @details The value of `col` with itself is its main effect.
    #' @param col feature name
    #' @param topx keep the first `topx` features; `NULL` for all
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `MeanAbsInteraction`
    #' @examples
    #' if(requireNamespace("xgboost",quietly=TRUE)) {
    #'   explainer<-build_demo_explainer(type="classifier",model="xgboost")
    #'   explainer$get_interactions_df(col="Sex")
    #' }
    get_interactions_df=function(col,topx=NULL,pos_label=NULL) {
      A<-self$compute_shap_interactions_cats(pos_label)
      df<-data.frame(Feature=dimnames(A)[[3]],MeanAbsInteraction=unname(colMeans(abs(A[,col,]))),
                     stringsAsFactors=FALSE)
      df<-df[order(-df$MeanAbsInteraction),,drop=FALSE]
      if(!is.null(topx))
        df<-utils::head(df,topx)
      rownames(df)<-NULL
      return(df)
    },
    #' @description Plots the feature importances as bars.
    #' @param kind "shap" or "permutation"
    #' @param topx number of features
    #' @param pos_label class (classifiers)
    #' @param source plotly source id, for click events in Shiny
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' fig<-explainer$plot_importances(kind="permutation",topx=5)
    #' if(interactive()) fig
    plot_importances=function(kind=c("shap","permutation"),topx=10,pos_label=NULL,source="A") {
      kind<-match.arg(kind)
      df<-self$get_importances_df(kind=kind,topx=topx,pos_label=pos_label)
      title<-if(kind=="shap") "Mean absolute SHAP value" else "Permutation importance"
      result<-plot_importances(df,descriptions=unlist(self$descriptions),title=title,source=source)
      return(result)
    },
    #' @description Plots the SHAP summary: the mean absolute SHAP values as bars, or every row as a
    #'   dot.
    #' @param topx number of features
    #' @param detailed a dot per row instead of bars
    #' @param pos_label class (classifiers)
    #' @param max_points at most this many evenly spaced rows as dots
    #' @param highlight_index row name to mark; it is always among the dots
    #' @param source plotly source id, for click events in Shiny
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' fig<-explainer$plot_shap_summary(topx=5,detailed=TRUE)
    #' if(interactive()) fig
    plot_shap_summary=function(topx=10,detailed=TRUE,pos_label=NULL,max_points=2000,
                               highlight_index=NULL,source="A") {
      if(!detailed)
        return(self$plot_importances("shap",topx=topx,pos_label=pos_label,source=source))
      pos<-match(sample_plot_rows(rownames(self$X_cats),max_points,highlight_index),
                 rownames(self$X_cats))
      result<-plot_shap_summary(self$X_cats[pos,,drop=FALSE],
                                self$get_shap_values_df_cats(pos_label)[pos,,drop=FALSE],topx=topx,
                                na_fill=self$na_fill,model_output=self$model_output,
                                highlight_index=highlight_index,source=source)
      return(result)
    },
    #' @description Plots the SHAP values of one feature against its values.
    #' @param col feature name
    #' @param color_col feature that colors the dots; `NULL` for none
    #' @param highlight_index row name to mark; it is always among the dots
    #' @param pos_label class (classifiers)
    #' @param max_points at most this many evenly spaced rows as dots
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' fig<-explainer$plot_dependence(col="Age",color_col="Sex")
    #' if(interactive()) fig
    plot_dependence=function(col,color_col=NULL,highlight_index=NULL,pos_label=NULL,
                             max_points=5000) {
      pos<-match(sample_plot_rows(rownames(self$X_cats),max_points,highlight_index),
                 rownames(self$X_cats))
      Xc<-self$X_cats[pos,,drop=FALSE]
      result<-plot_dependence(Xc[[col]],self$get_shap_values_df_cats(pos_label)[[col]][pos],
                              feature_name=col,color_values=if(!is.null(color_col)) Xc[[color_col]],
                              color_name=color_col,is_cat=col%in%names(self$cats),
                              highlight_index=highlight_index,index=rownames(Xc),
                              na_fill=self$na_fill,model_output=self$model_output)
      return(result)
    },
    #' @description Plots the contributions to one prediction as a waterfall.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param topx number of features shown; the rest form one bar
    #' @param sort order of the features, see `get_contrib_df()`
    #' @param pos_label class (classifiers)
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' fig<-explainer$plot_contributions(index=explainer$get_index(idx=3),topx=4)
    #' if(interactive()) fig
    plot_contributions=function(index=NULL,X_row=NULL,topx=10,sort="abs",pos_label=NULL) {
      cdf<-self$get_contrib_df(index=index,X_row=X_row,topx=topx,sort=sort,pos_label=pos_label)
      result<-plot_contributions(cdf,target=private$get_target_label(pos_label))
      return(result)
    },
    #' @description Plots the partial dependence of the prediction on one feature.
    #' @param col feature name
    #' @param index a row name to draw on top
    #' @param X_row data frame with one row of encoded features to draw on top (what-if)
    #' @param sample number of rows for the ICE lines
    #' @param n_grid_points number of grid values
    #' @param pos_label class (classifiers)
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' fig<-explainer$plot_pdp(col="Age",index=explainer$get_index(idx=3))
    #' if(interactive()) fig
    plot_pdp=function(col,index=NULL,X_row=NULL,sample=300,n_grid_points=10,pos_label=NULL) {
      pdp<-self$compute_pdp_df(col,index=index,X_row=X_row,sample=sample,
                               n_grid_points=n_grid_points,pos_label=pos_label)
      result<-plot_pdp(pdp,feature_name=col,y_title=private$get_target_label(pos_label))
      return(result)
    },
    #' @description Plots the mean absolute SHAP interaction of `col` with each feature as bars.
    #' @param col feature name
    #' @param topx number of features
    #' @param pos_label class (classifiers)
    #' @return plotly figure
    #' @examples
    #' if(requireNamespace("xgboost",quietly=TRUE)) {
    #'   explainer<-build_demo_explainer(type="classifier",model="xgboost")
    #'   fig<-explainer$plot_interactions(col="Sex")
    #' }
    plot_interactions=function(col,topx=10,pos_label=NULL) {
      df<-self$get_interactions_df(col,topx=topx,pos_label=pos_label)
      result<-plot_importances(df,descriptions=unlist(self$descriptions),
                               title=paste("Mean absolute SHAP interaction with",col))
      return(result)
    },
    #' @description Plots the SHAP interaction value of `col` and `interact_col` against the value
    #'   of `col`, colored by `interact_col`.
    #' @param col feature name
    #' @param interact_col the other feature
    #' @param highlight_index row name to mark
    #' @param pos_label class (classifiers)
    #' @return plotly figure
    #' @examples
    #' if(requireNamespace("xgboost",quietly=TRUE)) {
    #'   explainer<-build_demo_explainer(type="classifier",model="xgboost")
    #'   fig<-explainer$plot_interaction_dependence(col="Age",interact_col="Sex")
    #' }
    plot_interaction_dependence=function(col,interact_col,highlight_index=NULL,pos_label=NULL) {
      A<-self$compute_shap_interactions_cats(pos_label)
      Xc<-self$X_cats[dimnames(A)[[1]],,drop=FALSE]
      result<-plot_dependence(Xc[[col]],A[,col,interact_col],feature_name=col,
                              color_values=Xc[[interact_col]],color_name=interact_col,
                              is_cat=col%in%names(self$cats),highlight_index=highlight_index,
                              index=rownames(Xc),na_fill=self$na_fill,
                              model_output=self$model_output,
                              y_title=paste("SHAP interaction",col,"x",interact_col))
      return(result)
    },
    #' @description Saves the explainer to a file with `saveRDS()`; `readRDS()` reads it back.
    #' @param path file name
    #' @return `NULL`, invisibly
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' file<-tempfile(fileext=".rds")
    #' explainer$dump(path=file)
    #' copy<-readRDS(file)
    dump=function(path) {
      saveRDS(self,path)
      return(invisible(NULL))
    },
    #' @description Prints a one-line summary of the explainer.
    #' @param ... not used
    #' @return the explainer, invisibly
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$print()
    print=function(...) {
      cat("<",class(self)[1],"> n = ",nrow(self$X),", features = ",ncol(self$X_cats),", SHAP: ",
          self$shap_method," (",self$model_output,")\n",sep="")
      return(invisible(self))
    }
  ),
  active=list(
    #' @field X_cats `X` with the one-hot groups merged into factor columns
    X_cats=function() {
      if(is.null(private$.X_cats))
        private$.X_cats<-merge_categoricals(self$X,self$cats)
      result<-private$.X_cats
      return(result)
    },
    #' @field n_features number of (merged) features
    n_features=function() {
      result<-ncol(self$X_cats)
      return(result)
    },
    #' @field preds predictions for `X` (classifiers: probability of `pos_label`)
    preds=function() {
      if(is.null(private$.preds))
        private$.preds<-private$predict_numeric(self$X)
      result<-private$.preds
      return(result)
    },
    #' @field shap the SHAP values of `X` as a shapviz (or mshapviz) object
    shap=function() {
      if(is.null(private$.shap)) {
        private$.shap<-compute_shap(self$model,self$X,X_background=self$background,
                                    method=self$shap_method,pred_wrapper=self$predict_fn,
                                    unified=private$get_unified_forest())
      }
      result<-private$.shap
      return(result)
    },
    #' @field background reference data for SHAP: `X_background`, else `X`
    #'   (kernel SHAP: 50 evenly spaced rows of `X`)
    background=function() {
      if(!is.null(self$X_background))
        return(self$X_background)
      result<-if(identical(self$shap_method,"kernel")) spread_rows(self$X,50) else self$X
      return(result)
    }
  ),
  private=list(
    .X_cats=NULL,
    .preds=NULL,
    .shap=NULL,
    # Predicts numbers for `X`: the output of `predict_fn` as a vector.
    # X: data frame of encoded features
    # pos_label: class; not used here, the classifier uses it
    # return: numeric vector with one value per row
    predict_numeric=function(X,pos_label=NULL) {
      result<-as.numeric(self$predict_fn(self$model,X))
      return(result)
    },
    # Gets the treeshap version of a ranger or randomForest model, built once and kept in the cache.
    # return: the unified model, or NULL for other models
    get_unified_forest=function() {
      if(!self$shap_method%in%c("ranger","randomForest"))
        return(NULL)
      if(is.null(self$cache[["unified"]]))
        assign("unified",unify_forest(self$model,self$background,self$shap_method),envir=self$cache)
      result<-self$cache[["unified"]]
      return(result)
    },
    # Gets the cache key of the results that depend on the class: one key for regression.
    # pos_label: class (classifiers)
    # return: character string
    get_class_key=function(pos_label) {
      result<-"all"
      return(result)
    },
    # Gets the name of the outcome for the titles of the plots.
    # pos_label: class (classifiers)
    # return: character string
    get_target_label=function(pos_label) {
      result<-self$target
      return(result)
    },
    # Gets the SHAP values and the base value of a shapviz object; the classifier picks or mirrors
    # the values of the requested class.
    # sv: shapviz object
    # pos_label: class (classifiers)
    # return: list(S, baseline)
    get_shap_parts=function(sv,pos_label=NULL) {
      result<-list(S=shapviz::get_shap_values(sv),baseline=unname(shapviz::get_baseline(sv)))
      return(result)
    },
    # Gets the SHAP interaction values of a shapviz object.
    # sv: shapviz object with interactions
    # pos_label: class (classifiers)
    # return: array of rows by columns by columns
    get_interaction_parts=function(sv,pos_label=NULL) {
      result<-shapviz::get_shap_interactions(sv)
      return(result)
    },
    # Stops with an error when the explainer has no observed outcome.
    # return: NULL, invisibly
    check_y=function() {
      if(is.null(self$y))
        stop("This needs the observed outcome: build the explainer with y",call.=FALSE)
      return(invisible(NULL))
    },
    # Computes the score of the predictions for permutation importance; each subclass has its own.
    # p: predictions
    # pos_label: class (classifiers)
    # return: one number
    compute_permutation_score=function(p,pos_label) {
      stop("compute_permutation_score() comes from a subclass")
    },
    # Computes the permutation importances: the drop in score when each feature, or one-hot group,
    # is shuffled.
    # n_repeats: number of shuffles per feature
    # pos_label: class (classifiers)
    # return: data frame with Feature and Importance, the most important first
    run_permutation_importances=function(n_repeats,pos_label) {
      private$check_y()
      base_score<-private$compute_permutation_score(private$predict_numeric(self$X,pos_label),
                                                    pos_label)
      feats<-names(self$X_cats)
      imp<-stats::setNames(numeric(length(feats)),feats)
      for (f in feats) {
        cols<-if(f%in%names(self$cats)) self$cats[[f]] else f
        drops<-numeric(n_repeats)
        for (i in seq_len(n_repeats)) {
          Xp<-self$X
          Xp[cols]<-self$X[sample.int(nrow(self$X)),cols,drop=FALSE]
          drops[i]<-base_score-
                    private$compute_permutation_score(private$predict_numeric(Xp,pos_label),
                                                      pos_label)
        }
        imp[f]<-mean(drops)
      }
      df<-data.frame(Feature=feats,Importance=unname(imp),stringsAsFactors=FALSE)
      df<-df[order(-df$Importance),,drop=FALSE]
      rownames(df)<-NULL
      return(df)
    }
  )
)

##########################################################################################
# SAMPLE PLOT ROWS
##########################################################################################
#' @title Sample the rows to plot
#' @description Picks the row names to draw: all of them, or `max_points` evenly spaced ones and
#'   the highlighted row.
#' @details A clicked point must stay in the plot, so the rows in `keep` are always drawn.
#' @param rows row names
#' @param max_points largest number of rows; `NULL` for all
#' @param keep row names to draw in any case
#' @return character vector of row names
#' @keywords internal
#' @examples
#' rows<-paste0("row",1:10)
#' rexplainerdashboard:::sample_plot_rows(rows=rows,max_points=3,keep="row2")
sample_plot_rows<-function(rows,max_points=NULL,keep=NULL) {
  if(is.null(max_points)||length(rows)<=max_points)
    return(rows)
  picked<-rows[unique(round(seq(1,length(rows),length.out=max_points)))]
  result<-union(picked,intersect(keep,rows))
  return(result)
}

##########################################################################################
# SET FEATURE VALUE
##########################################################################################
#' @title Set the value of a feature
#' @description Sets feature `col` of every row of `X` to `values`, one value per row.
#' @details For a one-hot group the column of the level becomes 1 and the other columns of the
#'   group 0.
#' @param X data frame of encoded features
#' @param col feature name, or the name of a one-hot group
#' @param values new values, or levels of the group
#' @param cats named list of one-hot groups
#' @return `X` with the new values
#' @keywords internal
#' @examples
#' X<-get_titanic_survival()$X_test[1:2,c("Age","Sex_female","Sex_male")]
#' rexplainerdashboard:::set_feature_value(X=X,col="Sex",values=c("male","female"),
#'                                         cats=list(Sex=c("Sex_female","Sex_male")))
set_feature_value<-function(X,col,values,cats) {
  if(!col%in%names(cats)) {
    X[[col]]<-rep_len(values,nrow(X))
    return(X)
  }
  lc<-get_cat_level_cols(cats,col)
  X[unname(lc)]<-0
  values<-rep_len(as.character(values),nrow(X))
  for (lvl in intersect(unique(values),names(lc))) {
    X[values==lvl,lc[[lvl]]]<-1
  }
  return(X)
}

##########################################################################################
# COMPUTE ASSOCIATION SCORE
##########################################################################################
#' @title Compute an association score
#' @description Computes how much of the spread of the SHAP values `sv` goes with the values of
#'   another feature `v`.
#' @details The score is the absolute correlation for numbers and eta squared for categories: a
#'   cheap stand-in for SHAP interaction values.
#' @param v values of the other feature
#' @param sv SHAP values of one feature
#' @param na_fill value that stands for a missing value in `v`
#' @return number from 0 to 1
#' @importFrom stats cor sd
#' @keywords internal
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' sv<-explainer$get_shap_values_df_cats()$Age
#' rexplainerdashboard:::compute_association_score(v=explainer$X_cats$Sex,sv=sv)
compute_association_score<-function(v,sv,na_fill=NULL) {
  ok<-!is.na(v)&!is.na(sv)
  if(is.numeric(v)&&!is.null(na_fill))
    ok<-ok&v!=na_fill
  if(sum(ok)<3||stats::sd(sv[ok])==0)
    return(0)
  if(is.numeric(v)) {
    if(stats::sd(v[ok])==0)
      return(0)
    return(abs(stats::cor(v[ok],sv[ok])))
  }
  g<-as.character(v[ok])
  s<-sv[ok]
  group_mean<-tapply(s,g,mean)
  group_n<-tapply(s,g,length)
  result<-sum(group_n*(group_mean-mean(s))^2)/sum((s-mean(s))^2)
  return(result)
}

##########################################################################################
# MERGE INTERACTION COLUMNS
##########################################################################################
#' @title Merge the interaction values of each group
#' @description Adds up the SHAP interaction values of each one-hot group into one feature, in both
#'   directions.
#' @param A array of SHAP interaction values: rows by columns by columns
#' @param cats named list of one-hot groups
#' @return array of rows by features by features
#' @keywords internal
#' @examples
#' cols<-c("Age","Sex_female","Sex_male")
#' A<-array(1,dim=c(2,3,3),dimnames=list(NULL,cols,cols))
#' M<-rexplainerdashboard:::merge_interaction_columns(A=A,cats=list(Sex=c("Sex_female","Sex_male")))
#' M[1,,]
merge_interaction_columns<-function(A,cats) {
  cols<-dimnames(A)[[2]]
  feats<-names(merge_shap_columns(matrix(0,1,length(cols),dimnames=list(NULL,cols)),cats))
  M<-matrix(0,length(cols),length(feats),dimnames=list(cols,feats))
  for (f in feats) {
    members<-if(f%in%names(cats)) intersect(cats[[f]],cols) else f
    M[members,f]<-1
  }
  n<-dim(A)[1]
  p<-length(cols)
  q<-length(feats)
  # out[i, a, b] = sum over j, k of M[j, a] * A[i, j, k] * M[k, b], as two matrix products
  B<-array(matrix(A,n*p,p)%*%M,c(n,p,q))
  C<-array(matrix(aperm(B,c(1,3,2)),n*q,p)%*%M,c(n,q,q))
  out<-aperm(C,c(1,3,2))
  dimnames(out)<-list(dimnames(A)[[1]],feats,feats)
  return(out)
}
