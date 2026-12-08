#' Composite (tab-level) Shiny modules
#'
#' Each composite owns whatever cross-cutting reactive state its child
#' modules need (a shared `index`, `cutoff`, or `highlight` reactiveVal/reactive)
#' - replacing Python's `IndexConnector`/`CutoffConnector`/`HighlightConnector`
#' broadcast-callback classes with plain Shiny reactives passed as arguments.
#' `pos_label` is the one piece of state shared across an entire dashboard
#' (not just one tab), so it is passed in from [ExplainerDashboard()] instead
#' of being owned locally.
#' @name composites
#' @param id module id
#' @param explainer a ClassifierExplainer or RegressionExplainer
#' @param pos_label reactive() of the positive class (classifiers), or NULL
#' @param ... ignored (lets every composite server take the same arguments)
NULL

##########################################################################################
# PREDICTION SUMMARY UI
##########################################################################################
# the prediction summary module that fits the explainer
prediction_summary_ui<-function(id,explainer) {
  if(inherits(explainer,"ClassifierExplainer"))
    return(mod_classifier_prediction_summary_ui(id))
  result<-mod_regression_prediction_summary_ui(id)
  return(result)
}
##########################################################################################
# PREDICTION SUMMARY SERVER
##########################################################################################
prediction_summary_server<-function(id,explainer,index=NULL,X_row=NULL,pos_label=NULL) {
  if(inherits(explainer,"ClassifierExplainer"))
    return(mod_classifier_prediction_summary_server(id,explainer,index=index,X_row=X_row,
                                                    pos_label=pos_label))
  result<-mod_regression_prediction_summary_server(id,explainer,index=index,X_row=X_row)
  return(result)
}

##########################################################################################
# COMPOSITE IMPORTANCES UI
##########################################################################################
#' @describeIn composites Feature Importances tab
#' @export
composite_importances_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  importances<-panel_card("Feature importances",mod_importances_ui(ns("importances"),explainer),
                          note="How much each feature moves the predictions")
  if(length(explainer$descriptions)==0)
    return(importances)
  descriptions<-panel_card("Feature descriptions",mod_feature_descriptions_ui(ns("descriptions")))
  result<-card_row(importances,descriptions,widths=c(7,5))
  return(result)
}
##########################################################################################
# COMPOSITE IMPORTANCES SERVER
##########################################################################################
#' @describeIn composites Feature Importances tab
#' @export
composite_importances_server<-function(id,explainer,pos_label=NULL,...) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    mod_importances_server("importances",explainer,pos_label=pos_label)
    if(length(explainer$descriptions)>0)
      mod_feature_descriptions_server("descriptions",explainer,pos_label=pos_label)
  })
  return(result)
}

##########################################################################################
# COMPOSITE CLASSIFIER STATS UI
##########################################################################################
#' @describeIn composites Classification performance tab
#' @export
composite_classifier_stats_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  calibration_note<-"Observed share positive per bin of predicted probability"
  lift_note<-"Share of the positives found when the highest predictions are taken first"
  result<-shiny::tagList(control_bar(mod_cutoff_ui(ns("cutoff"))),
                         card_row(panel_card("Performance at the cutoff",
                                             mod_classifier_summary_ui(ns("summary"))),
                                  panel_card("Confusion matrix",
                                             mod_confusion_matrix_ui(ns("cm"),explainer))),
                         card_row(panel_card("ROC curve",mod_roc_auc_ui(ns("roc")),
                                             note="The dot is the cutoff"),
                                  panel_card("Precision-recall curve",mod_pr_auc_ui(ns("pr")),
                                             note="The dot is the cutoff")),
                         card_row(panel_card("Calibration",mod_precision_ui(ns("precision")),
                                             note=calibration_note),
                                  panel_card("Classification",
                                             mod_classification_ui(ns("classification")),
                                             note="Observed classes below and above the cutoff")),
                         card_row(panel_card("Lift curve",mod_lift_curve_ui(ns("lift")),
                                             note=lift_note),
                                  panel_card("Cumulative precision",
                                             mod_cumulative_precision_ui(ns("cumprec")),
                                             note="Share positive among the highest predictions")))
  return(result)
}
##########################################################################################
# COMPOSITE CLASSIFIER STATS SERVER
##########################################################################################
#' @describeIn composites Classification performance tab
#' @export
composite_classifier_stats_server<-function(id,explainer,pos_label=NULL,...) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    cutoff<-mod_cutoff_server("cutoff")
    mod_classifier_summary_server("summary",explainer,cutoff,pos_label)
    mod_confusion_matrix_server("cm",explainer,cutoff,pos_label)
    mod_precision_server("precision",explainer,cutoff,pos_label)
    mod_classification_server("classification",explainer,cutoff,pos_label)
    mod_roc_auc_server("roc",explainer,cutoff,pos_label)
    mod_pr_auc_server("pr",explainer,cutoff,pos_label)
    mod_lift_curve_server("lift",explainer,cutoff,pos_label)
    mod_cumulative_precision_server("cumprec",explainer,cutoff,pos_label)
  })
  return(result)
}

