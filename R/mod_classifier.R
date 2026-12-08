#' Classifier performance Shiny modules
#' @name mod_classifier
#' @param id module id
#' @param explainer a ClassifierExplainer
#' @param cutoff reactive() of the probability cutoff
#' @param pos_label reactive() of the positive class, or NULL
NULL

##########################################################################################
# MOD CLASSIFIER SUMMARY UI
##########################################################################################
#' @describeIn mod_classifier UI: metrics table with cutoff-dependent values
#' @export
mod_classifier_summary_ui<-function(id) {
  result<-shiny::tableOutput(shiny::NS(id,"table"))
  return(result)
}
##########################################################################################
# MOD CLASSIFIER SUMMARY SERVER
##########################################################################################
#' @describeIn mod_classifier server
#' @export
mod_classifier_summary_server<-function(id,explainer,cutoff,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$table<-render_table({
      explainer$metrics_descriptions(cutoff=cutoff(),pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD CONFUSION MATRIX UI
##########################################################################################
#' @describeIn mod_classifier UI: confusion matrix + controls (given the
#'   explainer of a multiclass model, an "All classes" checkbox switches to the
#'   k x k matrix)
#' @export
mod_confusion_matrix_ui<-function(id,explainer=NULL) {
  ns<-shiny::NS(id)
  multiclass<-!is.null(explainer)&&length(explainer$labels)>2
  result<-shiny::tagList(shiny::checkboxInput(ns("percentage"),"Show as percentage",value=TRUE),
                         if(multiclass) shiny::checkboxInput(ns("all_classes"),"All classes",
                                                             value=FALSE),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD CONFUSION MATRIX SERVER
##########################################################################################
#' @describeIn mod_classifier server
#' @export
mod_confusion_matrix_server<-function(id,explainer,cutoff,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure({
      explainer$plot_confusion_matrix(cutoff=cutoff(),percentage=isTRUE(input$percentage),
                                      pos_label=read_reactive(pos_label),
                                      binary=!isTRUE(input$all_classes))
    })
  })
  return(result)
}

##########################################################################################
# MOD ROC AUC UI
##########################################################################################
#' @describeIn mod_classifier UI: ROC AUC curve
#' @export
mod_roc_auc_ui<-function(id) {
  result<-plotly::plotlyOutput(shiny::NS(id,"plot"))
  return(result)
}
##########################################################################################
# MOD ROC AUC SERVER
##########################################################################################
#' @describeIn mod_classifier server
#' @export
mod_roc_auc_server<-function(id,explainer,cutoff,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure(explainer$plot_roc_auc(cutoff=cutoff(),
                                                      pos_label=read_reactive(pos_label)))
  })
  return(result)
}

##########################################################################################
# MOD PR AUC UI
##########################################################################################
#' @describeIn mod_classifier UI: Precision-Recall curve
#' @export
mod_pr_auc_ui<-function(id) {
  result<-plotly::plotlyOutput(shiny::NS(id,"plot"))
  return(result)
}
##########################################################################################
# MOD PR AUC SERVER
##########################################################################################
#' @describeIn mod_classifier server
#' @export
mod_pr_auc_server<-function(id,explainer,cutoff,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure(explainer$plot_pr_auc(cutoff=cutoff(),
                                                     pos_label=read_reactive(pos_label)))
  })
  return(result)
}

##########################################################################################
# MOD PRECISION UI
##########################################################################################
#' @describeIn mod_classifier UI: precision (calibration) plot + controls
#' @export
mod_precision_ui<-function(id) {
  ns<-shiny::NS(id)
  result<-shiny::tagList(shiny::sliderInput(ns("bin_size"),"Bin size:",min=0.05,max=0.5,value=0.1,
                                            step=0.05),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD PRECISION SERVER
##########################################################################################
#' @describeIn mod_classifier server
#' @export
mod_precision_server<-function(id,explainer,cutoff,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure({
      shiny::req(input$bin_size)
      explainer$plot_precision(bin_size=input$bin_size,cutoff=cutoff(),
                               pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD LIFT CURVE UI
##########################################################################################
#' @describeIn mod_classifier UI: lift curve
#' @export
mod_lift_curve_ui<-function(id) {
  result<-plotly::plotlyOutput(shiny::NS(id,"plot"))
  return(result)
}
##########################################################################################
# MOD LIFT CURVE SERVER
##########################################################################################
#' @describeIn mod_classifier server
#' @export
mod_lift_curve_server<-function(id,explainer,cutoff=NULL,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure({
      explainer$plot_lift_curve(cutoff=read_reactive(cutoff)%||%0.5,
                                pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD CUMULATIVE PRECISION UI
##########################################################################################
#' @describeIn mod_classifier UI: cumulative precision plot
#' @export
mod_cumulative_precision_ui<-function(id) {
  result<-plotly::plotlyOutput(shiny::NS(id,"plot"))
  return(result)
}
##########################################################################################
# MOD CUMULATIVE PRECISION SERVER
##########################################################################################
#' @describeIn mod_classifier server
#' @export
mod_cumulative_precision_server<-function(id,explainer,cutoff,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure({
      explainer$plot_cumulative_precision(cutoff=cutoff(),pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD CLASSIFICATION UI
##########################################################################################
#' @describeIn mod_classifier UI: label-distribution bar chart
#' @export
mod_classification_ui<-function(id) {
  ns<-shiny::NS(id)
  result<-shiny::tagList(shiny::checkboxInput(ns("percentage"),"Show as percentage",value=FALSE),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD CLASSIFICATION SERVER
##########################################################################################
#' @describeIn mod_classifier server
#' @export
mod_classification_server<-function(id,explainer,cutoff,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure({
      explainer$plot_classification(cutoff=cutoff(),percentage=isTRUE(input$percentage),
                                    pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD CLASSIFIER PREDICTION SUMMARY UI
##########################################################################################
#' @describeIn mod_classifier UI: predicted probability of the positive class, large,
#'   and a table of all classes
#' @export
mod_classifier_prediction_summary_ui<-function(id) {
  ns<-shiny::NS(id)
  result<-shiny::tagList(shiny::uiOutput(ns("hero")),shiny::tableOutput(ns("table")))
  return(result)
}
##########################################################################################
# MOD CLASSIFIER PREDICTION SUMMARY SERVER
##########################################################################################
#' @describeIn mod_classifier server
#' @param index reactive() of a stored index (mutually exclusive with `X_row`)
#' @param X_row reactive() of a 1-row encoded data.frame
#' @export
mod_classifier_prediction_summary_server<-function(id,explainer,index=NULL,X_row=NULL,
                                                   pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    prediction<-shiny::reactive({
      idx<-read_reactive(index)
      xrow<-read_reactive(X_row)
      shiny::req(!is.null(idx)||!is.null(xrow))
      explainer$prediction_result_df(index=idx,X_row=xrow)
    })
    output$hero<-shiny::renderUI({
      df<-prediction()
      pl<-resolve_pos_label(explainer,read_reactive(pos_label))
      hero_number(paste0(round(100*df$Probability[pl]),"%"),
                  paste("predicted probability of",df$Label[pl]))
    })
    output$table<-render_table(prediction())
  })
  return(result)
}
