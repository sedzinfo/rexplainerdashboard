#' Overview Shiny modules: importances, feature descriptions, partial dependence
#' @name mod_overview
#' @param id module id
#' @param explainer a ClassifierExplainer or RegressionExplainer
#' @param pos_label reactive() of the positive class (classifiers), or NULL
NULL

##########################################################################################
# MOD IMPORTANCES UI
##########################################################################################
#' @describeIn mod_overview UI: feature-importances bar chart + controls
#' @export
mod_importances_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  kinds<-if(is.null(explainer$y)) "shap" else c("shap","permutation")
  kind_input<-shiny::selectInput(ns("kind"),"Importance type:",choices=kinds)
  result<-shiny::tagList(two_columns(NULL,kind_input,NULL,features_input(ns("depth"),explainer)),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD IMPORTANCES SERVER
##########################################################################################
#' @describeIn mod_overview server
#' @export
mod_importances_server<-function(id,explainer,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure({
      shiny::req(input$kind,input$depth)
      explainer$plot_importances(kind=input$kind,topx=input$depth,
                                 pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD FEATURE DESCRIPTIONS UI
##########################################################################################
#' @describeIn mod_overview UI: feature descriptions table
#' @export
mod_feature_descriptions_ui<-function(id) {
  ns<-shiny::NS(id)
  result<-shiny::tagList(shiny::selectInput(ns("sort"),"Sort by:",choices=c("alphabet","shap")),
                         shiny::tableOutput(ns("table")))
  return(result)
}
##########################################################################################
# MOD FEATURE DESCRIPTIONS SERVER
##########################################################################################
#' @describeIn mod_overview server
#' @export
mod_feature_descriptions_server<-function(id,explainer,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$table<-render_table({
      explainer$get_descriptions_df(sort=input$sort%||%"alphabet",
                                    pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD PDP UI
##########################################################################################
#' @describeIn mod_overview UI: partial dependence plot + controls
#' @export
mod_pdp_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  sample_input<-shiny::numericInput(ns("sample"),"Sample size:",value=min(300,nrow(explainer$X)),
                                    min=10,max=nrow(explainer$X))
  grid_input<-shiny::numericInput(ns("gridpoints"),"Grid points:",value=10,min=3,max=30)
  controls<-shiny::fluidRow(shiny::column(6,feature_select(ns("col"),explainer)),
                            shiny::column(3,sample_input),shiny::column(3,grid_input))
  result<-shiny::tagList(controls,plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD PDP SERVER
##########################################################################################
#' @describeIn mod_overview server
#' @param index reactive() of a stored index (mutually exclusive with `X_row`)
#' @param X_row reactive() of a 1-row encoded data.frame, e.g. from [mod_feature_input_server()]
#' @export
mod_pdp_server<-function(id,explainer,index=NULL,X_row=NULL,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure({
      shiny::req(input$col,input$sample,input$gridpoints)
      explainer$plot_pdp(input$col,index=read_reactive(index),X_row=read_reactive(X_row),
                         sample=input$sample,n_grid_points=input$gridpoints,
                         pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}