##########################################################################################
# COMPOSITE REGRESSION STATS UI
##########################################################################################
#' @describeIn composites Regression performance tab
#' @export
composite_regression_stats_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  result<-shiny::tagList(card_row(panel_card("Performance",
                                             mod_regression_summary_ui(ns("summary"))),
                                  panel_card("Predicted against observed",
                                             mod_predicted_vs_actual_ui(ns("pva")))),
                         card_row(panel_card("Residuals",mod_residuals_ui(ns("residuals"))),
                                  panel_card("Against one feature",
                                             mod_regression_vs_col_ui(ns("vscol"),explainer))))
  return(result)
}
##########################################################################################
# COMPOSITE REGRESSION STATS SERVER
##########################################################################################
#' @describeIn composites Regression performance tab
#' @export
composite_regression_stats_server<-function(id,explainer,...) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    mod_regression_summary_server("summary",explainer)
    mod_predicted_vs_actual_server("pva",explainer)
    mod_residuals_server("residuals",explainer)
    mod_regression_vs_col_server("vscol",explainer)
  })
  return(result)
}

##########################################################################################
# COMPOSITE INDIVIDUAL PREDICTIONS UI
##########################################################################################
#' @describeIn composites Individual Predictions tab (index-driven)
#' @export
composite_individual_predictions_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  contrib_note<-"How each feature moves this prediction away from the average"
  pdp_note<-"The prediction as one feature changes: grey other rows, orange this row"
  result<-shiny::tagList(card_row(panel_card("Observation",
                                             mod_random_index_ui(ns("index"),explainer)),
                                  panel_card("Prediction",
                                             prediction_summary_ui(ns("summary"),explainer))),
                         card_row(panel_card("Contributions",
                                             mod_contributions_graph_ui(ns("contrib_graph"),
                                                                        explainer),
                                             note=contrib_note),
                                  panel_card("Partial dependence",mod_pdp_ui(ns("pdp"),explainer),
                                             note=pdp_note)),
                         panel_card("Contributions table",
                                    mod_contributions_table_ui(ns("contrib_table"))))
  return(result)
}
##########################################################################################
# COMPOSITE INDIVIDUAL PREDICTIONS SERVER
##########################################################################################
#' @describeIn composites Individual Predictions tab (index-driven)
#' @export
composite_individual_predictions_server<-function(id,explainer,pos_label=NULL,...) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    index<-mod_random_index_server("index",explainer)
    prediction_summary_server("summary",explainer,index=index,pos_label=pos_label)
    mod_contributions_graph_server("contrib_graph",explainer,index=index,pos_label=pos_label)
    mod_pdp_server("pdp",explainer,index=index,pos_label=pos_label)
    mod_contributions_table_server("contrib_table",explainer,index=index,pos_label=pos_label)
  })
  return(result)
}

