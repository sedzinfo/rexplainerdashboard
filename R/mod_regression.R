#' Regression performance Shiny modules
#' @name mod_regression
#' @param id module id
#' @param explainer a RegressionExplainer
NULL

##########################################################################################
# MOD REGRESSION SUMMARY UI
##########################################################################################
#' @describeIn mod_regression UI: regression metrics table
#' @export
mod_regression_summary_ui<-function(id) {
  result<-shiny::tableOutput(shiny::NS(id,"table"))
  return(result)
}
##########################################################################################
# MOD REGRESSION SUMMARY SERVER
##########################################################################################
#' @describeIn mod_regression server
#' @export
mod_regression_summary_server<-function(id,explainer) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$table<-render_table(explainer$metrics_descriptions())
  })
  return(result)
}

##########################################################################################
# MOD PREDICTED VS ACTUAL UI
##########################################################################################
#' @describeIn mod_regression UI: predicted-vs-actual scatter
#' @export
mod_predicted_vs_actual_ui<-function(id) {
  result<-plotly::plotlyOutput(shiny::NS(id,"plot"))
  return(result)
}
##########################################################################################
# MOD PREDICTED VS ACTUAL SERVER
##########################################################################################
#' @describeIn mod_regression server
#' @export
mod_predicted_vs_actual_server<-function(id,explainer) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure(explainer$plot_predicted_vs_actual())
  })
  return(result)
}

##########################################################################################
# MOD RESIDUALS UI
##########################################################################################
#' @describeIn mod_regression UI: residuals plot + controls
#' @export
mod_residuals_ui<-function(id) {
  ns<-shiny::NS(id)
  vs_input<-shiny::selectInput(ns("vs"),"Residuals vs:",choices=c("predicted","actual"))
  kind_input<-shiny::selectInput(ns("kind"),"Residuals type:",
                                 choices=c("difference","ratio","log-ratio"))
  result<-shiny::tagList(two_columns(NULL,vs_input,NULL,kind_input),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD RESIDUALS SERVER
##########################################################################################
#' @describeIn mod_regression server
#' @export
mod_residuals_server<-function(id,explainer) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure({
      shiny::req(input$kind)
      explainer$plot_residuals(vs_actual=identical(input$vs,"actual"),residuals=input$kind)
    })
  })
  return(result)
}

##########################################################################################
# MOD REGRESSION VS COL UI
##########################################################################################
#' @describeIn mod_regression UI: y/predicted/residuals vs an arbitrary feature
#' @export
mod_regression_vs_col_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  displays<-if(is.null(explainer$y)) "predicted" else c("observed","predicted","difference","ratio",
                                                        "log-ratio")
  display_input<-shiny::selectInput(ns("display"),"Display:",choices=displays)
  result<-shiny::tagList(two_columns(NULL,feature_select(ns("col"),explainer),NULL,display_input),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD REGRESSION VS COL SERVER
##########################################################################################
#' @describeIn mod_regression server
#' @export
mod_regression_vs_col_server<-function(id,explainer) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure({
      shiny::req(input$col,input$display)
      explainer$plot_y_vs_feature(input$col,display=input$display)
    })
  })
  return(result)
}

##########################################################################################
# MOD REGRESSION PREDICTION SUMMARY UI
##########################################################################################
#' @describeIn mod_regression UI: predicted value table for one observation
#' @export
mod_regression_prediction_summary_ui<-function(id) {
  ns<-shiny::NS(id)
  result<-shiny::tagList(shiny::uiOutput(ns("hero")),shiny::tableOutput(ns("table")))
  return(result)
}
##########################################################################################
# MOD REGRESSION PREDICTION SUMMARY SERVER
##########################################################################################
#' @describeIn mod_regression server
#' @param index reactive() of a stored index (mutually exclusive with `X_row`)
#' @param X_row reactive() of a 1-row encoded data.frame
#' @export
mod_regression_prediction_summary_server<-function(id,explainer,index=NULL,X_row=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    prediction<-shiny::reactive({
      idx<-read_reactive(index)
      xrow<-read_reactive(X_row)
      shiny::req(!is.null(idx)||!is.null(xrow))
      explainer$prediction_result_df(index=idx,X_row=xrow)
    })
    output$hero<-shiny::renderUI({
      df<-prediction()
      value<-trimws(paste(format(df$Predicted,big.mark=","),explainer$units))
      hero_number(value,paste("predicted",explainer$target))
    })
    output$table<-render_table(prediction())
  })
  return(result)
}
