#' SHAP Shiny modules: summary, dependence, contributions
#'
#' `mod_shap_summary_server()` and `mod_shap_dependence_server()` replicate
#' the Python library's `ShapSummaryDependenceConnector`: clicking a point
#' (detailed mode) or bar (aggregate mode) in the summary plot updates which
#' feature/observation the dependence plot shows - via
#' `plotly::event_data("plotly_click", source=)` reading `customdata`
#' (packed as `"feature::index"`) rather than parsing hover text.
#' @name mod_shap
#' @param id module id
#' @param explainer a ClassifierExplainer or RegressionExplainer
#' @param pos_label reactive() of the positive class (classifiers), or NULL
NULL

##########################################################################################
# MOD SHAP SUMMARY UI
##########################################################################################
#' @describeIn mod_shap UI: SHAP summary (aggregate bar / detailed beeswarm)
#' @export
mod_shap_summary_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  type_input<-shiny::selectInput(ns("summary_type"),"Summary type:",
                                 choices=c("aggregate","detailed"))
  result<-shiny::tagList(two_columns(NULL,type_input,NULL,features_input(ns("depth"),explainer)),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD SHAP SUMMARY SERVER
##########################################################################################
#' @describeIn mod_shap server: returns a reactive list(feature=, index=) of the
#' last clicked point (index is NULL in aggregate mode - no per-observation dots)
#' @export
mod_shap_summary_server<-function(id,explainer,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    src<-session$ns("plot")
    drawn<-shiny::reactiveVal(FALSE)
    output$plot<-render_figure({
      shiny::req(input$depth)
      on.exit(drawn(TRUE),add=TRUE)
      explainer$plot_shap_summary(topx=input$depth,
                                  detailed=identical(input$summary_type,"detailed"),
                                  pos_label=read_reactive(pos_label),source=src)
    })
    shiny::reactive({
      shiny::req(drawn())
      ed<-plot_click(src,session)
      shiny::req(ed)
      parse_click(ed$customdata)
    })
  })
  return(result)
}

##########################################################################################
# PLOT CLICK
##########################################################################################
# The last click on a plot. Read it only once the plot has been drawn: plotly
# warns (after the flush) about a click source whose plot does not exist yet,
# which is the case for every plot on a tab that has not been opened.
plot_click<-function(source,session) {
  result<-plotly::event_data("plotly_click",source=source,session=session)
  return(result)
}

##########################################################################################
# PARSE CLICK
##########################################################################################
# list(feature =, index =) from the customdata of a clicked point: "feature::index"
# (SHAP summary dots) or a bare feature name (importance bars)
parse_click<-function(customdata) {
  cd<-as.character(customdata)[1]
  if(grepl("::",cd,fixed=TRUE)) {
    parts<-strsplit(cd,"::",fixed=TRUE)[[1]]
    return(list(feature=parts[1],index=paste(parts[-1],collapse="::")))
  }
  result<-list(feature=cd,index=NULL)
  return(result)
}