##########################################################################################
# COMPOSITE WHATIF UI
##########################################################################################
#' @describeIn composites What-if tab (manual-feature-input driven)
#' @export
composite_whatif_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  result<-shiny::tagList(card_row(panel_card("Start from an observation",
                                             mod_random_index_ui(ns("index"),explainer)),
                                  panel_card("Prediction",
                                             prediction_summary_ui(ns("summary"),explainer))),
                         panel_card("Feature values",mod_feature_input_ui(ns("features"),explainer),
                                    note="Change a value and the prediction and the plots follow"),
                         card_row(panel_card("Contributions",
                                             mod_contributions_graph_ui(ns("contrib_graph"),
                                                                        explainer)),
                                  panel_card("Partial dependence",mod_pdp_ui(ns("pdp"),explainer))),
                         panel_card("Contributions table",
                                    mod_contributions_table_ui(ns("contrib_table"))))
  return(result)
}
##########################################################################################
# COMPOSITE WHATIF SERVER
##########################################################################################
#' @describeIn composites What-if tab (manual-feature-input driven)
#' @export
composite_whatif_server<-function(id,explainer,pos_label=NULL,...) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    index<-mod_random_index_server("index",explainer)
    X_row<-mod_feature_input_server("features",explainer,load_from=index)
    prediction_summary_server("summary",explainer,X_row=X_row,pos_label=pos_label)
    mod_contributions_graph_server("contrib_graph",explainer,X_row=X_row,pos_label=pos_label)
    mod_pdp_server("pdp",explainer,X_row=X_row,pos_label=pos_label)
    mod_contributions_table_server("contrib_table",explainer,X_row=X_row,pos_label=pos_label)
  })
  return(result)
}

##########################################################################################
# COMPOSITE SHAP DEPENDENCE UI
##########################################################################################
#' @describeIn composites SHAP Feature Dependence tab (click-linked summary+dependence)
#' @export
composite_shap_dependence_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  result<-card_row(panel_card("SHAP summary",mod_shap_summary_ui(ns("summary"),explainer),
                              note="Click a feature (or a dot) to show it on the right"),
                   panel_card("SHAP dependence",mod_shap_dependence_ui(ns("dependence"),explainer),
                              note="The SHAP value of a feature against its value"))
  return(result)
}
##########################################################################################
# COMPOSITE SHAP DEPENDENCE SERVER
##########################################################################################
#' @describeIn composites SHAP Feature Dependence tab (click-linked summary+dependence)
#' @export
composite_shap_dependence_server<-function(id,explainer,pos_label=NULL,...) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    click<-mod_shap_summary_server("summary",explainer,pos_label=pos_label)
    mod_shap_dependence_server("dependence",explainer,pos_label=pos_label,click=click)
  })
  return(result)
}

##########################################################################################
# COMPOSITE INTERACTIONS UI
##########################################################################################
#' @describeIn composites SHAP Feature Interactions tab (xgboost, ranger and
#'   randomForest models; click a bar or dot to show that pair)
#' @export
composite_interactions_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  note<-"The part of each SHAP value that a feature has together with another feature"
  result<-card_row(panel_card("Interaction summary",
                              mod_interaction_summary_ui(ns("summary"),explainer),note=note),
                   panel_card("Interaction dependence",
                              mod_interaction_dependence_ui(ns("dependence"),explainer),
                              note="Click a feature on the left to show the pair"))
  return(result)
}
##########################################################################################
# COMPOSITE INTERACTIONS SERVER
##########################################################################################
#' @describeIn composites SHAP Feature Interactions tab
#' @export
composite_interactions_server<-function(id,explainer,pos_label=NULL,...) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    selection<-mod_interaction_summary_server("summary",explainer,pos_label=pos_label)
    mod_interaction_dependence_server("dependence",explainer,pos_label=pos_label,
                                      selection=selection)
  })
  return(result)
}

