# Decision-tree Shiny modules (xgboost, lightgbm, ranger and randomForest models)

##########################################################################################
# MOD TREE PREDICTIONS UI
##########################################################################################
#' @title Build the tree predictions UI
#' @description Builds the UI of the bar chart of the predictions of the individual trees.
#' @param id module id
#' @return a shiny tag
#' @importFrom plotly plotlyOutput
#' @importFrom shiny NS
#' @export
#' @examplesIf requireNamespace("xgboost",quietly=TRUE)
#' explainer<-build_demo_explainer(type="classifier",model="xgboost")
#' ui<-bslib::page_fluid(mod_tree_predictions_ui(id="trees"))
#' server<-function(input,output,session) {
#'   index<-shiny::reactive(explainer$get_index(idx=3))
#'   mod_tree_predictions_server(id="trees",explainer=explainer,index=index)
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_tree_predictions_ui<-function(id) {
  result<-plotly::plotlyOutput(shiny::NS(id,"plot"))
  return(result)
}
##########################################################################################
# MOD TREE PREDICTIONS SERVER
##########################################################################################
#' @title Run the tree predictions server
#' @description Runs the bar chart of the prediction of every tree for one row; a click on a bar
#'   picks that tree.
#' @param id module id
#' @param explainer an explainer of a tree model
#' @param index reactive of a row name
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @return reactive of the picked tree, from 1
#' @importFrom shiny moduleServer observeEvent reactiveVal req
#' @export
#' @examplesIf requireNamespace("xgboost",quietly=TRUE)
#' explainer<-build_demo_explainer(type="classifier",model="xgboost")
#' args<-list(explainer=explainer,index=shiny::reactive(explainer$get_index(idx=3)))
#' shiny::testServer(app=mod_tree_predictions_server,args=args,expr={
#'   # the plot, as plotly JSON
#'   json<-output$plot
#'   session$returned()
#' })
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
      final_pred<-if(is_clf) explainer$get_pred_probas(pl)[idx] else explainer$preds[idx]
      plot_tree_predictions(tdf,final_prediction=final_pred,highlight_tree=highlight(),source=src)
    })
    shiny::observeEvent(if(drawn()) get_plot_click(src,session),{
      ed<-get_plot_click(src,session)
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
#' @title Build the decision path UI
#' @description Builds the UI of the decision path of one row in one tree: a table.
#' @param id module id
#' @return a shiny tag
#' @importFrom shiny NS tableOutput
#' @export
#' @examplesIf requireNamespace("xgboost",quietly=TRUE)
#' explainer<-build_demo_explainer(type="classifier",model="xgboost")
#' ui<-bslib::page_fluid(mod_decisionpath_table_ui(id="path"))
#' server<-function(input,output,session) {
#'   index<-shiny::reactive(explainer$get_index(idx=3))
#'   mod_decisionpath_table_server(id="path",explainer=explainer,index=index,
#'                                 tree_idx=shiny::reactive(1))
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_decisionpath_table_ui<-function(id) {
  result<-shiny::tableOutput(shiny::NS(id,"table"))
  return(result)
}
##########################################################################################
# MOD DECISIONPATH TABLE SERVER
##########################################################################################
#' @title Run the decision path server
#' @description Runs the table of the splits that one row meets in one tree.
#' @param id module id
#' @param explainer an explainer of a tree model
#' @param index reactive of a row name
#' @param tree_idx reactive of the tree, from 1
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @return nothing useful; the module fills `output$table`
#' @importFrom shiny moduleServer req
#' @export
#' @examplesIf requireNamespace("xgboost",quietly=TRUE)
#' explainer<-build_demo_explainer(type="classifier",model="xgboost")
#' args<-list(explainer=explainer,index=shiny::reactive(explainer$get_index(idx=3)),
#'            tree_idx=shiny::reactive(1))
#' shiny::testServer(app=mod_decisionpath_table_server,args=args,expr={
#'   # the table, as HTML
#'   html<-output$table
#' })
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
#' @title Build the tree diagram UI
#' @description Builds the UI of the diagram of one tree: an interactive network.
#' @details The diagram approximates the dtreeviz picture of the Python library.
#' @param id module id
#' @return a shiny tag
#' @importFrom shiny NS
#' @importFrom visNetwork visNetworkOutput
#' @export
#' @examplesIf requireNamespace("xgboost",quietly=TRUE)
#' explainer<-build_demo_explainer(type="classifier",model="xgboost")
#' ui<-bslib::page_fluid(mod_decisionpath_graph_ui(id="graph"))
#' server<-function(input,output,session) {
#'   index<-shiny::reactive(explainer$get_index(idx=3))
#'   mod_decisionpath_graph_server(id="graph",explainer=explainer,index=index,
#'                                 tree_idx=shiny::reactive(1))
#' }
#' if(interactive()) shiny::shinyApp(ui=ui,server=server)
mod_decisionpath_graph_ui<-function(id) {
  result<-visNetwork::visNetworkOutput(shiny::NS(id,"graph"),height="500px")
  return(result)
}
##########################################################################################
# MOD DECISIONPATH GRAPH SERVER
##########################################################################################
#' @title Run the tree diagram server
#' @description Runs the diagram of one tree, with the path of one row in orange.
#' @param id module id
#' @param explainer an explainer of a tree model
#' @param index reactive of a row name
#' @param tree_idx reactive of the tree, from 1
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @return nothing useful; the module fills `output$graph`
#' @importFrom plotly %>%
#' @importFrom shiny moduleServer req
#' @importFrom visNetwork renderVisNetwork visEdges visHierarchicalLayout visNetwork visOptions
#' @export
#' @examplesIf requireNamespace("xgboost",quietly=TRUE)
#' explainer<-build_demo_explainer(type="classifier",model="xgboost")
#' args<-list(explainer=explainer,index=shiny::reactive(explainer$get_index(idx=3)),
#'            tree_idx=shiny::reactive(1))
#' shiny::testServer(app=mod_decisionpath_graph_server,args=args,expr={
#'   # the diagram, as JSON
#'   json<-output$graph
#' })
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
