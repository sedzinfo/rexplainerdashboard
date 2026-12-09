# Classifier performance Shiny modules

##########################################################################################
# MOD CLASSIFIER SUMMARY UI
##########################################################################################
#' @title Build the classifier metrics UI
#' @description Builds the UI of the metrics table of a classifier.
#' @param id module id
#' @return a shiny tag
#' @importFrom shiny NS tableOutput
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' ui<-bslib::page_fluid(mod_classifier_summary_ui(id="summary"))
#' server<-function(input,output,session) {
#'   mod_classifier_summary_server(id="summary",explainer=explainer,cutoff=shiny::reactive(0.5))
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_classifier_summary_ui<-function(id) {
  result<-shiny::tableOutput(shiny::NS(id,"table"))
  return(result)
}
##########################################################################################
# MOD CLASSIFIER SUMMARY SERVER
##########################################################################################
#' @title Run the classifier metrics server
#' @description Runs the metrics table of a classifier at the cutoff.
#' @param id module id
#' @param explainer a `ClassifierExplainer`
#' @param cutoff reactive of the probability cutoff
#' @param pos_label reactive of the positive class, or `NULL`
#' @return nothing useful; the module fills `output$table`
#' @importFrom shiny moduleServer
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' args<-list(explainer=explainer,cutoff=shiny::reactive(0.5))
#' shiny::testServer(app=mod_classifier_summary_server,args=args,expr={
#'   # the table, as HTML
#'   html<-output$table
#' })
mod_classifier_summary_server<-function(id,explainer,cutoff,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$table<-render_table({
      explainer$report_metrics(cutoff=cutoff(),pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD CONFUSION MATRIX UI
##########################################################################################
#' @title Build the confusion matrix UI
#' @description Builds the UI of the confusion matrix: a plot and its options.
#' @details Given the explainer of a multiclass model, an "All classes" checkbox switches to the
#'   matrix of all classes.
#' @param id module id
#' @param explainer a `ClassifierExplainer`, or `NULL` without the "All classes" checkbox
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny checkboxInput NS tagList
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' ui<-bslib::page_fluid(mod_confusion_matrix_ui(id="cm",explainer=explainer))
#' server<-function(input,output,session) {
#'   mod_confusion_matrix_server(id="cm",explainer=explainer,cutoff=shiny::reactive(0.5))
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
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
#' @title Run the confusion matrix server
#' @description Runs the confusion matrix at the cutoff, as counts or percentages.
#' @param id module id
#' @param explainer a `ClassifierExplainer`
#' @param cutoff reactive of the probability cutoff
#' @param pos_label reactive of the positive class, or `NULL`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' args<-list(explainer=explainer,cutoff=shiny::reactive(0.5))
#' shiny::testServer(app=mod_confusion_matrix_server,args=args,expr={
#'   session$setInputs(percentage=TRUE)
#'   # the plot, as plotly JSON
#'   json<-output$plot
#' })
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
#' @title Build the ROC curve UI
#' @description Builds the UI of the ROC curve: a plot.
#' @param id module id
#' @return a shiny tag
#' @importFrom plotly plotlyOutput
#' @importFrom shiny NS
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' ui<-bslib::page_fluid(mod_roc_auc_ui(id="roc"))
#' server<-function(input,output,session) {
#'   mod_roc_auc_server(id="roc",explainer=explainer,cutoff=shiny::reactive(0.5))
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_roc_auc_ui<-function(id) {
  result<-plotly::plotlyOutput(shiny::NS(id,"plot"))
  return(result)
}
##########################################################################################
# MOD ROC AUC SERVER
##########################################################################################
#' @title Run the ROC curve server
#' @description Runs the ROC curve with the point of the cutoff.
#' @param id module id
#' @param explainer a `ClassifierExplainer`
#' @param cutoff reactive of the probability cutoff
#' @param pos_label reactive of the positive class, or `NULL`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' args<-list(explainer=explainer,cutoff=shiny::reactive(0.5))
#' shiny::testServer(app=mod_roc_auc_server,args=args,expr={
#'   # the plot, as plotly JSON
#'   json<-output$plot
#' })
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
#' @title Build the precision-recall curve UI
#' @description Builds the UI of the precision-recall curve: a plot.
#' @param id module id
#' @return a shiny tag
#' @importFrom plotly plotlyOutput
#' @importFrom shiny NS
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' ui<-bslib::page_fluid(mod_pr_auc_ui(id="pr"))
#' server<-function(input,output,session) {
#'   mod_pr_auc_server(id="pr",explainer=explainer,cutoff=shiny::reactive(0.5))
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_pr_auc_ui<-function(id) {
  result<-plotly::plotlyOutput(shiny::NS(id,"plot"))
  return(result)
}
##########################################################################################
# MOD PR AUC SERVER
##########################################################################################
#' @title Run the precision-recall curve server
#' @description Runs the precision-recall curve with the point of the cutoff.
#' @param id module id
#' @param explainer a `ClassifierExplainer`
#' @param cutoff reactive of the probability cutoff
#' @param pos_label reactive of the positive class, or `NULL`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' args<-list(explainer=explainer,cutoff=shiny::reactive(0.5))
#' shiny::testServer(app=mod_pr_auc_server,args=args,expr={
#'   # the plot, as plotly JSON
#'   json<-output$plot
#' })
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
#' @title Build the calibration UI
#' @description Builds the UI of the calibration plot: a slider of the bin size and a plot.
#' @param id module id
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny NS sliderInput tagList
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' ui<-bslib::page_fluid(mod_precision_ui(id="precision"))
#' server<-function(input,output,session) {
#'   mod_precision_server(id="precision",explainer=explainer,cutoff=shiny::reactive(0.5))
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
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
#' @title Run the calibration server
#' @description Runs the calibration plot: the observed share of positives per bin of predicted
#'   probability.
#' @param id module id
#' @param explainer a `ClassifierExplainer`
#' @param cutoff reactive of the probability cutoff
#' @param pos_label reactive of the positive class, or `NULL`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer req
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' args<-list(explainer=explainer,cutoff=shiny::reactive(0.5))
#' shiny::testServer(app=mod_precision_server,args=args,expr={
#'   session$setInputs(bin_size=0.2)
#'   # the plot, as plotly JSON
#'   json<-output$plot
#' })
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
#' @title Build the lift curve UI
#' @description Builds the UI of the lift curve: a plot.
#' @param id module id
#' @return a shiny tag
#' @importFrom plotly plotlyOutput
#' @importFrom shiny NS
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' ui<-bslib::page_fluid(mod_lift_curve_ui(id="lift"))
#' server<-function(input,output,session) {
#'   mod_lift_curve_server(id="lift",explainer=explainer,cutoff=shiny::reactive(0.5))
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_lift_curve_ui<-function(id) {
  result<-plotly::plotlyOutput(shiny::NS(id,"plot"))
  return(result)
}
##########################################################################################
# MOD LIFT CURVE SERVER
##########################################################################################
#' @title Run the lift curve server
#' @description Runs the lift curve with the cutoff as a vertical line.
#' @param id module id
#' @param explainer a `ClassifierExplainer`
#' @param cutoff reactive of the probability cutoff, or `NULL` for 0.5
#' @param pos_label reactive of the positive class, or `NULL`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' shiny::testServer(app=mod_lift_curve_server,args=list(explainer=explainer),expr={
#'   # the plot, as plotly JSON
#'   json<-output$plot
#' })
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
#' @title Build the cumulative precision UI
#' @description Builds the UI of the cumulative precision plot.
#' @param id module id
#' @return a shiny tag
#' @importFrom plotly plotlyOutput
#' @importFrom shiny NS
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' ui<-bslib::page_fluid(mod_cumulative_precision_ui(id="cumprec"))
#' server<-function(input,output,session) {
#'   mod_cumulative_precision_server(id="cumprec",explainer=explainer,cutoff=shiny::reactive(0.5))
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_cumulative_precision_ui<-function(id) {
  result<-plotly::plotlyOutput(shiny::NS(id,"plot"))
  return(result)
}
##########################################################################################
# MOD CUMULATIVE PRECISION SERVER
##########################################################################################
#' @title Run the cumulative precision server
#' @description Runs the cumulative precision plot with the cutoff as a vertical line.
#' @param id module id
#' @param explainer a `ClassifierExplainer`
#' @param cutoff reactive of the probability cutoff
#' @param pos_label reactive of the positive class, or `NULL`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' args<-list(explainer=explainer,cutoff=shiny::reactive(0.5))
#' shiny::testServer(app=mod_cumulative_precision_server,args=args,expr={
#'   # the plot, as plotly JSON
#'   json<-output$plot
#' })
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
#' @title Build the classification plot UI
#' @description Builds the UI of the classification plot: a percentage checkbox and a plot.
#' @param id module id
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny checkboxInput NS tagList
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' ui<-bslib::page_fluid(mod_classification_ui(id="classification"))
#' server<-function(input,output,session) {
#'   mod_classification_server(id="classification",explainer=explainer,cutoff=shiny::reactive(0.5))
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_classification_ui<-function(id) {
  ns<-shiny::NS(id)
  result<-shiny::tagList(shiny::checkboxInput(ns("percentage"),"Show as percentage",value=FALSE),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD CLASSIFICATION SERVER
##########################################################################################
#' @title Run the classification plot server
#' @description Runs the classification plot: the observed classes below and above the cutoff.
#' @param id module id
#' @param explainer a `ClassifierExplainer`
#' @param cutoff reactive of the probability cutoff
#' @param pos_label reactive of the positive class, or `NULL`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' args<-list(explainer=explainer,cutoff=shiny::reactive(0.5))
#' shiny::testServer(app=mod_classification_server,args=args,expr={
#'   session$setInputs(percentage=TRUE)
#'   # the plot, as plotly JSON
#'   json<-output$plot
#' })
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
#' @title Build the predicted probability UI
#' @description Builds the UI of the predicted probability of one row: one large number and a
#'   table.
#' @param id module id
#' @return a shiny tag list
#' @importFrom shiny NS tableOutput tagList uiOutput
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' ui<-bslib::page_fluid(mod_classifier_prediction_summary_ui(id="prediction"))
#' server<-function(input,output,session) {
#'   index<-shiny::reactive(explainer$get_index(idx=3))
#'   mod_classifier_prediction_summary_server(id="prediction",explainer=explainer,index=index)
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_classifier_prediction_summary_ui<-function(id) {
  ns<-shiny::NS(id)
  result<-shiny::tagList(shiny::uiOutput(ns("hero")),shiny::tableOutput(ns("table")))
  return(result)
}
##########################################################################################
# MOD CLASSIFIER PREDICTION SUMMARY SERVER
##########################################################################################
#' @title Run the predicted probability server
#' @description Runs the predicted probability of one row: the probability of the positive class,
#'   large, and a table of all classes.
#' @param id module id
#' @param explainer a `ClassifierExplainer`
#' @param index reactive of a row name; or give `X_row`
#' @param X_row reactive of a data frame with one row of encoded features
#' @param pos_label reactive of the positive class, or `NULL`
#' @return nothing useful; the module fills `output$hero` and `output$table`
#' @importFrom shiny moduleServer reactive renderUI req
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' args<-list(explainer=explainer,index=shiny::reactive(explainer$get_index(idx=3)))
#' shiny::testServer(app=mod_classifier_prediction_summary_server,args=args,expr={
#'   # the table, as HTML
#'   html<-output$table
#' })
mod_classifier_prediction_summary_server<-function(id,explainer,index=NULL,X_row=NULL,
                                                   pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    prediction<-shiny::reactive({
      idx<-read_reactive(index)
      xrow<-read_reactive(X_row)
      shiny::req(!is.null(idx)||!is.null(xrow))
      explainer$get_prediction_result_df(index=idx,X_row=xrow)
    })
    output$hero<-shiny::renderUI({
      df<-prediction()
      pl<-resolve_pos_label(explainer,read_reactive(pos_label))
      build_hero_number(paste0(round(100*df$Probability[pl]),"%"),
                        paste("predicted probability of",df$Label[pl]))
    })
    output$table<-render_table(prediction())
  })
  return(result)
}
