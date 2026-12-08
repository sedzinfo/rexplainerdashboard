##########################################################################################
# AUC
##########################################################################################
# ROC AUC as the Mann-Whitney statistic: the chance that a random positive
# gets a higher score than a random negative (ties count half)
.auc<-function(y,p) {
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
# THRESHOLD COUNTS
##########################################################################################
# True and false positive counts of "positive when p >= threshold" at every
# distinct predicted probability, highest first, in one pass over sorted data.
threshold_counts<-function(p,y) {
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
#' ClassifierExplainer: wraps a fitted classifier for explanation and dashboards
#'
#' You will not normally construct this directly - use [build_explainer()].
#' See [BaseExplainer] for the methods shared with regression explainers and
#' for how `pos_label` works.
#'
#' @field labels display names of the classes
#' @field y_values the values in `y` that stand for each class, in the order of `labels`
#' @export
ClassifierExplainer<-R6::R6Class("ClassifierExplainer",
  inherit=BaseExplainer,
  public=list(
    labels=NULL,
    y_values=NULL,
    #' @description Construct a classifier explainer. Prefer [build_explainer()].
    #' @param model,X,y,cats,X_background,shap see [BaseExplainer]
    #' @param descriptions,index_name,target,units,na_fill,predict_fn
    #'   see [BaseExplainer]
    #' @param labels display names of the classes, in the order of `sort(unique(y))`
    #' @param pos_label the class explained by default (label or number);
    #'   defaults to the last class
    initialize=function(model,X,y=NULL,labels=NULL,cats=NULL,X_background=NULL,shap="guess",
                        descriptions=NULL,index_name="index",target="target",units="",na_fill=-999,
                        predict_fn=NULL,pos_label=NULL) {
      if(inherits(model,"ranger")&&!identical(model$treetype,"Probability estimation")) {
        stop("Fit the ranger classifier with probability = TRUE: ",
             "the explainer needs class probabilities",call.=FALSE)
      }
      super$initialize(model,X,y,cats=cats,X_background=X_background,shap=shap,
                       descriptions=descriptions,index_name=index_name,target=target,units=units,
                       na_fill=na_fill,predict_fn=predict_fn)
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
    #' @description Predicted probability of class `pos_label` for every row.
    #' @param pos_label class (label or number)
    pred_probas=function(pos_label=NULL) {
      result<-self$pred_probas_raw[,resolve_pos_label(self,pos_label)]
      return(result)
    },
    #' @description 1 where the observed class is `pos_label`, else 0.
    #' @param pos_label class (label or number)
    y_binary=function(pos_label=NULL) {
      private$need_y()
      result<-as.numeric(self$y==self$y_values[resolve_pos_label(self,pos_label)])
      return(result)
    },
    #' @description A random row name, optionally among rows with some observed
    #' classes or a range of predicted probabilities.
    #' @param y_values observed values to choose from (see the `y_values` field)
    #' @param pred_proba_min,pred_proba_max range of the predicted probability of `pos_label`
    #' @param pos_label class (label or number)
    #' @param ... ignored
    random_index=function(y_values=NULL,pred_proba_min=NULL,pred_proba_max=NULL,pos_label=NULL,
                          ...) {
      cand<-seq_len(nrow(self$X))
      if(!is.null(y_values)&&!is.null(self$y))
        cand<-cand[as.character(self$y[cand])%in%as.character(y_values)]
      if(!is.null(pred_proba_min)||!is.null(pred_proba_max)) {
        p<-self$pred_probas(pos_label)[cand]
        keep<-rep(TRUE,length(cand))
        if(!is.null(pred_proba_min))
          keep<-keep&p>=pred_proba_min
        if(!is.null(pred_proba_max))
          keep<-keep&p<=pred_proba_max
        cand<-cand[keep]
      }
      if(length(cand)==0)
        stop("No observations match those filters",call.=FALSE)
      result<-rownames(self$X)[cand[sample.int(length(cand),1)]]
      return(result)
    },
    #' @description Predicted probability of every class for one row.
    #' @param index a row name
    #' @param X_row a 1-row data.frame of encoded columns (what-if)
    #' @param round number of decimals
    prediction_result_df=function(index=NULL,X_row=NULL,round=3) {
      true_y<-NULL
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
    #' @description Cutoff that marks the top `percentile` share of rows as positive.
    #' @param percentile share of rows, 0 to 1
    #' @param pos_label class (label or number)
    cutoff_from_percentile=function(percentile,pos_label=NULL) {
      p<-sort(self$pred_probas(pos_label),decreasing=TRUE)
      result<-p[max(1,round(percentile*length(p)))]
      return(result)
    },
    #' @description Share of rows with a predicted probability of at least `cutoff`.
    #' @param cutoff probability cutoff
    #' @param pos_label class (label or number)
    percentile_from_cutoff=function(cutoff,pos_label=NULL) {
      result<-mean(self$pred_probas(pos_label)>=cutoff)
      return(result)
    },
    #' @description Performance metrics at a probability cutoff.
    #' @param cutoff probability cutoff for "positive"
    #' @param pos_label class (label or number)
    metrics=function(cutoff=0.5,pos_label=NULL) {
      p<-self$pred_probas(pos_label)
      y<-self$y_binary(pos_label)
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
                   roc_auc=.auc(y,p),pr_auc=self$pr_auc_curve(pos_label)$score,
                   log_loss=-mean(y*log(pc)+(1-y)*log(1-pc)))
      return(result)
    },
    #' @description The metrics as a table with a description of each.
    #' @param cutoff probability cutoff for "positive"
    #' @param round number of decimals
    #' @param pos_label class (label or number)
    metrics_descriptions=function(cutoff=0.5,round=3,pos_label=NULL) {
      m<-self$metrics(cutoff,pos_label)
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
    #' @description ROC curve: false and true positive rate at every threshold
    #' (thresholds decreasing; the first point, threshold `Inf`, is (0, 0)).
    #' @param pos_label class (label or number)
    roc_auc_curve=function(pos_label=NULL) {
      p<-self$pred_probas(pos_label)
      y<-self$y_binary(pos_label)
      cc<-threshold_counts(p,y)
      n_pos<-sum(y==1)
      n_neg<-sum(y==0)
      result<-list(fpr=c(0,if(n_neg>0) cc$fp/n_neg else NA_real_),
                   tpr=c(0,if(n_pos>0) cc$tp/n_pos else NA_real_),thresholds=c(Inf,cc$thresholds),
                   score=.auc(y,p))
      return(result)
    },
    #' @description Precision-recall curve and average precision (`score`).
    #' @param pos_label class (label or number)
    pr_auc_curve=function(pos_label=NULL) {
      p<-self$pred_probas(pos_label)
      y<-self$y_binary(pos_label)
      cc<-threshold_counts(p,y)
      n_pos<-sum(y==1)
      precision<-c(1,cc$tp/(cc$tp+cc$fp))
      recall<-c(0,if(n_pos>0) cc$tp/n_pos else NA_real_)
      result<-list(precision=precision,recall=recall,thresholds=c(Inf,cc$thresholds),
                   score=sum(diff(recall)*precision[-1]))
      return(result)
    },
    #' @description Observed share of positives per bin of predicted probability.
    #' @param bin_size width of the bins
    #' @param quantiles number of equally filled bins instead of fixed widths
    #' @param pos_label class (label or number)
    get_precision_df=function(bin_size=0.1,quantiles=NULL,pos_label=NULL) {
      p<-self$pred_probas(pos_label)
      y<-self$y_binary(pos_label)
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
    #' @description Rows sorted by predicted probability with cumulative
    #' counts: the data of the lift and cumulative precision plots.
    #' @param pos_label class (label or number)
    get_liftcurve_df=function(pos_label=NULL) {
      p<-self$pred_probas(pos_label)
      y<-self$y_binary(pos_label)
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
    #' @description Counts of each observed class below and above the cutoff.
    #' @param cutoff probability cutoff
    #' @param pos_label class (label or number)
    get_classification_df=function(cutoff=0.5,pos_label=NULL) {
      p<-self$pred_probas(pos_label)
      y<-self$y_binary(pos_label)
      pred<-p>=cutoff
      cl<-private$class_names(pos_label)
      result<-data.frame(group=c("below cutoff","below cutoff","above cutoff","above cutoff"),
                         label=c(cl[1],cl[2],cl[1],cl[2]),
                         count=c(sum(!pred&y==0),sum(!pred&y==1),sum(pred&y==0),sum(pred&y==1)),
                         stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Confusion matrix: 2 x 2 of `pos_label` against the other
    #' class(es), or (`binary = FALSE`) k x k of all classes, each row predicted
    #' as its most probable class.
    #' @param cutoff probability cutoff (2 x 2 only)
    #' @param pos_label class (label or number)
    #' @param binary 2 x 2 (`TRUE`) or all classes (`FALSE`)
    confusion_matrix=function(cutoff=0.5,pos_label=NULL,binary=TRUE) {
      if(!binary) {
        private$need_y()
        predicted<-factor(self$labels[max.col(self$pred_probas_raw,ties.method="first")],
                          levels=self$labels)
        actual<-factor(self$labels[match(as.character(self$y),as.character(self$y_values))],
                       levels=self$labels)
        m<-unclass(table(Predicted=predicted,Actual=actual))
        storage.mode(m)<-"double"
        return(m)
      }
      p<-self$pred_probas(pos_label)
      y<-self$y_binary(pos_label)
      pred<-as.numeric(p>=cutoff)
      cl<-private$class_names(pos_label)
      m<-matrix(0,2,2,dimnames=list(Predicted=cl,Actual=cl))
      m[1,1]<-sum(pred==0&y==0)
      m[1,2]<-sum(pred==0&y==1)
      m[2,1]<-sum(pred==1&y==0)
      m[2,2]<-sum(pred==1&y==1)
      return(m)
    },
    #' @description ROC curve with the point of the cutoff.
    #' @param cutoff probability cutoff
    #' @param pos_label class (label or number)
    plot_roc_auc=function(cutoff=0.5,pos_label=NULL) {
      result<-plotly_roc_auc_curve(self$roc_auc_curve(pos_label),cutoff=cutoff)
      return(result)
    },
    #' @description Precision-recall curve with the point of the cutoff.
    #' @param cutoff probability cutoff
    #' @param pos_label class (label or number)
    plot_pr_auc=function(cutoff=0.5,pos_label=NULL) {
      result<-plotly_pr_auc_curve(self$pr_auc_curve(pos_label),cutoff=cutoff)
      return(result)
    },
    #' @description Confusion matrix heatmap.
    #' @param cutoff probability cutoff
    #' @param percentage show percentages instead of counts
    #' @param pos_label class (label or number)
    #' @param binary 2 x 2 (`TRUE`) or all classes (`FALSE`)
    plot_confusion_matrix=function(cutoff=0.5,percentage=TRUE,pos_label=NULL,binary=TRUE) {
      cm<-self$confusion_matrix(cutoff=cutoff,pos_label=pos_label,binary=binary)
      result<-plotly_confusion_matrix(cm,percentage=percentage,labels=rownames(cm))
      return(result)
    },
    #' @description Observed share of positives per bin of predicted probability.
    #' @param bin_size width of the bins
    #' @param cutoff probability cutoff
    #' @param pos_label class (label or number)
    plot_precision=function(bin_size=0.1,cutoff=0.5,pos_label=NULL) {
      result<-plotly_precision_plot(self$get_precision_df(bin_size=bin_size,pos_label=pos_label),
                                    cutoff=cutoff)
      return(result)
    },
    #' @description Lift (cumulative gains) curve.
    #' @param cutoff probability cutoff, drawn as a vertical line
    #' @param pos_label class (label or number)
    plot_lift_curve=function(cutoff=0.5,pos_label=NULL) {
      result<-plotly_lift_curve(self$get_liftcurve_df(pos_label),
                                percentile=self$percentile_from_cutoff(cutoff,pos_label))
      return(result)
    },
    #' @description Cumulative precision of the highest scored rows.
    #' @param cutoff probability cutoff, drawn as a vertical line
    #' @param pos_label class (label or number)
    plot_cumulative_precision=function(cutoff=0.5,pos_label=NULL) {
      result<-plotly_cumulative_precision_plot(self$get_liftcurve_df(pos_label),
                                               percentile=self$percentile_from_cutoff(cutoff,
                                                                                      pos_label))
      return(result)
    },
    #' @description Observed classes below and above the cutoff.
    #' @param cutoff probability cutoff
    #' @param percentage percentages within each group instead of counts
    #' @param pos_label class (label or number)
    plot_classification=function(cutoff=0.5,percentage=FALSE,pos_label=NULL) {
      result<-plotly_classification_plot(self$get_classification_df(cutoff,pos_label),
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
      result<-self$pred_probas()
      return(result)
    }
  ),
  private=list(
    .pos_label=NULL,
    .pred_probas_raw=NULL,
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
    predict_numeric=function(X,pos_label=NULL) {
      result<-private$predict_proba_matrix(X)[,resolve_pos_label(self,pos_label)]
      return(result)
    },
    class_key=function(pos_label) {
      result<-as.character(resolve_pos_label(self,pos_label))
      return(result)
    },
    target_label=function(pos_label) {
      result<-paste0(self$target," = ",self$labels[resolve_pos_label(self,pos_label)])
      return(result)
    },
    # names of "not pos_label" and pos_label, for the 2 x 2 views
    class_names=function(pos_label) {
      pl<-resolve_pos_label(self,pos_label)
      other<-if(length(self$labels)==2) self$labels[-pl] else paste("not",self$labels[pl])
      result<-c(other,self$labels[pl])
      return(result)
    },
    # SHAP of the requested class: one element of a per-class mshapviz, or for
    # a binary model (SHAP values of the second class) the mirror image for the
    # first class: values negated, baseline 1 - b (probability) or -b (log-odds)
    shap_parts=function(sv,pos_label=NULL) {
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
    interaction_parts=function(sv,pos_label=NULL) {
      pl<-resolve_pos_label(self,pos_label)
      if(inherits(sv,"mshapviz"))
        return(shapviz::get_shap_interactions(sv[[pl]]))
      A<-shapviz::get_shap_interactions(sv)
      result<-if(pl==1)-A else A
      return(result)
    },
    permutation_score=function(p,pos_label) {
      result<-.auc(self$y_binary(pos_label),p)
      return(result)
    }
  )
)