##########################################################################################
# COMPOSITE DECISION TREES UI
##########################################################################################
#' @describeIn composites Decision Trees tab (tree-ensemble models only)
#' @export
composite_decision_trees_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  result<-shiny::tagList(card_row(panel_card("Observation",
                                             mod_random_index_ui(ns("index"),explainer)),
                                  panel_card("Predictions of the individual trees",
                                             mod_tree_predictions_ui(ns("trees")),
                                             note="Click a bar to show that tree"),widths=c(4,8)),
                         card_row(panel_card("Decision path",
                                             mod_decisionpath_table_ui(ns("path_table"))),
                                  panel_card("Tree diagram",
                                             mod_decisionpath_graph_ui(ns("path_graph")),
                                             note="The path of this observation in orange")))
  return(result)
}
##########################################################################################
# COMPOSITE DECISION TREES SERVER
##########################################################################################
#' @describeIn composites Decision Trees tab (tree-ensemble models only)
#' @export
composite_decision_trees_server<-function(id,explainer,pos_label=NULL,...) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    if(!isTRUE(explainer$is_tree_explainer))
      return(invisible(NULL))
    index<-mod_random_index_server("index",explainer)
    highlight<-mod_tree_predictions_server("trees",explainer,index=index,pos_label=pos_label)
    mod_decisionpath_table_server("path_table",explainer,index=index,tree_idx=highlight,
                                  pos_label=pos_label)
    mod_decisionpath_graph_server("path_graph",explainer,index=index,tree_idx=highlight,
                                  pos_label=pos_label)
  })
  return(result)
}

##########################################################################################
# COMPOSITE SIMPLE UI
##########################################################################################
#' @describeIn composites Single page with the main views (`ExplainerDashboard(simple = TRUE)`):
#'   importances, model performance, SHAP summary and dependence, one prediction
#' @export
composite_simple_ui<-function(id,explainer) {
  ns<-shiny::NS(id)
  is_clf<-inherits(explainer,"ClassifierExplainer")
  performance<-NULL
  if(!is.null(explainer$y)&&is_clf) {
    performance<-shiny::tagList(control_bar(mod_cutoff_ui(ns("cutoff"))),
                                card_row(panel_card("Confusion matrix",
                                                    mod_confusion_matrix_ui(ns("cm"),explainer)),
                                         panel_card("ROC curve",mod_roc_auc_ui(ns("roc")))))
  }
  if(!is.null(explainer$y)&&!is_clf) {
    performance<-card_row(panel_card("Predicted against observed",
                                     mod_predicted_vs_actual_ui(ns("pva"))),
                          panel_card("Residuals",mod_residuals_ui(ns("residuals"))))
  }
  observation<-shiny::tagList(mod_random_index_ui(ns("index"),explainer),
                              prediction_summary_ui(ns("prediction"),explainer))
  result<-shiny::tagList(performance,
                         card_row(panel_card("SHAP summary",
                                             mod_shap_summary_ui(ns("summary"),explainer),
                                             note="Click a feature to show it on the right"),
                                  panel_card("SHAP dependence",
                                             mod_shap_dependence_ui(ns("dependence"),explainer))),
                         card_row(panel_card("Observation",observation),
                                  panel_card("Contributions",
                                             mod_contributions_graph_ui(ns("contrib"),explainer))))
  return(result)
}
##########################################################################################
# COMPOSITE SIMPLE SERVER
##########################################################################################
#' @describeIn composites Single page with the main views
#' @export
composite_simple_server<-function(id,explainer,pos_label=NULL,...) {
  result<-shiny::moduleServer(id,function(input,output,session) {
    if(!is.null(explainer$y)) {
      if(inherits(explainer,"ClassifierExplainer")) {
        cutoff<-mod_cutoff_server("cutoff")
        mod_confusion_matrix_server("cm",explainer,cutoff,pos_label)
        mod_roc_auc_server("roc",explainer,cutoff,pos_label)
      } else {
        mod_predicted_vs_actual_server("pva",explainer)
        mod_residuals_server("residuals",explainer)
      }
    }
    click<-mod_shap_summary_server("summary",explainer,pos_label=pos_label)
    mod_shap_dependence_server("dependence",explainer,pos_label=pos_label,click=click)
    index<-mod_random_index_server("index",explainer)
    prediction_summary_server("prediction",explainer,index=index,pos_label=pos_label)
    mod_contributions_graph_server("contrib",explainer,index=index,pos_label=pos_label)
  })
  return(result)
}

##########################################################################################
# TWO COLUMNS
##########################################################################################
# a row of two half-width columns, each with an optional heading above its content
two_columns<-function(left_title,left,right_title,right,heading=shiny::h5) {
  left_col<-shiny::column(6,if(!is.null(left_title)) heading(left_title),left)
  right_col<-shiny::column(6,if(!is.null(right_title)) heading(right_title),right)
  result<-shiny::fluidRow(left_col,right_col)
  return(result)
}
