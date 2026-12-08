#' Decision-tree Shiny modules (xgboost, lightgbm, ranger and randomForest models)
#' @name mod_decisiontree
#' @param id module id
#' @param explainer an explainer of a tree-ensemble model
#' @param index reactive() of a stored index
#' @param pos_label reactive() of the positive class (classifiers), or NULL
NULL

##########################################################################################
# MOD TREE PREDICTIONS UI
##########################################################################################
#' @describeIn mod_decisiontree UI: bar chart of every individual tree's
#' prediction for one observation, click a bar to highlight that tree
#' @export
mod_tree_predictions_ui<-function(id) {
  result<-plotly::plotlyOutput(shiny::NS(id,"plot"))
  return(result)
}
##########################################################################################
# MOD TREE PREDICTIONS SERVER
##########################################################################################
#' @describeIn mod_decisiontree server: returns a reactive highlighted tree index (1-based)
#' @export
mod_tree_predictions_server<-function(id,explainer,index,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    src<-session$ns("plot")
    highlight<-shiny::reactiveVal(1)
    shiny::observeEvent(index(),highlight(1))
    drawn<-shiny::reactiveVal(FALSE)
    output$plot<-render_figure({
      shiny::req(index())
      on.exit(drawn(TRUE),add=TRUE)
      pl<-read_reactive(pos_label)
      tdf<-get_tree_predictions(explainer,index=index(),pos_label=pl)
      idx<-explainer$get_idx(index())
      is_clf<-inherits(explainer,"ClassifierExplainer")
      final_pred<-if(is_clf) explainer$pred_probas(pl)[idx] else explainer$preds[idx]
      plotly_tree_predictions(tdf,final_prediction=final_pred,highlight_tree=highlight(),source=src)
    })
    shiny::observeEvent(if(drawn()) plot_click(src,session),{
      ed<-plot_click(src,session)
      tree<-suppressWarnings(as.integer(ed$customdata[1]))
      if(length(tree)==1&&!is.na(tree))
        highlight(tree)
    })
    highlight
  })
  return(result)
}

##########################################################################################
# MOD DECISIONPATH TABLE UI
##########################################################################################
#' @describeIn mod_decisiontree UI: decision-path table for one tree/observation
#' @export
mod_decisionpath_table_ui<-function(id) {
  result<-shiny::tableOutput(shiny::NS(id,"table"))
  return(result)
}
##########################################################################################
# MOD DECISIONPATH TABLE SERVER
##########################################################################################
#' @describeIn mod_decisiontree server
#' @param tree_idx reactive() of the (1-based) tree index to show
#' @export
mod_decisionpath_table_server<-function(id,explainer,index,tree_idx,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$table<-render_table({
      shiny::req(index(),tree_idx())
      get_decisionpath_summary_df(explainer,tree_idx=tree_idx(),index=index(),
                                  pos_label=read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD DECISIONPATH GRAPH UI
##########################################################################################
#' @describeIn mod_decisiontree UI: interactive tree diagram (visNetwork
#' approximation of Python's dtreeviz SVG - see package README)
#' @export
mod_decisionpath_graph_ui<-function(id) {
  result<-visNetwork::visNetworkOutput(shiny::NS(id,"graph"),height="500px")
  return(result)
}
##########################################################################################
# MOD DECISIONPATH GRAPH SERVER
##########################################################################################
#' @describeIn mod_decisiontree server
#' @export
mod_decisionpath_graph_server<-function(id,explainer,index,tree_idx,pos_label=NULL) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    output$graph<-visNetwork::renderVisNetwork({
      shiny::req(index(),tree_idx())
      net<-build_tree_network(explainer,tree_idx=tree_idx(),index=index(),
                              pos_label=read_reactive(pos_label))
      visNetwork::visNetwork(net$nodes,net$edges) %>%
        visNetwork::visEdges(arrows="to") %>%
        visNetwork::visHierarchicalLayout(direction="UD",sortMethod="directed") %>%
        visNetwork::visOptions(highlightNearest=TRUE)
    })
  })
  return(result)
}