##########################################################################################
# MOD SHAP DEPENDENCE UI
##########################################################################################
#' @describeIn mod_shap UI: SHAP dependence plot + controls
#' @export
mod_shap_dependence_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  color_input<-feature_select(ns("color_col"),explainer,"Color by:",none=TRUE)
  result<-shiny::tagList(two_columns(NULL,feature_select(ns("col"),explainer),NULL,color_input),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD SHAP DEPENDENCE SERVER
##########################################################################################
#' @describeIn mod_shap server
#' @param click optional reactive() of `list(feature=, index=)` from
#'   [mod_shap_summary_server()] - selecting the feature/observation to show
#' @export
mod_shap_dependence_server<-function(id,explainer,pos_label=NULL,click=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    if(!is.null(click)) {
      shiny::observeEvent(click(),{
        sel<-click()
        if(!is.null(sel$feature)&&sel$feature%in%names(explainer$X_cats)) {
          shiny::updateSelectInput(session,"col",selected=sel$feature)
          top<-explainer$top_shap_interactions(sel$feature,topx=1,
                                               pos_label=read_reactive(pos_label))
          shiny::updateSelectInput(session,"color_col",selected=if(length(top)) top else "None")
        }
      })
    }
    output$plot<-render_figure({
      shiny::req(input$col)
      no_color<-is.null(input$color_col)||identical(input$color_col,"None")
      color_col<-if(no_color) NULL else input$color_col
      highlight<-if(!is.null(click)) tryCatch(click()$index,error=function(e) NULL)
      explainer$plot_dependence(input$col,color_col=color_col,highlight_index=highlight,
                                pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD CONTRIBUTIONS GRAPH UI
##########################################################################################
#' @describeIn mod_shap UI: SHAP contribution waterfall for one observation
#' @export
mod_contributions_graph_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  sort_input<-shiny::selectInput(ns("sort"),"Sort:",
                                 choices=c("abs","high-to-low","low-to-high","importance"))
  result<-shiny::tagList(two_columns(NULL,features_input(ns("depth"),explainer),NULL,sort_input),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD CONTRIBUTIONS GRAPH SERVER
##########################################################################################
#' @describeIn mod_shap server
#' @param index reactive() of a stored index (mutually exclusive with `X_row`)
#' @param X_row reactive() of a 1-row encoded data.frame
#' @export
mod_contributions_graph_server<-function(id,explainer,index=NULL,X_row=NULL,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$plot<-render_figure({
      idx<-read_reactive(index)
      xrow<-read_reactive(X_row)
      shiny::req(!is.null(idx)||!is.null(xrow),input$depth)
      explainer$plot_contributions(index=idx,X_row=xrow,topx=input$depth,sort=input$sort%||%"abs",
                                   pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD CONTRIBUTIONS TABLE UI
##########################################################################################
#' @describeIn mod_shap UI: SHAP contributions as a table
#' @export
mod_contributions_table_ui<-function(id) {
  result<-shiny::tableOutput(shiny::NS(id,"table"))
  return(result)
}
##########################################################################################
# MOD CONTRIBUTIONS TABLE SERVER
##########################################################################################
#' @describeIn mod_shap server
#' @export
mod_contributions_table_server<-function(id,explainer,index=NULL,X_row=NULL,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$table<-render_table({
      idx<-read_reactive(index)
      xrow<-read_reactive(X_row)
      shiny::req(!is.null(idx)||!is.null(xrow))
      explainer$get_contrib_summary_df(index=idx,X_row=xrow,pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD INTERACTION SUMMARY UI
##########################################################################################
#' @describeIn mod_shap UI: SHAP interaction summary for one feature (bars or dots)
#' @export
mod_interaction_summary_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  type_input<-shiny::selectInput(ns("summary_type"),"Summary type:",
                                 choices=c("aggregate","detailed"))
  controls<-shiny::fluidRow(shiny::column(6,feature_select(ns("col"),explainer)),
                            shiny::column(3,type_input),
                            shiny::column(3,features_input(ns("depth"),explainer,"Features:")))
  result<-shiny::tagList(controls,plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD INTERACTION SUMMARY SERVER
##########################################################################################
#' @describeIn mod_shap server: returns a reactive list(col =, feature =, index =):
#' the selected feature and the last clicked partner feature / observation
#' @export
mod_interaction_summary_server<-function(id,explainer,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    src<-session$ns("plot")
    drawn<-shiny::reactiveVal(FALSE)
    output$plot<-render_figure({
      shiny::req(input$col,input$depth)
      on.exit(drawn(TRUE),add=TRUE)
      pl<-read_reactive(pos_label)
      if(identical(input$summary_type,"detailed")) {
        A<-explainer$shap_interactions_cats(pl)
        shown<-explainer$get_interactions_df(input$col,topx=input$depth,pos_label=pl)$Feature
        inter<-as.data.frame(A[,input$col,shown,drop=TRUE])
        if(length(shown)==1)
          names(inter)<-shown
        plotly_shap_scatter_plot(explainer$X_cats[dimnames(A)[[1]],shown,drop=FALSE],inter,
                                 source=src,na_fill=explainer$na_fill,
                                 model_output=explainer$model_output) %>%
          plotly::layout(title=paste("SHAP interaction values of",input$col))
      } else {
        plotly_importances_plot(explainer$get_interactions_df(input$col,topx=input$depth,
                                                              pos_label=pl),
                                descriptions=unlist(explainer$descriptions),source=src,
                                title=paste("Mean absolute SHAP interaction with",input$col))
      }
    })
    shiny::reactive({
      ed<-if(drawn()) plot_click(src,session)
      sel<-if(is.null(ed)) list(feature=NULL,index=NULL) else parse_click(ed$customdata)
      c(list(col=input$col),sel)
    })
  })
  return(result)
}

##########################################################################################
# MOD INTERACTION DEPENDENCE UI
##########################################################################################
#' @describeIn mod_shap UI: SHAP interaction dependence plot
#' @export
mod_interaction_dependence_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  cols<-explainer$columns_ranked_by_shap()
  second<-feature_select(ns("interact_col"),explainer,"Interaction with:",
                         selected=cols[min(2,length(cols))])
  result<-shiny::tagList(two_columns(NULL,feature_select(ns("col"),explainer),NULL,second),
                         plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD INTERACTION DEPENDENCE SERVER
##########################################################################################
#' @describeIn mod_shap server
#' @param selection optional reactive() of `list(col =, feature =, index =)` from
#'   [mod_interaction_summary_server()]
#' @export
mod_interaction_dependence_server<-function(id,explainer,pos_label=NULL,selection=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    if(!is.null(selection)) {
      shiny::observeEvent(selection(),{
        sel<-selection()
        if(!is.null(sel$col))
          shiny::updateSelectInput(session,"col",selected=sel$col)
        if(!is.null(sel$feature)&&!identical(sel$feature,sel$col))
          shiny::updateSelectInput(session,"interact_col",selected=sel$feature)
      })
    }
    output$plot<-render_figure({
      shiny::req(input$col,input$interact_col)
      highlight<-if(!is.null(selection)) tryCatch(selection()$index,error=function(e) NULL)
      explainer$plot_interaction_dependence(input$col,input$interact_col,highlight_index=highlight,
                                            pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}
