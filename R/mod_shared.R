#' Low-level shared Shiny modules
#'
#' These replace the Python library's `PosLabelSelector`/`IndexSelector` plus
#' the `Connector` classes: instead of N Dash element ids kept in sync via a
#' broadcast callback, each composite owns one reactive for cross-cutting
#' state (index/cutoff/pos_label/highlight) and every module that needs it
#' receives it as an explicit reactive argument. Modules pass the positive
#' class on to the explainer's methods; they never change the explainer, so
#' one explainer can serve several sessions.
#' @name mod_shared
NULL

##########################################################################################
# MOD POS LABEL UI
##########################################################################################
#' @describeIn mod_shared UI: positive-class dropdown (classifier only)
#' @param id module id
#' @param explainer a ClassifierExplainer or RegressionExplainer
#' @export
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
#' @describeIn mod_shared server: returns a reactive positive-class label (or NULL for regression)
#' @export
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
#' @describeIn mod_shared UI: index dropdown + "Random" button, with optional
#' filter controls (label multiselect for classifiers, y-range for regression)
#' @param label label of the index dropdown
#' @export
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
#' @describeIn mod_shared server: returns a reactive selected index string
#' @export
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
# A random index within the filters of the index selector (an error when no
# row matches): observed labels for classifiers, an observed range for regression.
pick_random_index<-function(explainer,filter_labels=NULL,filter_y=NULL) {
  if(inherits(explainer,"ClassifierExplainer")) {
    y_vals<-if(is.null(explainer$y)) NULL else explainer$y_values[explainer$labels%in%filter_labels]
    return(explainer$random_index(y_values=y_vals))
  }
  result<-explainer$random_index(y_min=filter_y[1],y_max=filter_y[2])
  return(result)
}

##########################################################################################
# MOD CUTOFF UI
##########################################################################################
#' @describeIn mod_shared UI: cutoff slider (classifier metrics/plots)
#' @param value starting cutoff
#' @export
mod_cutoff_ui<-function(id,value=0.5) {
  ns<-shiny::NS(id)
  result<-shiny::sliderInput(ns("cutoff"),"Cutoff:",min=0.01,max=0.99,value=value,step=0.01,
                             width="32rem")
  return(result)
}
##########################################################################################
# MOD CUTOFF SERVER
##########################################################################################
#' @describeIn mod_shared server: returns a reactive cutoff value
#' @export
mod_cutoff_server<-function(id) {
  result<-shiny::moduleServer(id,
                              function(input,output,session) shiny::reactive(input$cutoff%||%0.5))
  return(result)
}

##########################################################################################
# FEATURES INPUT
##########################################################################################
# the "Number of features" input of several plots
features_input<-function(input_id,explainer,label="Number of features:") {
  result<-shiny::numericInput(input_id,label,value=min(10,explainer$n_features),min=1,
                              max=explainer$n_features)
  return(result)
}
##########################################################################################
# FEATURE SELECT
##########################################################################################
# a feature dropdown, the most important feature first ("None" first with none=TRUE)
feature_select<-function(input_id,explainer,label="Feature:",none=FALSE,selected=NULL) {
  cols<-explainer$columns_ranked_by_shap()
  if(none)
    cols<-c("None",cols)
  result<-shiny::selectInput(input_id,label,choices=cols,selected=selected)
  return(result)
}
