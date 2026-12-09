##########################################################################################
# RUN APP
##########################################################################################
#' @title Run the explainer dashboard
#' @description Builds the Shiny app of the dashboard, which runs when printed: one tab per view
#'   and one class selector for every tab.
#' @details The R counterpart of `ExplainerDashboard(explainer, tabs=[...])` in Python. The class
#'   selector at the right of the navbar is passed to the methods of the explainer, never stored in
#'   it, so several users can open the same app at once.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer` from [build_explainer()]
#' @param tabs tabs to show, in order: "importances", "model_summary", "contributions", "whatif",
#'   "shap_dependence", "interactions" and "decision_trees"; `NULL` for the tabs that fit the
#'   explainer: "model_summary" needs `y`, "interactions" an xgboost, ranger or randomForest model,
#'   and "decision_trees" a tree model
#' @param title title in the navbar
#' @param bootstrap a `bslib::bs_theme()`; `NULL` for [get_dashboard_theme()]
#' @param simple one page with the main views instead of tabs, as `simple=True` in Python
#' @return a Shiny app object; printing it runs the app, as does `shiny::runApp()`
#' @importFrom bslib nav_item nav_panel nav_spacer page_navbar
#' @importFrom shiny shinyApp
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' app<-run_app(explainer=explainer,title="Titanic survival")
#' if(interactive()) app
run_app<-function(explainer,tabs=NULL,title="Model Explainer",bootstrap=NULL,simple=FALSE) {
  is_clf<-inherits(explainer,"ClassifierExplainer")
  theme<-bootstrap%||%get_dashboard_theme()
  # the positive class, at the right end of the navbar
  right<-list(bslib::nav_spacer())
  if(is_clf)
    right<-c(right,list(bslib::nav_item(mod_pos_label_ui("pos_label",explainer))))

  if(isTRUE(simple)) {
    panel<-bslib::nav_panel("Overview",mod_tab_overview_ui("simple",explainer))
    ui<-do.call(bslib::page_navbar,c(list(title=title,theme=theme,fillable=FALSE,panel),right))
    server<-function(input,output,session) {
      pos_label<-mod_pos_label_server("pos_label",explainer)
      mod_tab_overview_server("simple",explainer,pos_label=pos_label)
    }
    return(shiny::shinyApp(ui,server))
  }

  tabs<-tabs%||%get_default_tabs(explainer)
  summary_ui<-if(is_clf) mod_tab_classifier_performance_ui else mod_tab_regression_performance_ui
  composite_ui<-list(importances=mod_tab_importances_ui,model_summary=summary_ui,
                     contributions=mod_tab_predictions_ui,whatif=mod_tab_whatif_ui,
                     shap_dependence=mod_tab_dependence_ui,interactions=mod_tab_interactions_ui,
                     decision_trees=mod_tab_trees_ui)
  # short names, so the tabs and the class selector fit on one line of the navbar
  tab_titles<-c(importances="Importances",model_summary="Performance",contributions="Predictions",
                whatif="What if",shap_dependence="Dependence",interactions="Interactions",
                decision_trees="Trees")
  unknown<-setdiff(tabs,names(composite_ui))
  if(length(unknown)>0)
    stop("Unknown tab(s): ",paste(unknown,collapse=", "),call.=FALSE)
  if("model_summary"%in%tabs&&is.null(explainer$y))
    stop("The model_summary tab needs the observed outcome: build the explainer with y",call.=FALSE)

  panels<-lapply(tabs,
                 function(tab_id) bslib::nav_panel(tab_titles[[tab_id]],
                                                   composite_ui[[tab_id]](tab_id,explainer)))
  ui<-do.call(bslib::page_navbar,
              c(list(title=title,id="dashboard_tabs",theme=theme,fillable=FALSE),panels,right))
  server<-function(input,output,session) {
    pos_label<-mod_pos_label_server("pos_label",explainer)
    for (tab_id in tabs)
      get_tab_server(tab_id,is_clf)(tab_id,explainer,pos_label=pos_label)
  }
  result<-shiny::shinyApp(ui,server)
  return(result)
}

##########################################################################################
# GET DEFAULT TABS
##########################################################################################
#' @title Get the default tabs
#' @description Gets the tabs that fit an explainer, for when `tabs` is not given.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return character vector of tab ids
#' @keywords internal
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' rexplainerdashboard:::get_default_tabs(explainer=explainer)
get_default_tabs<-function(explainer) {
  tabs<-"importances"
  if(!is.null(explainer$y))
    tabs<-c(tabs,"model_summary")
  tabs<-c(tabs,"contributions","whatif","shap_dependence")
  if(explainer$check_interactions_available())
    tabs<-c(tabs,"interactions")
  if(isTRUE(explainer$is_tree_explainer))
    tabs<-c(tabs,"decision_trees")
  return(tabs)
}

##########################################################################################
# GET TAB SERVER
##########################################################################################
#' @title Get the server of a tab
#' @description Gets the module server function of one tab.
#' @param tab_id id of the tab, such as "importances"
#' @param is_clf `TRUE` for a classifier
#' @return module server function
#' @keywords internal
#' @examples
#' server<-rexplainerdashboard:::get_tab_server(tab_id="importances",is_clf=TRUE)
#' identical(server,mod_tab_importances_server)
get_tab_server<-function(tab_id,is_clf) {
  stats_server<-if(is_clf) {
    mod_tab_classifier_performance_server
  } else {
    mod_tab_regression_performance_server
  }
  result<-switch(tab_id,importances=mod_tab_importances_server,model_summary=stats_server,
                 contributions=mod_tab_predictions_server,whatif=mod_tab_whatif_server,
                 shap_dependence=mod_tab_dependence_server,interactions=mod_tab_interactions_server,
                 decision_trees=mod_tab_trees_server)
  return(result)
}
