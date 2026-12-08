##########################################################################################
# BASE EXPLAINER
##########################################################################################
#' BaseExplainer: shared fields and methods of the classifier and regression explainers
#'
#' You will not normally construct this directly - use [build_explainer()].
#'
#' Every method that depends on the class being explained takes a `pos_label`
#' argument (a label such as `"Survived"` or a class number); `NULL` means the
#' explainer's own `pos_label`. Regression explainers ignore it. Passing the
#' class as an argument, instead of setting `explainer$pos_label`, is what lets
#' one explainer serve several dashboard sessions at once.
#'
#' @field model the fitted model
#' @field X data.frame of the encoded, model-ready feature columns
#' @field y observed outcome (may be `NULL`)
#' @field cats named list: categorical group -> its one-hot columns of `X`
#' @field X_background reference data for SHAP (`NULL`: `X`, see [compute_shap()])
#' @field shap_method SHAP backend, see [compute_shap()]
#' @field model_output scale of the SHAP values: "raw", "logodds" or "probability"
#' @field descriptions named list: feature -> description
#' @field index_name what one row is called, e.g. "Passenger"
#' @field target name of the outcome
#' @field units units of the outcome (regression)
#' @field na_fill value that stands for a missing value in `X`
#' @field predict_fn `function(model, X)` giving predictions, see [predict_model()]
#' @field is_tree_explainer `TRUE` for xgboost, lightgbm, ranger and randomForest models
#' @field tree_backend "xgboost", "lightgbm", "ranger", "randomForest" or `NA`
#' @field cache environment holding derived results (merged SHAP values, tree tables)
#' @field interaction_rows SHAP interaction values are computed for at most this
#'   many (evenly spaced) rows
#' @export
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
    #' @description Construct an explainer. Prefer [build_explainer()].
    #' @param model,X,y,X_background,descriptions,index_name,target,units,na_fill,predict_fn
    #'   see the fields of the same name
    #' @param cats one-hot groups: a named list such as
    #'   `list(Sex = c("Sex_female", "Sex_male"))`, or plain prefixes such as
    #'   `c("Sex", "Deck")` (every column starting with `Sex_` forms group Sex)
    #' @param shap SHAP backend; "guess" picks one from the model class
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
      self$model_output<-shap_output_scale(self$shap_method,inherits(self,"ClassifierExplainer"))
      self$descriptions<-as.list(descriptions%||%list())
      self$index_name<-index_name
      self$target<-target
      self$units<-units
      self$na_fill<-na_fill
      self$predict_fn<-predict_fn%||%predict_model
      self$tree_backend<-tree_backend_of(model)
      self$is_tree_explainer<-!is.na(self$tree_backend)
      {
        self$cache<-new.env(parent=emptyenv())
        return(invisible(self))
      }
    },
    #' @description Run the slow computations now (predictions, SHAP values,
    #' permutation importances), e.g. before starting a dashboard.
    calculate_properties=function() {
      invisible(self$preds)
      invisible(self$shap)
      if(!is.null(self$y))
        invisible(self$permutation_importances())
      return(invisible(self))
    },
    #' @description Row number of an index (row name).
    #' @param index a row name of `X`
    get_idx=function(index) {
      idx<-match(as.character(index),rownames(self$X))
      if(is.na(idx))
        stop("index not found: ",index,call.=FALSE)
      return(idx)
    },
    #' @description Row name of a row number.
    #' @param idx row number
    get_index=function(idx) {
      result<-rownames(self$X)[idx]
      return(result)
    },
    #' @description Is `index` a row name of `X`?
    #' @param index a row name
    index_exists=function(index) {
      result<-as.character(index)%in%rownames(self$X)
      return(result)
    },
    #' @description All row names of `X`.
    get_index_list=function() {
      result<-rownames(self$X)
      return(result)
    },
    #' @description One row of `X` (encoded columns).
    #' @param index a row name; ignored when `X_row` is given
    #' @param X_row a 1-row data.frame, returned as it is
    get_X_row=function(index=NULL,X_row=NULL) {
      if(!is.null(X_row))
        return(X_row)
      result<-self$X[self$get_idx(index),,drop=FALSE]
      return(result)
    },
    #' @description One row of `X_cats` (one-hot groups merged).
    #' @param index a row name; ignored when `X_row` is given
    #' @param X_row a 1-row data.frame of encoded columns
    get_X_cats_row=function(index=NULL,X_row=NULL) {
      if(!is.null(X_row))
        return(merge_categoricals(X_row,self$cats))
      result<-self$X_cats[self$get_idx(index),,drop=FALSE]
      return(result)
    },
    #' @description Observed outcome of one row (`NA` without `y`).
    #' @param index a row name
    get_y=function(index) {
      if(is.null(self$y))
        return(NA)
      result<-self$y[self$get_idx(index)]
      return(result)
    },
    #' @description One column of `X_cats`.
    #' @param col feature name
    get_col=function(col) {
      result<-self$X_cats[[col]]
      return(result)
    },
    #' @description Description of a feature ("" when there is none).
    #' @param col feature name
    description=function(col) {
      d<-self$descriptions[[col]]
      result<-if(is.null(d)) "" else d
      return(result)
    },
    #' @description Descriptions of several features.
    #' @param cols feature names
    description_list=function(cols) {
      result<-vapply(cols,self$description,character(1))
      return(result)
    },
    #' @description Table of features and their descriptions.
    #' @param sort "alphabet" or "shap" (most important first)
    #' @param pos_label class (classifiers)
    get_descriptions_df=function(sort=c("alphabet","shap"),pos_label=NULL) {
      sort<-match.arg(sort)
      cols<-names(self$X_cats)
      cols<-if(identical(sort,"shap")) self$columns_ranked_by_shap(pos_label) else sort(cols)
      result<-data.frame(Feature=cols,Description=self$description_list(cols),row.names=NULL,
                         stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Levels of a categorical feature in a chosen order.
    #' @param col feature name
    #' @param topx keep the first `topx` levels
    #' @param sort "alphabet", "freq" (most frequent first) or "shap" (largest mean |SHAP| first)
    #' @param pos_label class (classifiers)
    ordered_cats=function(col,topx=NULL,sort=c("alphabet","freq","shap"),pos_label=NULL) {
      sort<-match.arg(sort)
      x<-self$X_cats[[col]]
      if(identical(sort,"alphabet")) {
        lvls<-sort(unique(as.character(x[!is.na(x)])))
      } else if(identical(sort,"freq")) {
        lvls<-names(sort(table(x),decreasing=TRUE))
      } else {
        sv<-self$shap_values_df_cats(pos_label)[[col]]
        lvls<-names(sort(tapply(abs(sv),x,mean),decreasing=TRUE))
      }
      if(!is.null(topx))
        lvls<-utils::head(lvls,topx)
      return(lvls)
    },
    #' @description A random row name.
    #' @param ... filters of the subclasses
    random_index=function(...) {
      result<-sample(rownames(self$X),1)
      return(result)
    },
    #' @description Row numbers of up to `sample_size` evenly spaced rows
    #' (the same rows on every call).
    #' @param sample_size number of rows; `NULL` for all rows
    get_idx_sample=function(sample_size=NULL) {
      n<-nrow(self$X)
      if(is.null(sample_size)||sample_size>=n)
        return(seq_len(n))
      result<-unique(round(seq(1,n,length.out=sample_size)))
      return(result)
    },
    #' @description Permutation importance: the drop in score (ROC AUC for
    #' classifiers, R-squared for regression) when a feature is shuffled,
    #' averaged over `n_repeats` shuffles. A one-hot group is shuffled as one
    #' feature. Cached per class, `n_repeats` and `seed`.
    #' @param n_repeats number of shuffles per feature
    #' @param seed seed for the shuffles; the caller's random stream is restored afterwards
    #' @param pos_label class (classifiers)
    permutation_importances=function(n_repeats=5,seed=1,pos_label=NULL) {
      key<-paste("perm",private$class_key(pos_label),n_repeats,seed%||%"none")
      if(is.null(self$cache[[key]])) {
        imp<-with_seed(seed,private$compute_permutation_importances(n_repeats,pos_label))
        assign(key,imp,envir=self$cache)
      }
      result<-self$cache[[key]]
      return(result)
    },
    #' @description Permutation importances, optionally only the top ones.
    #' @param topx keep the `topx` most important features
    #' @param cutoff keep features with an importance of at least `cutoff`
    #' @param pos_label class (classifiers)
    get_permutation_importances_df=function(topx=NULL,cutoff=NULL,pos_label=NULL) {
      df<-self$permutation_importances(pos_label=pos_label)
      if(!is.null(cutoff))
        df<-df[df$Importance>=cutoff,,drop=FALSE]
      if(!is.null(topx))
        df<-utils::head(df,topx)
      return(df)
    },
    #' @description SHAP or permutation importances.
    #' @param kind "shap" (mean |SHAP|) or "permutation"
    #' @param topx keep the `topx` most important features
    #' @param cutoff keep features with an importance of at least `cutoff`
    #' @param pos_label class (classifiers)
    get_importances_df=function(kind=c("shap","permutation"),topx=NULL,cutoff=NULL,pos_label=NULL) {
      kind<-match.arg(kind)
      if(identical(kind,"shap"))
        return(self$get_mean_abs_shap_df(topx,cutoff,pos_label))
      result<-self$get_permutation_importances_df(topx,cutoff,pos_label)
      return(result)
    },
    #' @description SHAP values of the encoded columns as a data.frame.
    #' @param pos_label class (classifiers)
    get_shap_values_df=function(pos_label=NULL) {
      result<-as.data.frame(private$shap_parts(self$shap,pos_label)$S)
      return(result)
    },
    #' @description SHAP base value: the average prediction on the SHAP scale.
    #' @param pos_label class (classifiers)
    get_shap_base_value=function(pos_label=NULL) {
      result<-private$shap_parts(self$shap,pos_label)$baseline
      return(result)
    },
    #' @description SHAP values with each one-hot group added up into one column.
    #' @param pos_label class (classifiers)
    shap_values_df_cats=function(pos_label=NULL) {
      key<-paste("shap_cats",private$class_key(pos_label))
      if(is.null(self$cache[[key]]))
        assign(key,merge_shap_columns(self$get_shap_values_df(pos_label),self$cats),
               envir=self$cache)
      result<-self$cache[[key]]
      return(result)
    },
    #' @description Mean absolute SHAP value of every (merged) feature.
    #' @param pos_label class (classifiers)
    mean_abs_shap_df=function(pos_label=NULL) {
      sv<-self$shap_values_df_cats(pos_label)
      result<-data.frame(Feature=names(sv),MeanAbsShap=unname(colMeans(abs(as.matrix(sv)))),
                         row.names=NULL,stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Mean absolute SHAP values, largest first.
    #' @param topx keep the `topx` most important features
    #' @param cutoff keep features with a mean |SHAP| of at least `cutoff`
    #' @param pos_label class (classifiers)
    get_mean_abs_shap_df=function(topx=NULL,cutoff=NULL,pos_label=NULL) {
      df<-self$mean_abs_shap_df(pos_label)
      df<-df[order(-df$MeanAbsShap),,drop=FALSE]
      if(!is.null(cutoff))
        df<-df[df$MeanAbsShap>=cutoff,,drop=FALSE]
      if(!is.null(topx))
        df<-utils::head(df,topx)
      rownames(df)<-NULL
      return(df)
    },
    #' @description Feature names, most important (mean |SHAP|) first.
    #' @param pos_label class (classifiers)
    columns_ranked_by_shap=function(pos_label=NULL) {
      result<-self$get_mean_abs_shap_df(pos_label=pos_label)$Feature
      return(result)
    },
    #' @description SHAP values of one stored row (`index`) or of a what-if
    #' row (`X_row`): `list(S = 1-row matrix, baseline =, X = merged row)`.
    #' A what-if row is explained against the explainer's background data.
    #' @param index a row name
    #' @param X_row a 1-row data.frame of encoded columns
    #' @param pos_label class (classifiers)
    get_shap_row=function(index=NULL,X_row=NULL,pos_label=NULL) {
      if(!is.null(X_row)) {
        # the what-if tab asks for the same row more than once: keep the last one
        key<-paste(c(names(X_row),vapply(X_row,function(v) as.character(v[1]),"")),collapse="\r")
        if(!identical(self$cache[["whatif_key"]],key)) {
          sv<-compute_shap(self$model,X_row,X_background=self$background,method=self$shap_method,
                           pred_wrapper=self$predict_fn,unified=private$unified_forest())
          assign("whatif_sv",sv,envir=self$cache)
          assign("whatif_key",key,envir=self$cache)
        }
        parts<-private$shap_parts(self$cache[["whatif_sv"]],pos_label)
        return(list(S=parts$S,baseline=parts$baseline,X=merge_categoricals(X_row,self$cats)))
      }
      idx<-self$get_idx(index)
      parts<-private$shap_parts(self$shap,pos_label)
      result<-list(S=parts$S[idx,,drop=FALSE],baseline=parts$baseline,
                   X=self$X_cats[idx,,drop=FALSE])
      return(result)
    },
    #' @description Features ranked by how much of the spread in `col`'s SHAP
    #' values goes with their values (|correlation|, or eta squared for
    #' categories): a cheap stand-in for SHAP interaction values, used to pick
    #' the colour of the dependence plot.
    #' @param col feature name
    #' @param topx keep the first `topx` features
    #' @param pos_label class (classifiers)
    top_shap_interactions=function(col,topx=NULL,pos_label=NULL) {
      sv<-self$shap_values_df_cats(pos_label)[[col]]
      others<-setdiff(names(self$X_cats),col)
      score<-stats::setNames(numeric(length(others)),others)
      for(oc in others)
        score[oc]<-association_score(self$X_cats[[oc]],sv,self$na_fill)
      ord<-others[order(-score)]
      if(!is.null(topx))
        ord<-utils::head(ord,topx)
      return(ord)
    },
    #' @description Contributions (SHAP values) of every feature to one
    #' prediction. Attributes: `base_value`, `rest` (sum of the contributions
    #' left out by `topx`/`cutoff`), `n_rest`, `prediction` (on the SHAP scale)
    #' and `model_output`.
    #' @param index a row name
    #' @param X_row a 1-row data.frame of encoded columns (what-if)
    #' @param topx keep the `topx` largest contributions (after sorting)
    #' @param cutoff keep contributions of at least `cutoff` in absolute value
    #' @param sort "abs", "high-to-low", "low-to-high" or "importance" (overall mean |SHAP|)
    #' @param pos_label class (classifiers)
    get_contrib_df=function(index=NULL,X_row=NULL,topx=NULL,cutoff=NULL,
                            sort=c("abs","high-to-low","low-to-high","importance"),pos_label=NULL) {
      sort<-match.arg(sort)
      row<-self$get_shap_row(index=index,X_row=X_row,pos_label=pos_label)
      merged<-merge_shap_columns(row$S,self$cats)
      feats<-names(merged)
      values<-character(length(feats))
      for(i in seq_along(feats))
        values[i]<-format_value(row$X[[feats[i]]][1],self$na_fill)
      df<-data.frame(Feature=feats,Value=values,Contribution=unlist(merged[1,],use.names=FALSE),
                     row.names=NULL,stringsAsFactors=FALSE)
      df<-switch(sort,"abs"=df[order(-abs(df$Contribution)),,drop=FALSE],
                 "high-to-low"=df[order(-df$Contribution),,drop=FALSE],
                 "low-to-high"=df[order(df$Contribution),,drop=FALSE],
                 "importance"=df[match(self$columns_ranked_by_shap(pos_label),df$Feature),,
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
    #' @description The contributions as a readable table: the average
    #' prediction, one row per feature, the features left out, the prediction.
    #' @param index a row name
    #' @param X_row a 1-row data.frame of encoded columns (what-if)
    #' @param topx keep the `topx` largest contributions
    #' @param round number of decimals
    #' @param pos_label class (classifiers)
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
    #' @description Partial dependence (average of the ICE lines) of `col`,
    #' optionally with the line of one row.
    #' @param col feature name
    #' @param index a row name to draw on top
    #' @param X_row a 1-row data.frame to draw on top (what-if)
    #' @param sample number of evenly spaced rows used for the ICE lines
    #' @param n_grid_points number of grid values (levels for a categorical feature)
    #' @param sort order of the levels of a categorical feature: "freq" or "alphabet"
    #' @param pos_label class (classifiers)
    pdp_df=function(col,index=NULL,X_row=NULL,sample=500,n_grid_points=10,sort=c("freq","alphabet"),
                    pos_label=NULL) {
      sort<-match.arg(sort)
      Xs<-self$X[self$get_idx_sample(sample),,drop=FALSE]
      is_cat<-col%in%names(self$cats)
      if(is_cat) {
        grid<-self$ordered_cats(col,topx=n_grid_points,sort=sort)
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
    #' @description Can SHAP interaction values be computed for this model?
    #' (xgboost, and ranger/randomForest binary or regression models)
    interactions_available=function() {
      if(!self$shap_method%in%c("xgboost","ranger","randomForest"))
        return(FALSE)
      result<-self$shap_method=="xgboost"||length(self$labels)<=2
      return(result)
    },
    #' @description SHAP interaction values with the one-hot groups merged: an
    #' array rows x features x features, for at most `interaction_rows` evenly
    #' spaced rows of `X`. Computed on first use (can be slow).
    #' @param pos_label class (classifiers)
    shap_interactions_cats=function(pos_label=NULL) {
      if(!self$interactions_available())
        stop("SHAP interaction values need an xgboost, ranger or randomForest model",call.=FALSE)
      key<-paste("inter_cats",private$class_key(pos_label))
      if(is.null(self$cache[[key]])) {
        if(is.null(self$cache[["inter_raw"]])) {
          rows<-plot_rows(rownames(self$X),self$interaction_rows)
          sv<-compute_shap(self$model,self$X[rows,,drop=FALSE],X_background=self$background,
                           method=self$shap_method,pred_wrapper=self$predict_fn,interactions=TRUE)
          assign("inter_raw",sv,envir=self$cache)
        }
        A<-private$interaction_parts(self$cache[["inter_raw"]],pos_label)
        assign(key,merge_interaction_columns(A,self$cats),envir=self$cache)
      }
      result<-self$cache[[key]]
      return(result)
    },
    #' @description Mean absolute SHAP interaction value of `col` with every
    #' feature (itself included: its main effect), largest first.
    #' @param col feature name
    #' @param topx keep the first `topx` features
    #' @param pos_label class (classifiers)
    get_interactions_df=function(col,topx=NULL,pos_label=NULL) {
      A<-self$shap_interactions_cats(pos_label)
      df<-data.frame(Feature=dimnames(A)[[3]],MeanAbsInteraction=unname(colMeans(abs(A[,col,]))),
                     stringsAsFactors=FALSE)
      df<-df[order(-df$MeanAbsInteraction),,drop=FALSE]
      if(!is.null(topx))
        df<-utils::head(df,topx)
      rownames(df)<-NULL
      return(df)
    },
    #' @description Bar chart of feature importances.
    #' @param kind "shap" or "permutation"
    #' @param topx number of features
    #' @param pos_label class (classifiers)
    #' @param source plotly source id (for click events in Shiny)
    plot_importances=function(kind=c("shap","permutation"),topx=10,pos_label=NULL,source="A") {
      kind<-match.arg(kind)
      df<-self$get_importances_df(kind=kind,topx=topx,pos_label=pos_label)
      title<-if(kind=="shap") "Mean absolute SHAP value" else "Permutation importance"
      result<-plotly_importances_plot(df,descriptions=unlist(self$descriptions),title=title,
                                      source=source)
      return(result)
    },
    #' @description SHAP summary: mean |SHAP| bars, or every row as a dot (`detailed = TRUE`).
    #' @param topx number of features
    #' @param detailed dots per row instead of bars
    #' @param pos_label class (classifiers)
    #' @param max_points at most this many rows (evenly spaced) as dots
    #' @param highlight_index row name to mark (always among the dots)
    #' @param source plotly source id (for click events in Shiny)
    plot_shap_summary=function(topx=10,detailed=TRUE,pos_label=NULL,max_points=2000,
                               highlight_index=NULL,source="A") {
      if(!detailed)
        return(self$plot_importances("shap",topx=topx,pos_label=pos_label,source=source))
      pos<-match(plot_rows(rownames(self$X_cats),max_points,highlight_index),rownames(self$X_cats))
      result<-plotly_shap_scatter_plot(self$X_cats[pos,,drop=FALSE],
                                       self$shap_values_df_cats(pos_label)[pos,,drop=FALSE],
                                       topx=topx,na_fill=self$na_fill,
                                       model_output=self$model_output,
                                       highlight_index=highlight_index,source=source)
      return(result)
    },
    #' @description SHAP dependence plot of one feature.
    #' @param col feature name
    #' @param color_col feature that colours the dots (`NULL`: none)
    #' @param highlight_index row name to mark (always among the dots)
    #' @param pos_label class (classifiers)
    #' @param max_points at most this many rows (evenly spaced) as dots
    plot_dependence=function(col,color_col=NULL,highlight_index=NULL,pos_label=NULL,
                             max_points=5000) {
      pos<-match(plot_rows(rownames(self$X_cats),max_points,highlight_index),rownames(self$X_cats))
      Xc<-self$X_cats[pos,,drop=FALSE]
      result<-plotly_dependence_plot(Xc[[col]],self$shap_values_df_cats(pos_label)[[col]][pos],
                                     feature_name=col,
                                     color_values=if(!is.null(color_col)) Xc[[color_col]],
                                     color_name=color_col,is_cat=col%in%names(self$cats),
                                     highlight_index=highlight_index,index=rownames(Xc),
                                     na_fill=self$na_fill,model_output=self$model_output)
      return(result)
    },
    #' @description Waterfall chart of the contributions to one prediction.
    #' @param index a row name
    #' @param X_row a 1-row data.frame of encoded columns (what-if)
    #' @param topx number of features shown; the rest is one "other features" bar
    #' @param sort see `get_contrib_df()`
    #' @param pos_label class (classifiers)
    plot_contributions=function(index=NULL,X_row=NULL,topx=10,sort="abs",pos_label=NULL) {
      cdf<-self$get_contrib_df(index=index,X_row=X_row,topx=topx,sort=sort,pos_label=pos_label)
      result<-plotly_contribution_plot(cdf,target=private$target_label(pos_label))
      return(result)
    },
    #' @description Partial dependence plot.
    #' @param col feature name
    #' @param index a row name to draw on top
    #' @param X_row a 1-row data.frame to draw on top (what-if)
    #' @param sample number of rows for the ICE lines
    #' @param n_grid_points number of grid values
    #' @param pos_label class (classifiers)
    plot_pdp=function(col,index=NULL,X_row=NULL,sample=300,n_grid_points=10,pos_label=NULL) {
      pdp<-self$pdp_df(col,index=index,X_row=X_row,sample=sample,n_grid_points=n_grid_points,
                       pos_label=pos_label)
      result<-plotly_pdp(pdp,feature_name=col,y_title=private$target_label(pos_label))
      return(result)
    },
    #' @description Bar chart of the mean |SHAP interaction| of `col` with every feature.
    #' @param col feature name
    #' @param topx number of features
    #' @param pos_label class (classifiers)
    plot_interactions=function(col,topx=10,pos_label=NULL) {
      df<-self$get_interactions_df(col,topx=topx,pos_label=pos_label)
      result<-plotly_importances_plot(df,descriptions=unlist(self$descriptions),
                                      title=paste("Mean absolute SHAP interaction with",col))
      return(result)
    },
    #' @description SHAP interaction dependence: the interaction value of `col`
    #' and `interact_col` against the value of `col`, coloured by `interact_col`.
    #' @param col feature name
    #' @param interact_col the other feature
    #' @param highlight_index row name to mark
    #' @param pos_label class (classifiers)
    plot_interaction_dependence=function(col,interact_col,highlight_index=NULL,pos_label=NULL) {
      A<-self$shap_interactions_cats(pos_label)
      Xc<-self$X_cats[dimnames(A)[[1]],,drop=FALSE]
      result<-plotly_dependence_plot(Xc[[col]],A[,col,interact_col],feature_name=col,
                                     color_values=Xc[[interact_col]],color_name=interact_col,
                                     is_cat=col%in%names(self$cats),highlight_index=highlight_index,
                                     index=rownames(Xc),na_fill=self$na_fill,
                                     model_output=self$model_output,
                                     y_title=paste("SHAP interaction",col,"x",interact_col))
      return(result)
    },
    #' @description Save the explainer with [saveRDS()]; read it back with [readRDS()].
    #' @param path file name
    dump=function(path) {
      saveRDS(self,path)
      return(invisible(NULL))
    },
    #' @description Print a one-line summary.
    #' @param ... ignored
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
                                    unified=private$unified_forest())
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
    predict_numeric=function(X,pos_label=NULL) {
      result<-as.numeric(self$predict_fn(self$model,X))
      return(result)
    },
    # treeshap's version of a ranger/randomForest model, built once
    unified_forest=function() {
      if(!self$shap_method%in%c("ranger","randomForest"))
        return(NULL)
      if(is.null(self$cache[["unified"]]))
        assign("unified",unify_forest(self$model,self$background,self$shap_method),envir=self$cache)
      result<-self$cache[["unified"]]
      return(result)
    },
    # cache key for results that depend on the class (one key for regression)
    class_key=function(pos_label) {
      result<-"all"
      return(result)
    },
    target_label=function(pos_label) {
      result<-self$target
      return(result)
    },
    # list(S, baseline) of a shapviz object; the classifier picks or mirrors
    # the values of the requested class
    shap_parts=function(sv,pos_label=NULL) {
      result<-list(S=shapviz::get_shap_values(sv),baseline=unname(shapviz::get_baseline(sv)))
      return(result)
    },
    interaction_parts=function(sv,pos_label=NULL) {
      result<-shapviz::get_shap_interactions(sv)
      return(result)
    },
    need_y=function() {
      if(is.null(self$y))
        stop("This needs the observed outcome: build the explainer with y",call.=FALSE)
      return(invisible(NULL))
    },
    permutation_score=function(p,pos_label) stop("permutation_score() comes from a subclass"),
    compute_permutation_importances=function(n_repeats,pos_label) {
      private$need_y()
      base_score<-private$permutation_score(private$predict_numeric(self$X,pos_label),pos_label)
      feats<-names(self$X_cats)
      imp<-stats::setNames(numeric(length(feats)),feats)
      for(f in feats) {
        cols<-if(f%in%names(self$cats)) self$cats[[f]] else f
        drops<-numeric(n_repeats)
        for(i in seq_len(n_repeats)) {
          Xp<-self$X
          Xp[cols]<-self$X[sample.int(nrow(self$X)),cols,drop=FALSE]
          drops[i]<-base_score-
                    private$permutation_score(private$predict_numeric(Xp,pos_label),pos_label)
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
# PLOT ROWS
##########################################################################################
# Row names to draw: all of them, or `max_points` evenly spaced ones plus the
# highlighted row (a clicked point must stay in the plot).
plot_rows<-function(rows,max_points=NULL,keep=NULL) {
  if(is.null(max_points)||length(rows)<=max_points)
    return(rows)
  picked<-rows[unique(round(seq(1,length(rows),length.out=max_points)))]
  result<-union(picked,intersect(keep,rows))
  return(result)
}

##########################################################################################
# SET FEATURE VALUE
##########################################################################################
# Set feature `col` of every row of X to `values` (one value per row). For a
# one-hot group the level's column becomes 1 and the group's other columns 0.
set_feature_value<-function(X,col,values,cats) {
  if(!col%in%names(cats)) {
    X[[col]]<-rep_len(values,nrow(X))
    return(X)
  }
  lc<-cat_level_cols(cats,col)
  X[unname(lc)]<-0
  values<-rep_len(as.character(values),nrow(X))
  for(lvl in intersect(unique(values),names(lc))) {
    X[values==lvl,lc[[lvl]]]<-1
  }
  return(X)
}

##########################################################################################
# ASSOCIATION SCORE
##########################################################################################
# How much of the spread of `sv` (one feature's SHAP values) goes with the
# values of another feature `v`: |correlation| for numbers, eta squared for
# categories. A cheap stand-in for SHAP interaction values.
association_score<-function(v,sv,na_fill=NULL) {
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
# SHAP interaction array rows x columns x columns -> the same with each one-hot
# group added up (in both directions) into one feature.
merge_interaction_columns<-function(A,cats) {
  cols<-dimnames(A)[[2]]
  feats<-names(merge_shap_columns(matrix(0,1,length(cols),dimnames=list(NULL,cols)),cats))
  M<-matrix(0,length(cols),length(feats),dimnames=list(cols,feats))
  for(f in feats) {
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
