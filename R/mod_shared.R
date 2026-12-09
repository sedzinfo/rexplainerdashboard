# Low-level shared Shiny modules
#
# These replace the Python library's `PosLabelSelector`/`IndexSelector` plus
# the `Connector` classes: instead of N Dash element ids kept in sync via a
# broadcast callback, each composite owns one reactive for cross-cutting
# state (index/cutoff/pos_label/highlight) and every module that needs it
# receives it as an explicit reactive argument. Modules pass the positive
# class on to the explainer's methods; they never change the explainer, so
# one explainer can serve several sessions.

##########################################################################################
# MOD POS LABEL UI
##########################################################################################
#' @title Build the class selector UI
#' @description Builds the UI of the class selector: a dropdown of the classes of a classifier.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return a shiny tag, or `NULL` for a regression explainer
#' @importFrom shiny div NS selectInput span
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' ui<-bslib::page_fluid(mod_pos_label_ui(id="pos_label",explainer=explainer))
#' server<-function(input,output,session) {
#'   mod_pos_label_server(id="pos_label",explainer=explainer)
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_pos_label_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  if(!inherits(explainer,"ClassifierExplainer"))
    return(NULL)
  select<-shiny::selectInput(ns("pos_label"),NULL,choices=explainer$labels,
                             selected=explainer$pos_label_str,width="11rem")
  result<-shiny::div(class="ed-pos-label",shiny::span("Positive class"),select)
  return(result)
}
##########################################################################################
# MOD POS LABEL SERVER
##########################################################################################
#' @title Run the class selector server
#' @description Runs the class selector and returns the chosen class.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return reactive of the class label, or of `NULL` for a regression explainer
#' @importFrom shiny moduleServer reactive
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' shiny::testServer(app=mod_pos_label_server,args=list(explainer=explainer),expr={
#'   session$setInputs(pos_label="Not survived")
#'   session$returned()
#' })
mod_pos_label_server<-function(id,explainer) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    if(!inherits(explainer,"ClassifierExplainer"))
      return(shiny::reactive(NULL))
    shiny::reactive(input$pos_label%||%explainer$pos_label_str)
  })
  return(result)
}

##########################################################################################
# MOD RANDOM INDEX UI
##########################################################################################
#' @title Build the row selector UI
#' @description Builds the UI of the row selector: a dropdown of row names, a "Random" button and
#'   filters.
#' @details The filters are a multiselect of the observed classes for a classifier, and a range of
#'   the observed values for regression.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param label label of the dropdown; `NULL` for the `index_name` of the explainer
#' @return a shiny tag list
#' @importFrom shiny actionButton icon NS selectInput selectizeInput sliderInput tagList
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' ui<-bslib::page_fluid(mod_random_index_ui(id="index",explainer=explainer))
#' server<-function(input,output,session) {
#'   mod_random_index_server(id="index",explainer=explainer)
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_random_index_ui<-function(id,explainer,label=NULL) {
  ns<-shiny::NS(id)
  label<-label%||%
         if(identical(explainer$index_name,"index")) "Observation" else explainer$index_name
  is_clf<-inherits(explainer,"ClassifierExplainer")
  filter<-NULL
  if(!is.null(explainer$y)) {
    filter<-if(is_clf) {
      shiny::selectInput(ns("filter_labels"),"Restrict to observed label:",choices=explainer$labels,
                         selected=explainer$labels,multiple=TRUE)
    } else {
      shiny::sliderInput(ns("filter_y"),"Restrict to observed value range:",
                         min=min(explainer$y,na.rm=TRUE),max=max(explainer$y,na.rm=TRUE),
                         value=range(explainer$y,na.rm=TRUE))
    }
  }
  # the choices are sent by the server (server-side selectize): a dropdown with
  # every row name in the page would be slow for large data
  result<-shiny::tagList(shiny::selectizeInput(ns("index"),label,choices=NULL),
                         shiny::actionButton(ns("random"),"Random",icon=shiny::icon("dice")),filter)
  return(result)
}
##########################################################################################
# MOD RANDOM INDEX SERVER
##########################################################################################
#' @title Run the row selector server
#' @description Runs the row selector and returns the chosen row name.
#' @details The dropdown gets its choices from the server, so it stays quick with many rows.
#'   "Random" picks a row within the filters, or shows a notice when no row matches.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return reactive of the row name
#' @importFrom shiny moduleServer observeEvent reactive req showNotification updateSelectizeInput
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' shiny::testServer(app=mod_random_index_server,args=list(explainer=explainer),expr={
#'   session$setInputs(index="Palsson, Master. Gosta Leonard")
#'   session$returned()
#' })
mod_random_index_server<-function(id,explainer) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    idx_list<-explainer$get_index_list()
    shiny::updateSelectizeInput(session,"index",choices=idx_list,selected=idx_list[1],server=TRUE)
    shiny::observeEvent(input$random,{
      idx<-tryCatch(pick_random_index(explainer,input$filter_labels,input$filter_y),
                    error=function(e) NULL)
      if(is.null(idx)) {
        shiny::showNotification("No observation matches the filter.",type="warning")
        return()
      }
      shiny::updateSelectizeInput(session,"index",choices=idx_list,selected=idx,server=TRUE)
    })
    shiny::reactive({
      shiny::req(input$index)
      input$index
    })
  })
  return(result)
}

