##########################################################################################
# REGRESSION EXPLAINER
##########################################################################################
#' RegressionExplainer: wraps a fitted regression model for explanation and dashboards
#'
#' You will not normally construct this directly - use [build_explainer()].
#' See [BaseExplainer] for the shared methods.
#' @export
RegressionExplainer<-R6::R6Class("RegressionExplainer",
  inherit=BaseExplainer,
  public=list(
    #' @description A random row name, optionally within a range of observed
    #' or predicted values.
    #' @param y_min,y_max range of the observed value
    #' @param pred_min,pred_max range of the predicted value
    #' @param ... ignored
    random_index=function(y_min=NULL,y_max=NULL,pred_min=NULL,pred_max=NULL,...) {
      keep<-rep(TRUE,nrow(self$X))
      if(!is.null(self$y)) {
        if(!is.null(y_min))
          keep<-keep&self$y>=y_min
        if(!is.null(y_max))
          keep<-keep&self$y<=y_max
      }
      if(!is.null(pred_min))
        keep<-keep&self$preds>=pred_min
      if(!is.null(pred_max))
        keep<-keep&self$preds<=pred_max
      cand<-which(keep)
      if(length(cand)==0)
        stop("No observations match those filters",call.=FALSE)
      result<-rownames(self$X)[cand[sample.int(length(cand),1)]]
      return(result)
    },
    #' @description Predicted (and observed) value of one row.
    #' @param index a row name
    #' @param X_row a 1-row data.frame of encoded columns (what-if)
    #' @param round number of decimals
    prediction_result_df=function(index=NULL,X_row=NULL,round=3) {
      true_y<-NA
      if(!is.null(X_row)) {
        pred<-private$predict_numeric(X_row)
      } else {
        idx<-self$get_idx(index)
        pred<-self$preds[idx]
        if(!is.null(self$y))
          true_y<-self$y[idx]
      }
      result<-data.frame(target=self$target,Predicted=round(pred,round),
                         Observed=round(true_y,round),stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Performance metrics.
    metrics=function() {
      private$need_y()
      y<-self$y
      p<-self$preds
      res<-y-p
      result<-list(mse=mean(res^2),rmse=sqrt(mean(res^2)),mae=mean(abs(res)),
                   mape=mean(abs(res/y)[is.finite(res/y)]),r2=1-sum(res^2)/sum((y-mean(y))^2))
      return(result)
    },
    #' @description The metrics as a table with a description of each.
    #' @param round number of decimals
    metrics_descriptions=function(round=3) {
      m<-self$metrics()
      desc<-list(mse="Mean Squared Error",rmse="Root Mean Squared Error",mae="Mean Absolute Error",
                 mape="Mean Absolute Percentage Error (rows with an observed 0 left out)",
                 r2="R-squared: fraction of variance explained by the model")
      result<-data.frame(Metric=names(m),Value=round(unlist(m),round),
                         Description=unlist(desc[names(m)]),row.names=NULL,stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Predicted against observed values.
    plot_predicted_vs_actual=function() {
      private$need_y()
      result<-plotly_predicted_vs_actual(self$y,self$preds,target=self$target,units=self$units)
      return(result)
    },
    #' @description Residuals against the predicted or observed values.
    #' @param vs_actual against the observed instead of the predicted values
    #' @param residuals "difference", "ratio" or "log-ratio"
    plot_residuals=function(vs_actual=FALSE,residuals=c("difference","ratio","log-ratio")) {
      private$need_y()
      result<-plotly_residuals_plot(self$y,self$preds,vs_actual=vs_actual,
                                    residuals=match.arg(residuals))
      return(result)
    },
    #' @description Observed, predicted or residual values against one feature.
    #' @param col feature name
    #' @param display "observed", "predicted", "difference", "ratio" or "log-ratio"
    plot_y_vs_feature=function(col,
                               display=c("observed","predicted","difference","ratio","log-ratio")) {
      display<-match.arg(display)
      if(display!="predicted")
        private$need_y()
      y<-switch(display,"observed"=self$y,"predicted"=self$preds,
                residual_values(self$y,self$preds,display))
      y_name<-switch(display,"observed"=self$target,"predicted"=paste("Predicted",self$target),
                     paste0("Residual (",display,")"))
      result<-plotly_y_vs_feature(self$X_cats[[col]],y,col_name=col,y_name=y_name,
                                  is_cat=col%in%names(self$cats),na_fill=self$na_fill)
      return(result)
    }
  ),
  active=list(
    #' @field residuals observed minus predicted values
    residuals=function() {
      private$need_y()
      result<-self$y-self$preds
      return(result)
    },
    #' @field abs_residuals absolute residuals
    abs_residuals=function() {
      result<-abs(self$residuals)
      return(result)
    }
  ),
  private=list(permutation_score=function(p,pos_label) {
    result<-1-sum((self$y-p)^2)/sum((self$y-mean(self$y))^2)
    return(result)
  })
)
