#' What-if manual feature editor module
#'
#' One input per (merged-categorical) feature; `mod_feature_input_server()`
#' returns a reactive 1-row data.frame re-expanded back into the model's
#' *encoded* column space (onehot columns), ready to pass as `X_row` to any
#' explainer method (`get_contrib_df()`, `pdp_df()`, `prediction_result_df()`, ...).
#' @name mod_feature_input
#' @param id module id
#' @param explainer a ClassifierExplainer or RegressionExplainer
NULL

##########################################################################################
# FEATURE INPUT ID
##########################################################################################
.feature_input_id<-function(col) {
  result<-paste0("feat_",make.names(col))
  return(result)
}

##########################################################################################
# MOD FEATURE INPUT UI
##########################################################################################
#' @describeIn mod_feature_input UI: one input widget per feature + a
#' "load from observation" control
#' @param n_cols number of columns of inputs
#' @export
mod_feature_input_ui<-function(id,explainer,n_cols=3) {
  ns<-shiny::NS(id)
  Xc<-explainer$X_cats
  widgets<-lapply(names(Xc),
                  function(col) feature_input_widget(ns(.feature_input_id(col)),col,Xc[[col]],
                                                     explainer$na_fill))
  per_col<-ceiling(length(widgets)/n_cols)
  cols<-lapply(seq_len(n_cols),function(i) widget_column(widgets,i,per_col,n_cols))
  load_select<-shiny::selectizeInput(ns("load_index"),"Load values from observation:",choices=NULL)
  load_button<-shiny::actionButton(ns("load"),"Load",style="margin-top:25px;")
  result<-shiny::tagList(shiny::fluidRow(shiny::column(6,load_select),shiny::column(2,load_button)),
                         shiny::fluidRow(cols))
  return(result)
}

##########################################################################################
# FEATURE INPUT WIDGET
##########################################################################################
# The input of one feature: a number input starting at the median (the
# na_fill sentinel left out), or a dropdown of the levels of a category.
feature_input_widget<-function(input_id,col,v,na_fill=NULL) {
  if(is.numeric(v)) {
    ok<-!is.na(v)
    if(!is.null(na_fill))
      ok<-ok&v!=na_fill
    start<-if(any(ok)) stats::median(v[ok]) else 0
    return(shiny::numericInput(input_id,col,value=start))
  }
  lv<-levels(as.factor(v))
  result<-shiny::selectInput(input_id,col,choices=lv,selected=lv[1])
  return(result)
}

##########################################################################################
# MOD FEATURE INPUT SERVER
##########################################################################################
#' @describeIn mod_feature_input server: returns a reactive 1-row encoded data.frame
#' @param load_from optional reactive() of an index string; when it changes,
#'   the inputs are populated from that stored observation (mirrors the
#'   Python what-if tab's `IndexConnector` into `FeatureInputComponent`)
#' @export
mod_feature_input_server<-function(id,explainer,load_from=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    cols<-names(explainer$X_cats)
    shiny::updateSelectizeInput(session,"load_index",choices=explainer$get_index_list(),server=TRUE)
    shiny::observeEvent(input$load,{
      shiny::req(input$load_index)
      fill_feature_inputs(session,explainer,input$load_index)
    })
    if(!is.null(load_from)) {
      shiny::observeEvent(load_from(),{
        shiny::req(load_from())
        fill_feature_inputs(session,explainer,load_from())
      })
    }
    shiny::reactive({
      shiny::req(length(cols)>0)
      vals<-stats::setNames(lapply(cols,function(col) input[[.feature_input_id(col)]]),cols)
      shiny::req(!any(vapply(vals,is.null,logical(1))))
      expand_cats_row(as.data.frame(vals,stringsAsFactors=FALSE,check.names=FALSE),explainer)
    })
  })
  return(result)
}

##########################################################################################
# FILL FEATURE INPUTS
##########################################################################################
# Put the values of a stored observation into the what-if inputs.
fill_feature_inputs<-function(session,explainer,index) {
  row<-explainer$get_X_cats_row(index=index)
  for(col in names(row)) {
    v<-row[[col]][1]
    if(is.numeric(explainer$X_cats[[col]])) {
      shiny::updateNumericInput(session,.feature_input_id(col),value=v)
    } else if(!is.na(v)) {
      shiny::updateSelectInput(session,.feature_input_id(col),selected=as.character(v))
    }
  }
  return(invisible(NULL))
}

##########################################################################################
# EXPAND CATS ROW
##########################################################################################
# Re-expand a 1-row "merged categorical" data.frame back into the model's
# encoded column space, matching `explainer$X`'s columns (and their types).
# An emptied number input (NA) becomes the na_fill value.
expand_cats_row<-function(row_cats,explainer) {
  out<-explainer$X[1,,drop=FALSE]
  rownames(out)<-"what-if"
  for(col in names(row_cats)) {
    v<-row_cats[[col]][1]
    if(col%in%names(explainer$cats)) {
      out<-set_feature_value(out,col,as.character(v),explainer$cats)
    } else if(col%in%names(out)) {
      if(is.factor(explainer$X[[col]])) {
        out[[col]]<-factor(as.character(v),levels=levels(explainer$X[[col]]))
      } else if(is.numeric(explainer$X[[col]])) {
        v<-suppressWarnings(as.numeric(v))
        out[[col]]<-if(is.na(v)) explainer$na_fill else v
      } else {
        out[[col]]<-v
      }
    }
  }
  return(out)
}

##########################################################################################
# WIDGET COLUMN
##########################################################################################
# column i of the what-if inputs
widget_column<-function(widgets,i,per_col,n_cols) {
  lo<-(i-1)*per_col+1
  hi<-min(i*per_col,length(widgets))
  if(lo>hi)
    return(shiny::column(12%/%n_cols))
  result<-shiny::column(12%/%n_cols,widgets[lo:hi])
  return(result)
}