##########################################################################################
# PICK RANDOM INDEX
##########################################################################################
#' @title Pick a random row within the filters
#' @description Picks a random row name within the filters of the row selector.
#' @details The filters are the observed labels for a classifier and a range of observed values
#'   for regression. When no row matches, it stops with an error.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param filter_labels observed labels to choose from (classifiers)
#' @param filter_y lowest and highest observed value (regression)
#' @return row name
#' @keywords internal
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' rexplainerdashboard:::pick_random_index(explainer=explainer,filter_labels="Survived")
pick_random_index<-function(explainer,filter_labels=NULL,filter_y=NULL) {
  if(inherits(explainer,"ClassifierExplainer")) {
    y_vals<-if(is.null(explainer$y)) NULL else explainer$y_values[explainer$labels%in%filter_labels]
    return(explainer$get_random_index(y_values=y_vals))
  }
  result<-explainer$get_random_index(y_min=filter_y[1],y_max=filter_y[2])
  return(result)
}

##########################################################################################
# MOD CUTOFF UI
##########################################################################################
#' @title Build the cutoff UI
#' @description Builds the UI of the cutoff: a slider of the probability cutoff of a classifier.
#' @param id module id
#' @param value cutoff to start with
#' @return a shiny tag
#' @importFrom shiny NS sliderInput
#' @export
#' @examples
#' ui<-bslib::page_fluid(mod_cutoff_ui(id="cutoff",value=0.5))
#' server<-function(input,output,session) {
#'   mod_cutoff_server(id="cutoff")
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_cutoff_ui<-function(id,value=0.5) {
  ns<-shiny::NS(id)
  result<-shiny::sliderInput(ns("cutoff"),"Cutoff:",min=0.01,max=0.99,value=value,step=0.01,
                             width="32rem")
  return(result)
}
##########################################################################################
# MOD CUTOFF SERVER
##########################################################################################
#' @title Run the cutoff server
#' @description Runs the cutoff slider and returns the chosen cutoff.
#' @param id module id
#' @return reactive of the cutoff
#' @importFrom shiny moduleServer reactive
#' @export
#' @examples
#' shiny::testServer(app=mod_cutoff_server,expr={
#'   session$setInputs(cutoff=0.3)
#'   session$returned()
#' })
mod_cutoff_server<-function(id) {
  result<-shiny::moduleServer(id,
                              function(input,output,session) shiny::reactive(input$cutoff%||%0.5))
  return(result)
}

##########################################################################################
# BUILD FEATURES INPUT
##########################################################################################
#' @title Build the number of features input
#' @description Builds the "Number of features" input of several plots.
#' @param input_id id of the input
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param label label of the input
#' @return a shiny tag
#' @importFrom shiny numericInput
#' @keywords internal
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' rexplainerdashboard:::build_features_input(input_id="depth",explainer=explainer)
build_features_input<-function(input_id,explainer,label="Number of features:") {
  result<-shiny::numericInput(input_id,label,value=min(10,explainer$n_features),min=1,
                              max=explainer$n_features)
  return(result)
}
##########################################################################################
# BUILD FEATURE SELECT
##########################################################################################
#' @title Build a feature dropdown
#' @description Builds a dropdown of the features, the most important first.
#' @param input_id id of the input
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param label label of the dropdown
#' @param none put "None" first
#' @param selected the feature selected at the start; `NULL` for the first
#' @return a shiny tag
#' @importFrom shiny selectInput
#' @keywords internal
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' rexplainerdashboard:::build_feature_select(input_id="col",explainer=explainer,none=TRUE)
build_feature_select<-function(input_id,explainer,label="Feature:",none=FALSE,selected=NULL) {
  cols<-explainer$get_columns_ranked_by_shap()
  if(none)
    cols<-c("None",cols)
  result<-shiny::selectInput(input_id,label,choices=cols,selected=selected)
  return(result)
}
