# What-if manual feature editor module
#
# One input per (merged-categorical) feature; `mod_feature_input_server()`
# returns a reactive 1-row data.frame re-expanded back into the model's
# *encoded* column space (onehot columns), ready to pass as `X_row` to any
# explainer method (`get_contrib_df()`, `compute_pdp_df()`, `get_prediction_result_df()`, ...).

##########################################################################################
# GET FEATURE INPUT ID
##########################################################################################
#' @title Get the id of a feature input
#' @description Gets the input id of the what-if input of a feature.
#' @param col feature name
#' @return character string
#' @keywords internal
#' @examples
#' rexplainerdashboard:::get_feature_input_id(col="No_of_siblings_plus_spouses_on_board")
get_feature_input_id<-function(col) {
  result<-paste0("feat_",make.names(col))
  return(result)
}

##########################################################################################
# MOD FEATURE INPUT UI
##########################################################################################
#' @title Build the what-if inputs UI
#' @description Builds the UI of the what-if editor: an input per feature and a control to load the
#'   values of a row.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param n_cols number of columns of inputs
#' @return a shiny tag list
#' @importFrom shiny actionButton column fluidRow NS selectizeInput tagList
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' ui<-bslib::page_fluid(mod_feature_input_ui(id="features",explainer=explainer,n_cols=3))
#' server<-function(input,output,session) {
#'   mod_feature_input_server(id="features",explainer=explainer)
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_feature_input_ui<-function(id,explainer,n_cols=3) {
  ns<-shiny::NS(id)
  Xc<-explainer$X_cats
  widgets<-lapply(names(Xc),
                  function(col) build_feature_input_widget(ns(get_feature_input_id(col)),col,
                                                           Xc[[col]],explainer$na_fill))
  per_col<-ceiling(length(widgets)/n_cols)
  cols<-lapply(seq_len(n_cols),function(i) build_widget_column(widgets,i,per_col,n_cols))
  load_select<-shiny::selectizeInput(ns("load_index"),"Load values from observation:",choices=NULL)
  load_button<-shiny::actionButton(ns("load"),"Load",style="margin-top:25px;")
  result<-shiny::tagList(shiny::fluidRow(shiny::column(6,load_select),shiny::column(2,load_button)),
                         shiny::fluidRow(cols))
  return(result)
}

##########################################################################################
# BUILD FEATURE INPUT WIDGET
##########################################################################################
#' @title Build the input of a feature
#' @description Builds the what-if input of one feature: a number that starts at the median, or a
#'   dropdown of the levels of a category.
#' @details The median leaves out the `na_fill` value.
#' @param input_id id of the input
#' @param col feature name, the label of the input
#' @param v values of the feature
#' @param na_fill value that stands for a missing value
#' @return a shiny tag
#' @importFrom shiny numericInput selectInput
#' @importFrom stats median
#' @keywords internal
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' rexplainerdashboard:::build_feature_input_widget(input_id="feat_Age",col="Age",
#'                                                  v=explainer$X_cats$Age,na_fill=-999)
build_feature_input_widget<-function(input_id,col,v,na_fill=NULL) {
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
#' @title Run the what-if inputs server
#' @description Runs the what-if editor and returns the edited row in the encoded columns of the
#'   model.
#' @details The row has the one-hot columns again, ready to pass as `X_row` to the methods of the
#'   explainer, such as `get_contrib_df()`, `compute_pdp_df()` and `get_prediction_result_df()`.
#'   `load_from` mirrors the `IndexConnector` of the Python what-if tab.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param load_from reactive of a row name whose values fill the inputs when it changes, or `NULL`
#' @return reactive of a data frame with one row of encoded features
#' @importFrom shiny moduleServer observeEvent reactive req updateSelectizeInput
#' @importFrom stats setNames
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' shiny::testServer(app=mod_feature_input_server,args=list(explainer=explainer),expr={
#'   session$setInputs(feat_Age=30,feat_PassengerClass=1,feat_Fare=50,feat_Sex="female",
#'                     feat_No_of_siblings_plus_spouses_on_board=0)
#'   session$returned()
#' })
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
      vals<-stats::setNames(lapply(cols,function(col) input[[get_feature_input_id(col)]]),cols)
      shiny::req(!any(vapply(vals,is.null,logical(1))))
      expand_cats_row(as.data.frame(vals,stringsAsFactors=FALSE,check.names=FALSE),explainer)
    })
  })
  return(result)
}

##########################################################################################
# FILL FEATURE INPUTS
##########################################################################################
#' @title Fill the what-if inputs
#' @description Puts the values of a stored row into the what-if inputs.
#' @param session shiny session of the what-if module
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param index row name
#' @return `NULL`, invisibly
#' @importFrom shiny updateNumericInput updateSelectInput
#' @keywords internal
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' shiny::testServer(app=mod_feature_input_server,args=list(explainer=explainer),expr={
#'   rexplainerdashboard:::fill_feature_inputs(session=session,explainer=explainer,
#'                                             index=explainer$get_index(idx=3))
#' })
fill_feature_inputs<-function(session,explainer,index) {
  row<-explainer$get_X_cats_row(index=index)
  for (col in names(row)) {
    v<-row[[col]][1]
    if(is.numeric(explainer$X_cats[[col]])) {
      shiny::updateNumericInput(session,get_feature_input_id(col),value=v)
    } else if(!is.na(v)) {
      shiny::updateSelectInput(session,get_feature_input_id(col),selected=as.character(v))
    }
  }
  return(invisible(NULL))
}

##########################################################################################
# EXPAND CATS ROW
##########################################################################################
#' @title Expand a row into the encoded columns
#' @description Turns one row with the one-hot groups merged back into the encoded columns of
#'   `explainer$X`, with their types.
#' @details An emptied number input (`NA`) becomes the `na_fill` value.
#' @param row_cats data frame with one row, one-hot groups merged
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return data frame with one row and the columns of `explainer$X`
#' @keywords internal
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' row<-explainer$get_X_cats_row(index=explainer$get_index(idx=3))
#' rexplainerdashboard:::expand_cats_row(row_cats=row,explainer=explainer)
expand_cats_row<-function(row_cats,explainer) {
  out<-explainer$X[1,,drop=FALSE]
  rownames(out)<-"what-if"
  for (col in names(row_cats)) {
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
# BUILD WIDGET COLUMN
##########################################################################################
#' @title Build a column of inputs
#' @description Builds column `i` of the what-if inputs.
#' @param widgets list of inputs
#' @param i number of the column
#' @param per_col number of inputs per column
#' @param n_cols number of columns
#' @return a `shiny::column()`
#' @importFrom shiny column
#' @keywords internal
#' @examples
#' widgets<-list(shiny::numericInput(inputId="a",label="a",value=1),
#'               shiny::numericInput(inputId="b",label="b",value=2))
#' rexplainerdashboard:::build_widget_column(widgets=widgets,i=1,per_col=1,n_cols=2)
build_widget_column<-function(widgets,i,per_col,n_cols) {
  lo<-(i-1)*per_col+1
  hi<-min(i*per_col,length(widgets))
  if(lo>hi)
    return(shiny::column(12%/%n_cols))
  result<-shiny::column(12%/%n_cols,widgets[lo:hi])
  return(result)
}
