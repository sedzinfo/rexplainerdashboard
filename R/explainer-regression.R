##########################################################################################
# REGRESSION EXPLAINER
##########################################################################################
#' @title Explain a regression model
#' @description Explains a fitted regression model: its predictions, its performance and its SHAP
#'   values.
#' @details Build one with [build_explainer()] (`type="regression"`) or [build_demo_explainer()].
#'   It inherits the fields and methods of [BaseExplainer].
#' @importFrom R6 R6Class
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="regression")
#' explainer$report_metrics()
RegressionExplainer<-R6::R6Class("RegressionExplainer",
  inherit=BaseExplainer,
  public=list(
    #' @description Picks a random row name, optionally within a range of observed or predicted
    #'   values.
    #' @param y_min lowest observed value
    #' @param y_max highest observed value
    #' @param pred_min lowest predicted value
    #' @param pred_max highest predicted value
    #' @param ... not used
    #' @return row name
    #' @examples
    #' explainer<-build_demo_explainer(type="regression")
    #' explainer$get_random_index(y_min=50)
    get_random_index=function(y_min=NULL,y_max=NULL,pred_min=NULL,pred_max=NULL,...) {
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
    #' @description Gets the predicted and the observed value of one row.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param round number of decimals
    #' @return data frame with `target`, `Predicted` and `Observed`
    #' @examples
    #' explainer<-build_demo_explainer(type="regression")
    #' explainer$get_prediction_result_df(index=explainer$get_index(idx=3))
    get_prediction_result_df=function(index=NULL,X_row=NULL,round=3) {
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
    #' @description Computes the performance metrics of the predictions.
    #' @return named list: mse, rmse, mae, mape and r2
    #' @examples
    #' explainer<-build_demo_explainer(type="regression")
    #' explainer$compute_metrics()
    compute_metrics=function() {
      private$check_y()
      y<-self$y
      p<-self$preds
      res<-y-p
      result<-list(mse=mean(res^2),rmse=sqrt(mean(res^2)),mae=mean(abs(res)),
                   mape=mean(abs(res/y)[is.finite(res/y)]),r2=1-sum(res^2)/sum((y-mean(y))^2))
      return(result)
    },
    #' @description Reports the metrics as a table with a description of each.
    #' @param round number of decimals
    #' @return data frame with `Metric`, `Value` and `Description`
    #' @examples
    #' explainer<-build_demo_explainer(type="regression")
    #' explainer$report_metrics(round=2)
    report_metrics=function(round=3) {
      m<-self$compute_metrics()
      desc<-list(mse="Mean Squared Error",rmse="Root Mean Squared Error",mae="Mean Absolute Error",
                 mape="Mean Absolute Percentage Error (rows with an observed 0 left out)",
                 r2="R-squared: fraction of variance explained by the model")
      result<-data.frame(Metric=names(m),Value=round(unlist(m),round),
                         Description=unlist(desc[names(m)]),row.names=NULL,stringsAsFactors=FALSE)
      return(result)
    },
    #' @description Plots the predicted against the observed values.
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="regression")
    #' fig<-explainer$plot_predicted_vs_actual()
    #' if(interactive()) fig
    plot_predicted_vs_actual=function() {
      private$check_y()
      result<-plot_predicted_vs_actual(self$y,self$preds,target=self$target,units=self$units)
      return(result)
    },
    #' @description Plots the residuals against the predicted or the observed values.
    #' @param vs_actual against the observed instead of the predicted values
    #' @param residuals "difference", "ratio" or "log-ratio"
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="regression")
    #' fig<-explainer$plot_residuals(vs_actual=TRUE,residuals="ratio")
    #' if(interactive()) fig
    plot_residuals=function(vs_actual=FALSE,residuals=c("difference","ratio","log-ratio")) {
      private$check_y()
      result<-plot_residuals(self$y,self$preds,vs_actual=vs_actual,residuals=match.arg(residuals))
      return(result)
    },
    #' @description Plots the observed, predicted or residual values against one feature.
    #' @param col feature name
    #' @param display "observed", "predicted", "difference", "ratio" or "log-ratio"
    #' @return plotly figure
    #' @examples
    #' explainer<-build_demo_explainer(type="regression")
    #' fig<-explainer$plot_y_vs_feature(col="PassengerClass",display="observed")
    #' if(interactive()) fig
    plot_y_vs_feature=function(col,
                               display=c("observed","predicted","difference","ratio","log-ratio")) {
      display<-match.arg(display)
      if(display!="predicted")
        private$check_y()
      y<-switch(display,"observed"=self$y,"predicted"=self$preds,
                compute_residuals(self$y,self$preds,display))
      y_name<-switch(display,"observed"=self$target,"predicted"=paste("Predicted",self$target),
                     paste0("Residual (",display,")"))
      result<-plot_y_vs_feature(self$X_cats[[col]],y,col_name=col,y_name=y_name,
                                is_cat=col%in%names(self$cats),na_fill=self$na_fill)
      return(result)
    }
  ),
  active=list(
    #' @field residuals observed minus predicted values
    residuals=function() {
      private$check_y()
      result<-self$y-self$preds
      return(result)
    },
    #' @field abs_residuals absolute residuals
    abs_residuals=function() {
      result<-abs(self$residuals)
      return(result)
    }
  ),
  private=list(
    # Computes the R-squared of the predictions, the score of permutation importance.
    # p: predictions
    # pos_label: not used
    # return: one number
    compute_permutation_score=function(p,pos_label) {
      result<-1-sum((self$y-p)^2)/sum((self$y-mean(self$y))^2)
      return(result)
    }
  )
)
