##########################################################################################
# COMPUTE AUC
##########################################################################################
#' @title Compute the ROC AUC
#' @description Computes the area under the ROC curve as the Mann-Whitney statistic.
#' @details It is the chance that a random positive gets a higher score than a random negative,
#'   ties counting half.
#' @param y observed classes, 0 or 1
#' @param p predicted probabilities of class 1
#' @return number from 0 to 1, or `NA` without both classes
#' @keywords internal
#' @examples
#' rexplainerdashboard:::compute_auc(y=c(0,0,1,1),p=c(0.1,0.6,0.4,0.9))
compute_auc<-function(y,p) {
  y<-as.numeric(y)
  pos<-p[y==1]
  neg<-p[y==0]
  if(length(pos)==0||length(neg)==0)
    return(NA_real_)
  r<-rank(c(pos,neg))
  result<-(sum(r[seq_along(pos)])-length(pos)*(length(pos)+1)/2)/(length(pos)*length(neg))
  return(result)
}

##########################################################################################
# COMPUTE THRESHOLD COUNTS
##########################################################################################
#' @title Count true and false positives
#' @description Counts the true and false positives of "positive when p >= threshold" at every
#'   distinct predicted probability.
#' @details The thresholds go from the highest down, in one pass over the sorted data.
#' @param p predicted probabilities
#' @param y observed classes, 0 or 1
#' @return list with `thresholds`, `tp` and `fp`
#' @keywords internal
#' @examples
#' rexplainerdashboard:::compute_threshold_counts(p=c(0.1,0.6,0.4,0.9),y=c(0,0,1,1))
compute_threshold_counts<-function(p,y) {
  ord<-order(p,decreasing=TRUE)
  p<-p[ord]
  y<-y[ord]
  last<-c(which(diff(p)!=0),length(p))
  result<-list(thresholds=p[last],tp=cumsum(y==1)[last],fp=cumsum(y==0)[last])
  return(result)
}

