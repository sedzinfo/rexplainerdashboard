# Regression performance Shiny modules

##########################################################################################
# MOD REGRESSION SUMMARY UI
##########################################################################################
#' @title Build the regression metrics UI
#' @description Builds the UI of the metrics table of a regression model.
#' @param id module id
#' @return a shiny tag
#' @importFrom shiny NS tableOutput
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="regression")
#' ui<-bslib::page_fluid(mod_regression_summary_ui(id="summary"))
#' server<-function(input,output,session) {
#'   mod_regression_summary_server(id="summary",explainer=explainer)
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_regression_summary_ui<-function(id) {
  result<-shiny::tableOutput(shiny::NS(id,"table"))
  return(result)
}
##########################################################################################
# MOD REGRESSION SUMMARY SERVER
##########################################################################################
#' @title Run the regression metrics server
#' @description Runs the metrics table of a regression model.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @return nothing useful; the module fills `output$table`
#' @importFrom shiny moduleServer
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="regression")
#' shiny::testServer(app=mod_regression_summary_server,args=list(explainer=explainer),expr={
#'   # the table, as HTML
#'   html<-output$table
#' })
mod_regression_summary_server<-function(id,explainer) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$table<-render_table(explainer$report_metrics())
  })
  return(result)
}

##########################################################################################
# MOD PREDICTED VS ACTUAL UI
##########################################################################################
#' @title Build the predicted against observed UI
#' @description Builds the UI of the plot of the predicted against the observed values.
#' @param id module id
#' @return a shiny tag
#' @importFrom plotly plotlyOutput
#' @importFrom shiny NS
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="regression")
#' ui<-bslib::page_fluid(mod_predicted_vs_actual_ui(id="pva"))
#' server<-function(input,output,session) {
#'   mod_predicted_vs_actual_server(id="pva",explainer=explainer)
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_predicted_vs_actual_ui<-function(id) {
  result<-plotly::plotlyOutput(shiny::NS(id,"plot"))
  return(result)
}
##########################################################################################
# MOD PREDICTED VS ACTUAL SERVER
##########################################################################################
#' @title Run the predicted against observed server
#' @description Runs the plot of the predicted against the observed values.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="regression")
#' shiny::testServer(app=mod_predicted_vs_actual_server,args=list(explainer=explainer),expr={
#'   # the plot, as plotly JSON
#'   json<-output$plot
#' })
mod_predicted_vs_actual_server<-function(id,explainer) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure(explainer$plot_predicted_vs_actual())
  })
  return(result)
}

##########################################################################################
# MOD RESIDUALS UI
##########################################################################################
#' @title Build the residuals UI
#' @description Builds the UI of the residuals plot: two dropdowns and a plot.
#' @param id module id
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny NS selectInput tagList
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="regression")
#' ui<-bslib::page_fluid(mod_residuals_ui(id="residuals"))
#' server<-function(input,output,session) {
#'   mod_residuals_server(id="residuals",explainer=explainer)
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_residuals_ui<-function(id) {
  ns<-shiny::NS(id)
  vs_input<-shiny::selectInput(ns("vs"),"Residuals vs:",choices=c("predicted","actual"))
  kind_input<-shiny::selectInput(ns("kind"),"Residuals type:",
                                 choices=c("difference","ratio","log-ratio"))
  result<-shiny::tagList(build_two_columns(NULL,vs_input,NULL,kind_input),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD RESIDUALS SERVER
##########################################################################################
#' @title Run the residuals server
#' @description Runs the residuals plot against the predicted or the observed values.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer req
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="regression")
#' shiny::testServer(app=mod_residuals_server,args=list(explainer=explainer),expr={
#'   session$setInputs(vs="actual",kind="ratio")
#'   # the plot, as plotly JSON
#'   json<-output$plot
#' })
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
#' @title Build the values against a feature UI
#' @description Builds the UI of the plot of the observed, predicted or residual values against a
#'   feature.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny NS selectInput tagList
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="regression")
#' ui<-bslib::page_fluid(mod_regression_vs_col_ui(id="vscol",explainer=explainer))
#' server<-function(input,output,session) {
#'   mod_regression_vs_col_server(id="vscol",explainer=explainer)
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_regression_vs_col_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  displays<-if(is.null(explainer$y)) "predicted" else c("observed","predicted","difference","ratio",
                                                        "log-ratio")
  display_input<-shiny::selectInput(ns("display"),"Display:",choices=displays)
  result<-shiny::tagList(build_two_columns(NULL,build_feature_select(ns("col"),explainer),NULL,
                                           display_input),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD REGRESSION VS COL SERVER
##########################################################################################
#' @title Run the values against a feature server
#' @description Runs the plot of the observed, predicted or residual values against a feature.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer req
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="regression")
#' shiny::testServer(app=mod_regression_vs_col_server,args=list(explainer=explainer),expr={
#'   session$setInputs(col="PassengerClass",display="observed")
#'   # the plot, as plotly JSON
#'   json<-output$plot
#' })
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
#' @title Build the predicted value UI
#' @description Builds the UI of the predicted value of one row: one large number and a table.
#' @param id module id
#' @return a shiny tag list
#' @importFrom shiny NS tableOutput tagList uiOutput
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="regression")
#' ui<-bslib::page_fluid(mod_regression_prediction_summary_ui(id="prediction"))
#' server<-function(input,output,session) {
#'   index<-shiny::reactive(explainer$get_index(idx=3))
#'   mod_regression_prediction_summary_server(id="prediction",explainer=explainer,index=index)
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_regression_prediction_summary_ui<-function(id) {
  ns<-shiny::NS(id)
  result<-shiny::tagList(shiny::uiOutput(ns("hero")),shiny::tableOutput(ns("table")))
  return(result)
}
##########################################################################################
# MOD REGRESSION PREDICTION SUMMARY SERVER
##########################################################################################
#' @title Run the predicted value server
#' @description Runs the predicted value of one row: the value, large, and a table with the
#'   observed value.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @param index reactive of a row name; or give `X_row`
#' @param X_row reactive of a data frame with one row of encoded features
#' @return nothing useful; the module fills `output$hero` and `output$table`
#' @importFrom shiny moduleServer reactive renderUI req
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="regression")
#' args<-list(explainer=explainer,index=shiny::reactive(explainer$get_index(idx=3)))
#' shiny::testServer(app=mod_regression_prediction_summary_server,args=args,expr={
#'   # the table, as HTML
#'   html<-output$table
#' })
mod_regression_prediction_summary_server<-function(id,explainer,index=NULL,X_row=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    prediction<-shiny::reactive({
      idx<-read_reactive(index)
      xrow<-read_reactive(X_row)
      shiny::req(!is.null(idx)||!is.null(xrow))
      explainer$get_prediction_result_df(index=idx,X_row=xrow)
    })
    output$hero<-shiny::renderUI({
      df<-prediction()
      value<-trimws(paste(format(df$Predicted,big.mark=","),explainer$units))
      build_hero_number(value,paste("predicted",explainer$target))
    })
    output$table<-render_table(prediction())
  })
  return(result)
}
