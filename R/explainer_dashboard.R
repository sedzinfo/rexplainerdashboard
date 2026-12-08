##########################################################################################
# EXPLAINER DASHBOARD
##########################################################################################
#' Build a full interactive Shiny dashboard for an explainer
#'
#' The R/Shiny equivalent of Python's `ExplainerDashboard(explainer, tabs=[...])`:
#' assembles a `navbarPage` of tabs (one per composite), with a single
#' positive-class dropdown shared across every tab (the R port's equivalent
#' of the Python library's `PosLabelConnector`). The dropdown's value is
#' passed to the explainer's methods, never stored in it, so several users
#' can open the same app at once.
#'
#' @param explainer a ClassifierExplainer/RegressionExplainer from [build_explainer()]
#' @param tabs character vector of tab identifiers to include, in order. One
#'   or more of `"importances"`, `"model_summary"`, `"contributions"`,
#'   `"whatif"`, `"shap_dependence"`, `"interactions"`, `"decision_trees"`.
#'   Defaults to all tabs applicable to the explainer: `"model_summary"` needs
#'   `y`, `"interactions"` an xgboost, ranger or randomForest model and
#'   `"decision_trees"` a tree ensemble.
#' @param title dashboard title shown in the navbar
#' @param bootstrap a `bslib::bs_theme()` object; `NULL` for [dashboard_theme()]
#' @param simple one page with the main views instead of tabs (Python's `simple=True`)
#' @return a `shiny.appobj` - run it with `shiny::runApp()`, or just print/auto-print it
#' @export
ExplainerDashboard<-function(explainer,tabs=NULL,title="Model Explainer",bootstrap=NULL,
                             simple=FALSE) {
  is_clf<-inherits(explainer,"ClassifierExplainer")
  theme<-bootstrap%||%dashboard_theme()
  # the positive class, at the right end of the navbar
  right<-list(bslib::nav_spacer())
  if(is_clf)
    right<-c(right,list(bslib::nav_item(mod_pos_label_ui("pos_label",explainer))))

  if(isTRUE(simple)) {
    panel<-bslib::nav_panel("Overview",composite_simple_ui("simple",explainer))
    ui<-do.call(bslib::page_navbar,c(list(title=title,theme=theme,fillable=FALSE,panel),right))
    server<-function(input,output,session) {
      pos_label<-mod_pos_label_server("pos_label",explainer)
      composite_simple_server("simple",explainer,pos_label=pos_label)
    }
    return(shiny::shinyApp(ui,server))
  }

  tabs<-tabs%||%default_tabs(explainer)
  summary_ui<-if(is_clf) composite_classifier_stats_ui else composite_regression_stats_ui
  composite_ui<-list(importances=composite_importances_ui,model_summary=summary_ui,
                     contributions=composite_individual_predictions_ui,whatif=composite_whatif_ui,
                     shap_dependence=composite_shap_dependence_ui,
                     interactions=composite_interactions_ui,
                     decision_trees=composite_decision_trees_ui)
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
    for(tab_id in tabs)
      composite_server(tab_id,is_clf)(tab_id,explainer,pos_label=pos_label)
  }
  result<-shiny::shinyApp(ui,server)
  return(result)
}

##########################################################################################
# DEFAULT TABS
##########################################################################################
# the tabs a dashboard shows when `tabs` is not given
default_tabs<-function(explainer) {
  tabs<-"importances"
  if(!is.null(explainer$y))
    tabs<-c(tabs,"model_summary")
  tabs<-c(tabs,"contributions","whatif","shap_dependence")
  if(explainer$interactions_available())
    tabs<-c(tabs,"interactions")
  if(isTRUE(explainer$is_tree_explainer))
    tabs<-c(tabs,"decision_trees")
  return(tabs)
}

##########################################################################################
# COMPOSITE SERVER
##########################################################################################
# server function of a tab
composite_server<-function(tab_id,is_clf) {
  stats_server<-if(is_clf) composite_classifier_stats_server else composite_regression_stats_server
  result<-switch(tab_id,importances=composite_importances_server,model_summary=stats_server,
                 contributions=composite_individual_predictions_server,
                 whatif=composite_whatif_server,shap_dependence=composite_shap_dependence_server,
                 interactions=composite_interactions_server,
                 decision_trees=composite_decision_trees_server)
  return(result)
}