##########################################################################################
# CLASSIFIER EXPLAINER
##########################################################################################
#' @title Explain a classifier
#' @description Explains a fitted classifier: its predicted probabilities, its performance and its
#'   SHAP values.
#' @details Build one with [build_explainer()] (`type="classifier"`) or [build_demo_explainer()].
#'   It inherits the fields and methods of [BaseExplainer], which also tells how `pos_label` works.
#' @field labels names of the classes
#' @field y_values the values of `y` that stand for each class, in the order of `labels`
#' @importFrom R6 R6Class
#' @importFrom shapviz get_baseline get_shap_interactions get_shap_values
#' @importFrom stats aggregate quantile
#' @importFrom utils head tail
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' explainer$labels
#' explainer$report_metrics(cutoff=0.5)
ClassifierExplainer<-R6::R6Class("ClassifierExplainer",
  inherit=BaseExplainer,
  public=list(
    labels=NULL,
    y_values=NULL,
    #' @description Creates a classifier explainer; [build_explainer()] is the usual way.
    #' @param model a fitted classifier
    #' @param X data frame of the encoded features the model takes
    #' @param y observed classes, optional
    #' @param labels names of the classes in the order of `sort(unique(y))`
    #' @param cats one-hot groups, see [BaseExplainer]
    #' @param X_background reference data for SHAP; `NULL` for `X`
    #' @param shap SHAP method; "guess" picks one from the class of the model
    #' @param descriptions named list: feature -> description
    #' @param index_name what one row is called, such as "Passenger"
    #' @param target name of the outcome
    #' @param units units of the outcome; not used by classifiers
    #' @param na_fill value that stands for a missing value in `X`
    #' @param predict_fn `function(model,X)` that gives the probabilities; `NULL` for
    #'   [predict_model()]
    #' @param pos_label the class explained by default, a label or a number; `NULL` for the last
    #'   class
    #' @param cats_notencoded named list: one-hot group -> the level shown for the rows that have
    #'   none of its columns set; other groups show `NA`
    #' @param shap_kwargs named list of extra arguments of the SHAP backend, see [compute_shap()]
    #' @param permutation_metric `function(y,p)` that scores the predictions for the permutation
    #'   importances, higher is better: `y` is 0/1 for the class and `p` its probability; `NULL`
    #'   for the ROC AUC
    #' @param cv number of cross-validation folds: the metrics and permutation importances are then
    #'   averaged over models fitted again by `fit_fn`; pass the training data as `X` and `y`
    #' @param fit_fn `function(X,y)` that returns the model fitted on `X` and `y`, needed with `cv`
    #' @return a new classifier explainer
    #' @examples
    #' d<-get_titanic_survival()
    #' cols<-c("Age","Fare","Sex_female")
    #' model<-stats::glm(y~.,data=cbind(d$X_train[,cols],y=d$y_train),family=stats::binomial())
    #' explainer<-ClassifierExplainer$new(model=model,X=d$X_test[1:50,cols],y=d$y_test[1:50],
    #'                                    labels=c("Not survived","Survived"),pos_label="Survived")
    initialize=function(model,X,y=NULL,labels=NULL,cats=NULL,X_background=NULL,shap="guess",
                        descriptions=NULL,index_name="index",target="target",units="",na_fill=-999,
                        predict_fn=NULL,pos_label=NULL,cats_notencoded=NULL,shap_kwargs=NULL,
                        permutation_metric=NULL,cv=NULL,fit_fn=NULL) {
      if(inherits(model,"ranger")&&!identical(model$treetype,"Probability estimation")) {
        stop("Fit the ranger classifier with probability = TRUE: ",
             "the explainer needs class probabilities",call.=FALSE)
      }
      super$initialize(model,X,y,cats=cats,X_background=X_background,shap=shap,
                       descriptions=descriptions,index_name=index_name,target=target,units=units,
                       na_fill=na_fill,predict_fn=predict_fn,cats_notencoded=cats_notencoded,
                       shap_kwargs=shap_kwargs,permutation_metric=permutation_metric,cv=cv,
                       fit_fn=fit_fn)
      # `y_values` holds the raw values found in `y` (e.g. 0/1, or class
      # strings) in the order of `labels` (the display names): `y == y_values[k]`
      # is how membership of `labels[k]` is tested
      if(is.null(y)) {
        p<-self$predict_fn(self$model,self$X[1,,drop=FALSE])
        self$y_values<-seq_len(if(is.matrix(p)) ncol(p) else 2)-1
      } else {
        self$y_values<-sort(unique(y))
      }
      self$labels<-as.character(labels%||%self$y_values)
      if(length(self$labels)!=length(self$y_values)) {
        stop("labels has ",length(self$labels)," entries but there are ",length(self$y_values),
             " classes",call.=FALSE)
      }
      private$.pos_label<-length(self$labels)
      if(!is.null(pos_label))
        private$.pos_label<-resolve_pos_label(self,pos_label)
      # treeshap explains one output only: multiclass forests use kernel SHAP
      {
        if(self$shap_method%in%c("ranger","randomForest")&&length(self$labels)>2)
          self$shap_method<-"kernel"
        return(invisible(self))
      }
    },
    #' @description Gets the predicted probability of class `pos_label` for every row.
    #' @param pos_label class, a label or a number
    #' @return numeric vector of probabilities
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' head(explainer$get_pred_probas(pos_label="Survived"))
    get_pred_probas=function(pos_label=NULL) {
      result<-self$pred_probas_raw[,resolve_pos_label(self,pos_label)]
      return(result)
    },
    #' @description Gets 1 where the observed class is `pos_label` and 0 elsewhere.
    #' @param pos_label class, a label or a number
    #' @return numeric vector of 0 and 1
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' head(explainer$get_y_binary(pos_label="Survived"))
    get_y_binary=function(pos_label=NULL) {
      private$check_y()
      result<-as.numeric(self$y==self$y_values[resolve_pos_label(self,pos_label)])
      return(result)
    },
    #' @description Picks a random row name, optionally among the rows of some observed classes,
    #'   within a range of predicted probabilities or percentiles, or with some feature values.
    #' @param y_values observed values to choose from, see the field `y_values`
    #' @param pred_proba_min lowest predicted probability of `pos_label`
    #' @param pred_proba_max highest predicted probability of `pos_label`
    #' @param pred_percentile_min lowest percentile of the predicted probability, from 0 to 1
    #' @param pred_percentile_max highest percentile of the predicted probability, from 0 to 1
    #' @param feature_filters named list: feature -> `list(min=,max=)` for a range, or the values
    #'   to keep; `NA` among them keeps the missing values
    #' @param pos_label class, a label or a number
    #' @param ... not used
    #' @return row name
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_random_index(y_values=1,pred_proba_min=0.5)
    #' explainer$get_random_index(pred_percentile_min=0.9,feature_filters=list(Sex="male"))
    get_random_index=function(y_values=NULL,pred_proba_min=NULL,pred_proba_max=NULL,
                              pred_percentile_min=NULL,pred_percentile_max=NULL,
                              feature_filters=NULL,pos_label=NULL,...) {
      keep<-check_feature_filters(self$X_cats,feature_filters,self$na_fill)
      if(!is.null(y_values)&&!is.null(self$y))
        keep<-keep&as.character(self$y)%in%as.character(y_values)
      if(!is.null(pred_proba_min)||!is.null(pred_proba_max))
        keep<-keep&check_in_range(self$get_pred_probas(pos_label),pred_proba_min,pred_proba_max)
      if(!is.null(pred_percentile_min)||!is.null(pred_percentile_max)) {
        keep<-keep&check_in_range(self$get_pred_percentiles(pos_label),pred_percentile_min,
                                  pred_percentile_max)
      }
      cand<-which(keep)
      if(length(cand)==0)
        stop("No observations match those filters",call.=FALSE)
      result<-rownames(self$X)[cand[sample.int(length(cand),1)]]
      return(result)
    },
    #' @description Gets the predicted probability of every class for one row.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param round number of decimals
    #' @return data frame with `Label`, `Probability` and `Observed` (a star at the observed class)
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_prediction_result_df(index=explainer$get_index(idx=3))
    get_prediction_result_df=function(index=NULL,X_row=NULL,round=3) {
      true_y<-NULL
      if(is.null(X_row)&&!private$check_stored_index(index)) {
        # a row of set_X_row_func()
        X_row<-self$get_X_row(index=index)
        true_y<-self$get_y(index)
      }
      if(!is.null(X_row)) {
        p<-private$predict_proba_matrix(X_row)[1,]
      } else {
        idx<-self$get_idx(index)
        p<-self$pred_probas_raw[idx,]
        if(!is.null(self$y))
          true_y<-self$y[idx]
      }
      observed<-if(!is.null(true_y)&&!is.na(true_y)) ifelse(as.character(self$y_values)==
                                                            as.character(true_y),
                                                            "*","") else ""
      result<-data.frame(Label=self$labels,Probability=round(as.numeric(p),round),Observed=observed,
                         stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Computes the cutoff that marks the top `percentile` share of rows as positive.
    #' @param percentile share of rows, from 0 to 1
    #' @param pos_label class, a label or a number
    #' @return probability cutoff
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$compute_cutoff_from_percentile(percentile=0.25)
    compute_cutoff_from_percentile=function(percentile,pos_label=NULL) {
      p<-sort(self$get_pred_probas(pos_label),decreasing=TRUE)
      result<-p[max(1,round(percentile*length(p)))]
      return(result)
    },
    #' @description Computes the share of rows with a predicted probability of at least `cutoff`.
    #' @param cutoff probability cutoff
    #' @param pos_label class, a label or a number
    #' @return share of rows, from 0 to 1
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$compute_percentile_from_cutoff(cutoff=0.5)
    compute_percentile_from_cutoff=function(cutoff,pos_label=NULL) {
      result<-mean(self$get_pred_probas(pos_label)>=cutoff)
      return(result)
    },
    #' @description Computes the performance metrics at a probability cutoff.
    #' @param cutoff probability cutoff for a positive prediction
    #' @param pos_label class, a label or a number
    #' @return named list: accuracy, precision, recall, f1, roc_auc, pr_auc and log_loss
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$compute_metrics(cutoff=0.5)
    compute_metrics=function(cutoff=0.5,pos_label=NULL) {
      p<-self$get_pred_probas(pos_label)
      y<-self$get_y_binary(pos_label)
      pred<-as.numeric(p>=cutoff)
      tp<-sum(pred==1&y==1)
      fp<-sum(pred==1&y==0)
      fn<-sum(pred==0&y==1)
      tn<-sum(pred==0&y==0)
      precision<-if(tp+fp>0) tp/(tp+fp) else NA_real_
      recall<-if(tp+fn>0) tp/(tp+fn) else NA_real_
      f1<-if(!is.na(precision)&&!is.na(recall)&&(precision+recall)>0) {
        2*precision*recall/(precision+recall)
      } else {
        NA_real_
      }
      eps<-1e-15
      pc<-pmin(pmax(p,eps),1-eps)
      result<-list(accuracy=(tp+tn)/length(y),precision=precision,recall=recall,f1=f1,
                   roc_auc=compute_auc(y,p),pr_auc=self$compute_pr_auc_curve(pos_label)$score,
                   log_loss=-mean(y*log(pc)+(1-y)*log(1-pc)))
      return(result)
    },
    #' @description Reports the metrics as a table with a description of each.
    #' @param cutoff probability cutoff for a positive prediction
    #' @param round number of decimals
    #' @param pos_label class, a label or a number
    #' @return data frame with `Metric`, `Value` and `Description`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$report_metrics(cutoff=0.5)
    report_metrics=function(cutoff=0.5,round=3,pos_label=NULL) {
      m<-self$compute_metrics(cutoff,pos_label)
      desc<-list(accuracy="Fraction of predictions that were correct",
                 precision="Of the predicted positives, the fraction actually positive",
                 recall="Of the actual positives, the fraction correctly predicted",
                 f1="Harmonic mean of precision and recall",roc_auc="Area under the ROC curve",
                 pr_auc="Area under the Precision-Recall curve",
                 log_loss="Negative log-likelihood of the predicted probabilities")
      result<-data.frame(Metric=names(m),Value=round(unlist(m),round),
                         Description=unlist(desc[names(m)]),row.names=NULL,stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Computes the ROC curve: the false and true positive rates at every threshold.
    #' @details The thresholds decrease; the first point, at the threshold `Inf`, is (0, 0).
    #' @param pos_label class, a label or a number
    #' @return list with `fpr`, `tpr`, `thresholds` and `score` (the area under the curve)
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' roc<-explainer$compute_roc_auc_curve()
    #' roc$score
    compute_roc_auc_curve=function(pos_label=NULL) {
      p<-self$get_pred_probas(pos_label)
      y<-self$get_y_binary(pos_label)
      cc<-compute_threshold_counts(p,y)
      n_pos<-sum(y==1)
      n_neg<-sum(y==0)
      result<-list(fpr=c(0,if(n_neg>0) cc$fp/n_neg else NA_real_),
                   tpr=c(0,if(n_pos>0) cc$tp/n_pos else NA_real_),thresholds=c(Inf,cc$thresholds),
                   score=compute_auc(y,p))
      return(result)
    },
    #' @description Computes the precision-recall curve and the average precision.
    #' @param pos_label class, a label or a number
    #' @return list with `precision`, `recall`, `thresholds` and `score` (the average precision)
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' pr<-explainer$compute_pr_auc_curve()
    #' pr$score
    compute_pr_auc_curve=function(pos_label=NULL) {
      p<-self$get_pred_probas(pos_label)
      y<-self$get_y_binary(pos_label)
      cc<-compute_threshold_counts(p,y)
      n_pos<-sum(y==1)
      precision<-c(1,cc$tp/(cc$tp+cc$fp))
      recall<-c(0,if(n_pos>0) cc$tp/n_pos else NA_real_)
      result<-list(precision=precision,recall=recall,thresholds=c(Inf,cc$thresholds),
                   score=sum(diff(recall)*precision[-1]))
      return(result)
    },
    #' @description Gets the observed share of positives per bin of predicted probability.
    #' @param bin_size width of the bins
    #' @param quantiles number of equally filled bins instead of bins of one width; `NULL` for one
    #'   width
    #' @param pos_label class, a label or a number
    #' @return data frame with `p_min`, `p_max`, `p_avg`, `precision` and `count` per bin
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_precision_df(bin_size=0.2)
    get_precision_df=function(bin_size=0.1,quantiles=NULL,pos_label=NULL) {
      p<-self$get_pred_probas(pos_label)
      y<-self$get_y_binary(pos_label)
      if(!is.null(quantiles)) {
        breaks<-unique(stats::quantile(p,probs=seq(0,1,length.out=quantiles+1),na.rm=TRUE))
      } else {
        breaks<-unique(c(seq(0,1,by=bin_size),1))
      }
      bin<-cut(p,breaks=breaks,include.lowest=TRUE)
      agg<-stats::aggregate(list(observed=y),by=list(bin=bin),FUN=mean)
      cnt<-stats::aggregate(list(count=y),by=list(bin=bin),FUN=length)
      lo<-utils::head(breaks,-1)
      hi<-utils::tail(breaks,-1)
      at<-match(agg$bin,levels(bin))
      result<-data.frame(p_min=lo[at],p_max=hi[at],p_avg=((lo+hi)/2)[at],precision=agg$observed,
                         count=cnt$count,stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Gets the rows sorted by predicted probability with cumulative counts: the data
    #'   of the lift and cumulative precision plots.
    #' @param pos_label class, a label or a number
    #' @return data frame with `pred_proba`, `percentage`, `cumulative_percentage_pos`, `pos_rate`,
    #'   `lift` and `y`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' head(explainer$get_liftcurve_df())
    get_liftcurve_df=function(pos_label=NULL) {
      p<-self$get_pred_probas(pos_label)
      y<-self$get_y_binary(pos_label)
      ord<-order(-p)
      y_ord<-y[ord]
      n<-length(y_ord)
      cum_pos<-cumsum(y_ord)
      base_rate<-sum(y)/n
      result<-data.frame(pred_proba=p[ord],percentage=seq_len(n)/n,
                         cumulative_percentage_pos=cum_pos/sum(y),pos_rate=cum_pos/seq_len(n),
                         lift=(cum_pos/seq_len(n))/base_rate,y=y_ord,stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Counts the rows of each observed class below and above the cutoff.
    #' @param cutoff probability cutoff
    #' @param pos_label class, a label or a number
    #' @return data frame with `group`, `label` and `count`
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$get_classification_df(cutoff=0.5)
    get_classification_df=function(cutoff=0.5,pos_label=NULL) {
      p<-self$get_pred_probas(pos_label)
      y<-self$get_y_binary(pos_label)
      pred<-p>=cutoff
      cl<-private$get_class_names(pos_label)
      result<-data.frame(group=c("below cutoff","below cutoff","above cutoff","above cutoff"),
                         label=c(cl[1],cl[2],cl[1],cl[2]),
                         count=c(sum(!pred&y==0),sum(!pred&y==1),sum(pred&y==0),sum(pred&y==1)),
                         stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Computes a confusion matrix: 2 x 2 of `pos_label` against the other classes, or
    #'   k x k of all classes.
    #' @details With `binary=FALSE` each row is predicted as its most probable class.
    #' @param cutoff probability cutoff (2 x 2 only)
    #' @param pos_label class, a label or a number
    #' @param binary 2 x 2 (`TRUE`) or all classes (`FALSE`)
    #' @return matrix of counts with the predicted classes in rows and the observed ones in columns
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' explainer$compute_confusion_matrix(cutoff=0.5)
    compute_confusion_matrix=function(cutoff=0.5,pos_label=NULL,binary=TRUE) {
      if(!binary) {
        private$check_y()
        predicted<-factor(self$labels[max.col(self$pred_probas_raw,ties.method="first")],
                          levels=self$labels)
        actual<-factor(self$labels[match(as.character(self$y),as.character(self$y_values))],
                       levels=self$labels)
        m<-unclass(table(Predicted=predicted,Actual=actual))
        storage.mode(m)<-"double"
        return(m)
      }
      p<-self$get_pred_probas(pos_label)
      y<-self$get_y_binary(pos_label)
      pred<-as.numeric(p>=cutoff)
      cl<-private$get_class_names(pos_label)
      m<-matrix(0,2,2,dimnames=list(Predicted=cl,Actual=cl))
      m[1,1]<-sum(pred==0&y==0)
      m[1,2]<-sum(pred==0&y==1)
      m[2,1]<-sum(pred==1&y==0)
      m[2,2]<-sum(pred==1&y==1)
      return(m)
    },
    #' @description Plots the ROC curve with the point of the cutoff.
    #' @param cutoff probability cutoff
    #' @param pos_label class, a label or a number
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' fig<-explainer$plot_roc_auc(cutoff=0.5)
    #' if(interactive()) fig
    plot_roc_auc=function(cutoff=0.5,pos_label=NULL) {
      result<-plot_roc_auc(self$compute_roc_auc_curve(pos_label),cutoff=cutoff)
      return(result)
    },
    #' @description Plots the precision-recall curve with the point of the cutoff.
    #' @param cutoff probability cutoff
    #' @param pos_label class, a label or a number
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' fig<-explainer$plot_pr_auc(cutoff=0.5)
    #' if(interactive()) fig
    plot_pr_auc=function(cutoff=0.5,pos_label=NULL) {
      result<-plot_pr_auc(self$compute_pr_auc_curve(pos_label),cutoff=cutoff)
      return(result)
    },
    #' @description Plots the confusion matrix as a heatmap.
    #' @param cutoff probability cutoff
    #' @param percentage percentages instead of counts
    #' @param pos_label class, a label or a number
    #' @param binary 2 x 2 (`TRUE`) or all classes (`FALSE`)
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' fig<-explainer$plot_confusion_matrix(cutoff=0.5,percentage=FALSE)
    #' if(interactive()) fig
    plot_confusion_matrix=function(cutoff=0.5,percentage=TRUE,pos_label=NULL,binary=TRUE) {
      cm<-self$compute_confusion_matrix(cutoff=cutoff,pos_label=pos_label,binary=binary)
      result<-plot_confusion_matrix(cm,percentage=percentage,labels=rownames(cm))
      return(result)
    },
    #' @description Plots the observed share of positives per bin of predicted probability.
    #' @param bin_size width of the bins
    #' @param cutoff probability cutoff
    #' @param pos_label class, a label or a number
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' fig<-explainer$plot_precision(bin_size=0.2,cutoff=0.5)
    #' if(interactive()) fig
    plot_precision=function(bin_size=0.1,cutoff=0.5,pos_label=NULL) {
      result<-plot_precision(self$get_precision_df(bin_size=bin_size,pos_label=pos_label),
                             cutoff=cutoff)
      return(result)
    },
    #' @description Plots the lift curve: the share of the positives found as the highest
    #'   predictions are taken first.
    #' @param cutoff probability cutoff, drawn as a vertical line
    #' @param pos_label class, a label or a number
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' fig<-explainer$plot_lift_curve(cutoff=0.5)
    #' if(interactive()) fig
    plot_lift_curve=function(cutoff=0.5,pos_label=NULL) {
      result<-plot_lift_curve(self$get_liftcurve_df(pos_label),
                              percentile=self$compute_percentile_from_cutoff(cutoff,pos_label))
      return(result)
    },
    #' @description Plots the cumulative precision of the rows with the highest predictions.
    #' @param cutoff probability cutoff, drawn as a vertical line
    #' @param pos_label class, a label or a number
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' fig<-explainer$plot_cumulative_precision(cutoff=0.5)
    #' if(interactive()) fig
    plot_cumulative_precision=function(cutoff=0.5,pos_label=NULL) {
      result<-plot_cumulative_precision(self$get_liftcurve_df(pos_label),
                                        percentile=self$compute_percentile_from_cutoff(cutoff,
                                                                                       pos_label))
      return(result)
    },
    #' @description Plots the observed classes below and above the cutoff.
    #' @param cutoff probability cutoff
    #' @param percentage percentages within each group instead of counts
    #' @param pos_label class, a label or a number
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="classifier")
    #' fig<-explainer$plot_classification(cutoff=0.5,percentage=TRUE)
    #' if(interactive()) fig
    plot_classification=function(cutoff=0.5,percentage=FALSE,pos_label=NULL) {
      result<-plot_classification(self$get_classification_df(cutoff,pos_label),
                                  percentage=percentage)
      return(result)
    }
  ),
  active=list(
    #' @field pos_label number of the class explained by default (set it with a label or number)
    pos_label=function(value) {
      if(missing(value))
        return(private$.pos_label)
      private$.pos_label<-resolve_pos_label(self,value)
      return(invisible(private$.pos_label))
    },
    #' @field pos_label_str label of the class explained by default
    pos_label_str=function() {
      result<-self$labels[self$pos_label]
      return(result)
    },
    #' @field pred_probas_raw matrix of predicted probabilities, one column per class
    pred_probas_raw=function() {
      if(is.null(private$.pred_probas_raw))
        private$.pred_probas_raw<-private$predict_proba_matrix(self$X)
      result<-private$.pred_probas_raw
      return(result)
    },
    #' @field preds predicted probability of the class `pos_label`
    preds=function() {
      result<-self$get_pred_probas()
      return(result)
    }
  ),
  private=list(
    .pos_label=NULL,
    .pred_probas_raw=NULL,
    # Predicts the probability of every class for `X`.
    # X: data frame of encoded features
    # return: matrix with one column per class, named by the labels
    predict_proba_matrix=function(X) {
      p<-self$predict_fn(self$model,X)
      if(is.matrix(p)) {
        if(ncol(p)!=length(self$labels))
          stop("The model predicts ",ncol(p)," classes but there are ",length(self$labels),
               " labels",call.=FALSE)
        colnames(p)<-self$labels
        return(p)
      }
      if(length(self$labels)!=2)
        stop("predict_fn must return a probability matrix for multiclass models",call.=FALSE)
      p<-as.numeric(p)
      result<-matrix(c(1-p,p),ncol=2,dimnames=list(NULL,self$labels))
      return(result)
    },
    # Predicts the probability of one class for `X`.
    # X: data frame of encoded features
    # pos_label: class, a label or a number
    # return: numeric vector with one value per row
    predict_numeric=function(X,pos_label=NULL) {
      result<-private$predict_proba_matrix(X)[,resolve_pos_label(self,pos_label)]
      return(result)
    },
    # Gets the cache key of the results that depend on the class: the class number.
    # pos_label: class, a label or a number
    # return: character string
    get_class_key=function(pos_label) {
      result<-as.character(resolve_pos_label(self,pos_label))
      return(result)
    },
    # Gets the outcome and the class for the titles of the plots, such as "Survival = Survived".
    # pos_label: class, a label or a number
    # return: character string
    get_target_label=function(pos_label) {
      result<-paste0(self$target," = ",self$labels[resolve_pos_label(self,pos_label)])
      return(result)
    },
    # Gets the names of "not pos_label" and of pos_label, for the 2 x 2 views.
    # pos_label: class, a label or a number
    # return: character vector of two names
    get_class_names=function(pos_label) {
      pl<-resolve_pos_label(self,pos_label)
      other<-if(length(self$labels)==2) self$labels[-pl] else paste("not",self$labels[pl])
      result<-c(other,self$labels[pl])
      return(result)
    },
    # Gets the SHAP values of the requested class: one element of a per-class mshapviz, or for a
    # binary model (SHAP values of the second class) the mirror image for the first class: values
    # negated, baseline 1 - b (probability) or -b (log-odds).
    # sv: shapviz or mshapviz object
    # pos_label: class, a label or a number
    # return: list(S, baseline)
    get_shap_parts=function(sv,pos_label=NULL) {
      pl<-resolve_pos_label(self,pos_label)
      if(inherits(sv,"mshapviz")) {
        if(length(sv)!=length(self$labels))
          stop("SHAP has ",length(sv)," outputs but there are ",length(self$labels)," classes",
               call.=FALSE)
        sv<-sv[[pl]]
        return(list(S=shapviz::get_shap_values(sv),baseline=unname(shapviz::get_baseline(sv))))
      }
      if(length(self$labels)>2) {
        stop("These SHAP values are for one class only; ",
             "for multiclass use xgboost, lightgbm or shap = \"kernel\"",call.=FALSE)
      }
      S<-shapviz::get_shap_values(sv)
      b<-unname(shapviz::get_baseline(sv))
      if(pl==1) {
        S<--S
        b<-if(identical(self$model_output,"probability")) 1-b else -b
      }
      result<-list(S=S,baseline=b)
      return(result)
    },
    # Gets the SHAP interaction values of the requested class: negated for the first class of a
    # binary model.
    # sv: shapviz or mshapviz object with interactions
    # pos_label: class, a label or a number
    # return: array of rows by columns by columns
    get_interaction_parts=function(sv,pos_label=NULL) {
      pl<-resolve_pos_label(self,pos_label)
      if(inherits(sv,"mshapviz"))
        return(shapviz::get_shap_interactions(sv[[pl]]))
      A<-shapviz::get_shap_interactions(sv)
      result<-if(pl==1)-A else A
      return(result)
    },
    # Computes the ROC AUC of the predictions, the score of permutation importance.
    # p: predicted probabilities of pos_label
    # pos_label: class, a label or a number
    # return: one number
    compute_permutation_score=function(p,pos_label) {
      result<-compute_auc(self$get_y_binary(pos_label),p)
      return(result)
    }
  )
)
