# Composite (tab-level) Shiny modules
#
# Each composite owns whatever cross-cutting reactive state its child
# modules need (a shared `index`, `cutoff`, or `highlight` reactiveVal/reactive)
# - replacing Python's `IndexConnector`/`CutoffConnector`/`HighlightConnector`
# broadcast-callback classes with plain Shiny reactives passed as arguments.
# `pos_label` is the one piece of state shared across an entire dashboard
# (not just one tab), so it is passed in from [run_app()] instead
# of being owned locally.
#
# Every tab takes the options of run_app() through `...` (see get_tab_options()), and every
# tab server returns a reactive of its selections, which the Download menu turns into the
# HTML report of the tab (see build_tab_report()).

##########################################################################################
# MOD PREDICTION SUMMARY UI
##########################################################################################
#' @title Build the prediction UI
#' @description Builds the UI of the prediction of one row that fits the explainer: classifier or
#'   regression.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return a shiny tag list
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' ui <- rexplainerdashboard:::mod_prediction_summary_ui(
#'   id = "prediction",
#'   explainer = explainer
#' )
mod_prediction_summary_ui <- function(id, explainer) {
  if (inherits(explainer, "ClassifierExplainer")) {
    return(mod_classifier_prediction_summary_ui(id))
  }
  result <- mod_regression_prediction_summary_ui(id)
  return(result)
}
##########################################################################################
# MOD PREDICTION SUMMARY SERVER
##########################################################################################
#' @title Run the prediction server
#' @description Runs the prediction of one row with the module that fits the explainer.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param index reactive of a row name; or give `X_row`
#' @param X_row reactive of a data frame with one row of encoded features
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @return nothing useful; the module fills `output$hero` and `output$table`
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' args <- list(
#'   explainer = explainer,
#'   index = shiny::reactive(explainer$get_index(idx = 3))
#' )
#' shiny::testServer(
#'   app = rexplainerdashboard:::mod_prediction_summary_server,
#'   args = args,
#'   expr = {
#'     # the table, as HTML
#'     html <- output$table
#'   }
#' )
mod_prediction_summary_server <- function(id, explainer, index = NULL, X_row = NULL, pos_label = NULL) {
  if (inherits(explainer, "ClassifierExplainer")) {
    return(mod_classifier_prediction_summary_server(id, explainer,
      index = index, X_row = X_row,
      pos_label = pos_label
    ))
  }
  result <- mod_regression_prediction_summary_server(id, explainer, index = index, X_row = X_row)
  return(result)
}

##########################################################################################
# MOD TAB IMPORTANCES UI
##########################################################################################
#' @title Build the importances tab UI
#' @description Builds the UI of the importances tab: the feature importances and, with
#'   descriptions, the table of feature descriptions.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param ... options of the tabs, see [run_app()]; this tab uses `no_permutations`
#' @return a shiny tag
#' @importFrom shiny NS
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' tab <- mod_tab_importances_ui(
#'   id = "importances",
#'   explainer = explainer,
#'   no_permutations = TRUE
#' )
#' ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
#' server <- function(input, output, session) {
#'   mod_tab_importances_server(id = "importances", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_tab_importances_ui <- function(id, explainer, ...) {
  ns <- shiny::NS(id)
  opts <- get_tab_options(...)
  importances <- build_panel_card("Feature importances",
    mod_importances_ui(ns("importances"), explainer,
      no_permutations = isTRUE(opts$no_permutations)
    ),
    note = "How much each feature moves the predictions"
  )
  if (length(explainer$descriptions) == 0) {
    return(importances)
  }
  descriptions <- build_panel_card(
    "Feature descriptions",
    mod_feature_descriptions_ui(ns("descriptions"))
  )
  result <- build_card_row(importances, descriptions, widths = c(7, 5))
  return(result)
}
##########################################################################################
# MOD TAB IMPORTANCES SERVER
##########################################################################################
#' @title Run the importances tab server
#' @description Runs the importances tab: the feature importances and the feature descriptions.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @param ... options of the tabs, see [run_app()]
#' @return reactive of the selections of the tab, for the report of the Download menu
#' @importFrom shiny moduleServer reactive
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_tab_importances_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(
#'       "importances-kind" = "shap",
#'       "importances-depth" = 5,
#'       "descriptions-sort" = "shap"
#'     )
#'     # the plot, as plotly JSON
#'     json <- output[["importances-plot"]]
#'   }
#' )
mod_tab_importances_server <- function(id, explainer, pos_label = NULL, ...) {
  get_tab_options(...)
  result <- shiny::moduleServer(id, function(input, output, session) {
    mod_importances_server("importances", explainer, pos_label = pos_label)
    if (length(explainer$descriptions) > 0) {
      mod_feature_descriptions_server("descriptions", explainer, pos_label = pos_label)
    }
    shiny::reactive(list(depth = input[["importances-depth"]], sort = input[["descriptions-sort"]]))
  })
  return(result)
}

##########################################################################################
# MOD TAB CLASSIFIER PERFORMANCE UI
##########################################################################################
#' @title Build the classifier performance tab UI
#' @description Builds the UI of the performance tab of a classifier: the cutoff, the metrics, the
#'   confusion matrix and the curves.
#' @param id module id
#' @param explainer a `ClassifierExplainer`
#' @param ... options of the tabs, see [run_app()]; this tab uses `cutoff`
#' @return a shiny tag list
#' @importFrom shiny NS tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' tab <- mod_tab_classifier_performance_ui(
#'   id = "performance",
#'   explainer = explainer,
#'   cutoff = 0.4
#' )
#' ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
#' server <- function(input, output, session) {
#'   mod_tab_classifier_performance_server(
#'     id = "performance",
#'     explainer = explainer
#'   )
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_tab_classifier_performance_ui <- function(id, explainer, ...) {
  ns <- shiny::NS(id)
  opts <- get_tab_options(...)
  calibration_note <- "Observed share positive per bin of predicted probability"
  lift_note <- "Share of the positives found when the highest predictions are taken first"
  cutoff_note <- "The dot is the cutoff"
  summary <- build_panel_card("Performance at the cutoff", mod_classifier_summary_ui(ns("summary")))
  cm <- build_panel_card("Confusion matrix", mod_confusion_matrix_ui(ns("cm"), explainer))
  roc <- build_panel_card("ROC curve", mod_roc_auc_ui(ns("roc")), note = cutoff_note)
  pr <- build_panel_card("Precision-recall curve", mod_pr_auc_ui(ns("pr")), note = cutoff_note)
  precision <- build_panel_card("Calibration", mod_precision_ui(ns("precision"), explainer),
    note = calibration_note
  )
  classification <- build_panel_card("Classification", mod_classification_ui(ns("classification")),
    note = "Observed classes below and above the cutoff"
  )
  lift <- build_panel_card("Lift curve", mod_lift_curve_ui(ns("lift")), note = lift_note)
  cumprec <- build_panel_card("Cumulative precision", mod_cumulative_precision_ui(ns("cumprec")),
    note = "Share positive among the highest predictions"
  )
  cutoff <- mod_cutoff_ui(ns("cutoff"), value = opts$cutoff, explainer = explainer)
  result <- shiny::tagList(
    build_control_bar(cutoff), build_card_row(summary, cm),
    build_card_row(roc, pr), build_card_row(precision, classification),
    build_card_row(lift, cumprec)
  )
  return(result)
}
##########################################################################################
# MOD TAB CLASSIFIER PERFORMANCE SERVER
##########################################################################################
#' @title Run the classifier performance tab server
#' @description Runs the performance tab of a classifier, with one cutoff for every view.
#' @param id module id
#' @param explainer a `ClassifierExplainer`
#' @param pos_label reactive of the positive class, or `NULL`
#' @param ... options of the tabs, see [run_app()]; this tab uses `show_metrics`
#' @return reactive of the selections of the tab, for the report of the Download menu
#' @importFrom shiny moduleServer reactive
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' args <- list(
#'   explainer = explainer, pos_label = shiny::reactive("Survived"),
#'   show_metrics = c("accuracy", "roc_auc")
#' )
#' shiny::testServer(
#'   app = mod_tab_classifier_performance_server,
#'   args = args,
#'   expr = {
#'     session$setInputs("cutoff-cutoff" = 0.4, "precision-bin_size" = 0.1)
#'     # the ROC curve, as plotly JSON
#'     json <- output[["roc-plot"]]
#'   }
#' )
mod_tab_classifier_performance_server <- function(id, explainer, pos_label = NULL, ...) {
  opts <- get_tab_options(...)
  result <- shiny::moduleServer(id, function(input, output, session) {
    cutoff <- mod_cutoff_server("cutoff", explainer, pos_label = pos_label)
    mod_classifier_summary_server("summary", explainer, cutoff, pos_label,
      show_metrics = opts$show_metrics
    )
    mod_confusion_matrix_server("cm", explainer, cutoff, pos_label)
    mod_precision_server("precision", explainer, cutoff, pos_label)
    mod_classification_server("classification", explainer, cutoff, pos_label)
    mod_roc_auc_server("roc", explainer, cutoff, pos_label)
    mod_pr_auc_server("pr", explainer, cutoff, pos_label)
    mod_lift_curve_server("lift", explainer, cutoff, pos_label)
    mod_cumulative_precision_server("cumprec", explainer, cutoff, pos_label)
    shiny::reactive(list(
      cutoff = cutoff(), percentage = input[["cm-percentage"]],
      normalize = input[["cm-normalize"]], all_classes = input[["cm-all_classes"]],
      binning = input[["precision-binning"]],
      bin_size = input[["precision-bin_size"]],
      quantiles = input[["precision-quantiles"]],
      multiclass = input[["precision-multiclass"]],
      lift_percentage = input[["lift-percentage"]], wizard = input[["lift-wizard"]],
      classification_percentage = input[["classification-percentage"]]
    ))
  })
  return(result)
}

##########################################################################################
# MOD TAB REGRESSION PERFORMANCE UI
##########################################################################################
#' @title Build the regression performance tab UI
#' @description Builds the UI of the performance tab of a regression model: the metrics, the
#'   predicted against observed values, the residuals and the values against a feature.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @param ... options of the tabs, see [run_app()]
#' @return a shiny tag list
#' @importFrom shiny NS tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' tab <- mod_tab_regression_performance_ui(
#'   id = "performance",
#'   explainer = explainer
#' )
#' ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
#' server <- function(input, output, session) {
#'   mod_tab_regression_performance_server(
#'     id = "performance",
#'     explainer = explainer
#'   )
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_tab_regression_performance_ui <- function(id, explainer, ...) {
  ns <- shiny::NS(id)
  get_tab_options(...)
  summary <- build_panel_card("Performance", mod_regression_summary_ui(ns("summary")))
  pva <- build_panel_card("Predicted against observed", mod_predicted_vs_actual_ui(ns("pva")))
  residuals <- build_panel_card("Residuals", mod_residuals_ui(ns("residuals")))
  vscol <- build_panel_card("Against one feature", mod_regression_vs_col_ui(ns("vscol"), explainer))
  result <- shiny::tagList(build_card_row(summary, pva), build_card_row(residuals, vscol))
  return(result)
}
##########################################################################################
# MOD TAB REGRESSION PERFORMANCE SERVER
##########################################################################################
#' @title Run the regression performance tab server
#' @description Runs the performance tab of a regression model.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @param pos_label not used; every tab server takes the same arguments
#' @param ... options of the tabs, see [run_app()]; this tab uses `show_metrics`
#' @return reactive of the selections of the tab, for the report of the Download menu
#' @importFrom shiny moduleServer reactive
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' shiny::testServer(
#'   app = mod_tab_regression_performance_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(
#'       "residuals-vs" = "actual",
#'       "residuals-kind" = "difference"
#'     )
#'     # the residuals plot, as plotly JSON
#'     json <- output[["residuals-plot"]]
#'   }
#' )
mod_tab_regression_performance_server <- function(id, explainer, pos_label = NULL, ...) {
  opts <- get_tab_options(...)
  result <- shiny::moduleServer(id, function(input, output, session) {
    mod_regression_summary_server("summary", explainer, show_metrics = opts$show_metrics)
    mod_predicted_vs_actual_server("pva", explainer)
    mod_residuals_server("residuals", explainer)
    mod_regression_vs_col_server("vscol", explainer)
    shiny::reactive(list(
      log_x = input[["pva-log_x"]], log_y = input[["pva-log_y"]],
      residuals_vs = input[["residuals-vs"]],
      residuals_kind = input[["residuals-kind"]], col = input[["vscol-col"]],
      display = input[["vscol-display"]], winsor = input[["vscol-winsor"]],
      cats_topx = input[["vscol-cats_topx"]],
      cats_sort = input[["vscol-cats_sort"]], points = input[["vscol-points"]]
    ))
  })
  return(result)
}

##########################################################################################
# MOD TAB PREDICTIONS UI
##########################################################################################
#' @title Build the predictions tab UI
#' @description Builds the UI of the predictions tab: a row, its prediction, the contributions and
#'   the partial dependence.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param ... options of the tabs, see [run_app()]; this tab uses `orientation`
#' @return a shiny tag list
#' @importFrom shiny NS tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' tab <- mod_tab_predictions_ui(
#'   id = "predictions",
#'   explainer = explainer,
#'   orientation = "vertical"
#' )
#' ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
#' server <- function(input, output, session) {
#'   mod_tab_predictions_server(id = "predictions", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_tab_predictions_ui <- function(id, explainer, ...) {
  ns <- shiny::NS(id)
  opts <- get_tab_options(...)
  contrib_note <- "How each feature moves this prediction away from the average"
  pdp_note <- "The prediction as one feature changes: gray other rows, orange this row"
  observation <- build_panel_card("Observation", mod_random_index_ui(ns("index"), explainer))
  prediction <- build_panel_card("Prediction", mod_prediction_summary_ui(ns("summary"), explainer))
  contributions <- build_panel_card("Contributions",
    mod_contributions_graph_ui(ns("contrib_graph"), explainer,
      orientation = opts$orientation
    ),
    note = contrib_note
  )
  pdp <- build_panel_card("Partial dependence", mod_pdp_ui(ns("pdp"), explainer), note = pdp_note)
  table <- build_panel_card("Contributions table", mod_contributions_table_ui(ns("contrib_table")))
  result <- shiny::tagList(
    build_card_row(observation, prediction), build_card_row(contributions, pdp),
    table
  )
  return(result)
}
##########################################################################################
# MOD TAB PREDICTIONS SERVER
##########################################################################################
#' @title Run the predictions tab server
#' @description Runs the predictions tab, with one chosen row for every view.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @param ... options of the tabs, see [run_app()]; this tab uses `feature_filters`
#' @return reactive of the selections of the tab, for the report of the Download menu
#' @importFrom shiny moduleServer reactive
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_tab_predictions_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(
#'       "index-index" = explainer$get_index(idx = 3),
#'       "contrib_graph-depth" = 4
#'     )
#'     # the contributions, as plotly JSON
#'     json <- output[["contrib_graph-plot"]]
#'   }
#' )
mod_tab_predictions_server <- function(id, explainer, pos_label = NULL, ...) {
  opts <- get_tab_options(...)
  result <- shiny::moduleServer(id, function(input, output, session) {
    index <- mod_random_index_server("index", explainer,
      pos_label = pos_label,
      feature_filters = opts$feature_filters
    )
    mod_prediction_summary_server("summary", explainer, index = index, pos_label = pos_label)
    mod_contributions_graph_server("contrib_graph", explainer, index = index, pos_label = pos_label)
    mod_pdp_server("pdp", explainer, index = index, pos_label = pos_label)
    mod_contributions_table_server("contrib_table", explainer, index = index, pos_label = pos_label)
    shiny::reactive(c(
      list(index = read_mark_row(input[["index-index"]])),
      read_contrib_state(input), read_pdp_state(input)
    ))
  })
  return(result)
}

##########################################################################################
# MOD TAB WHATIF UI
##########################################################################################
#' @title Build the what-if tab UI
#' @description Builds the UI of the what-if tab: a row to start from, the feature values to
#'   change, the prediction, the contributions and the partial dependence.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param ... options of the tabs, see [run_app()]; this tab uses `orientation` and the options of
#'   the inputs: `n_cols`, `input_features`, `hide_features`, `sort_features`, `fill_row_first`,
#'   `feature_input_ranges` and `round`
#' @return a shiny tag list
#' @importFrom shiny NS tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' tab <- mod_tab_whatif_ui(
#'   id = "whatif",
#'   explainer = explainer,
#'   hide_features = "Fare",
#'   n_cols = 2
#' )
#' ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
#' server <- function(input, output, session) {
#'   mod_tab_whatif_server(id = "whatif", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_tab_whatif_ui <- function(id, explainer, ...) {
  ns <- shiny::NS(id)
  opts <- get_tab_options(...)
  observation <- build_panel_card(
    "Start from an observation",
    mod_random_index_ui(ns("index"), explainer)
  )
  prediction <- build_panel_card("Prediction", mod_prediction_summary_ui(ns("summary"), explainer))
  inputs <- mod_feature_input_ui(ns("features"), explainer,
    n_cols = opts$n_cols,
    input_features = opts$input_features,
    hide_features = opts$hide_features, sort_features = opts$sort_features,
    fill_row_first = opts$fill_row_first,
    feature_input_ranges = opts$feature_input_ranges, round = opts$round
  )
  features <- build_panel_card("Feature values", inputs,
    note = "Change a value and the prediction and the plots follow"
  )
  contributions <- build_panel_card(
    "Contributions",
    mod_contributions_graph_ui(ns("contrib_graph"), explainer,
      orientation = opts$orientation
    )
  )
  pdp <- build_panel_card("Partial dependence", mod_pdp_ui(ns("pdp"), explainer))
  table <- build_panel_card("Contributions table", mod_contributions_table_ui(ns("contrib_table")))
  result <- shiny::tagList(
    build_card_row(observation, prediction), features,
    build_card_row(contributions, pdp), table
  )
  return(result)
}
##########################################################################################
# MOD TAB WHATIF SERVER
##########################################################################################
#' @title Run the what-if tab server
#' @description Runs the what-if tab: every view follows the edited feature values.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @param ... options of the tabs, see [run_app()]; this tab uses `feature_filters`
#' @return reactive of the selections of the tab, for the report of the Download menu
#' @importFrom shiny moduleServer reactive
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_tab_whatif_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(
#'       "features-feat_Age" = 30,
#'       "features-feat_PassengerClass" = 1,
#'       "features-feat_Fare" = 50,
#'       "features-feat_Sex" = "female",
#'       "features-feat_No_of_siblings_plus_spouses_on_board" = 0
#'     )
#'     # the prediction, as HTML
#'     html <- output[["summary-table"]]
#'   }
#' )
mod_tab_whatif_server <- function(id, explainer, pos_label = NULL, ...) {
  opts <- get_tab_options(...)
  result <- shiny::moduleServer(id, function(input, output, session) {
    index <- mod_random_index_server("index", explainer,
      pos_label = pos_label,
      feature_filters = opts$feature_filters
    )
    X_row <- mod_feature_input_server("features", explainer, load_from = index)
    mod_prediction_summary_server("summary", explainer, X_row = X_row, pos_label = pos_label)
    mod_contributions_graph_server("contrib_graph", explainer, X_row = X_row, pos_label = pos_label)
    mod_pdp_server("pdp", explainer, X_row = X_row, pos_label = pos_label)
    mod_contributions_table_server("contrib_table", explainer, X_row = X_row, pos_label = pos_label)
    shiny::reactive(c(
      list(
        index = read_mark_row(input[["index-index"]]),
        X_row = tryCatch(X_row(), error = function(e) NULL)
      ),
      read_contrib_state(input), read_pdp_state(input)
    ))
  })
  return(result)
}

##########################################################################################
# READ CONTRIB STATE
##########################################################################################
#' @title Read the selections of the contributions plot
#' @description Reads the number of features, the order and the bars of the contributions plot of
#'   a tab.
#' @param input `input` of the tab module
#' @return named list
#' @keywords internal
#' @examples
#' rexplainerdashboard:::read_contrib_state(
#'   input = list("contrib_graph-depth" = 5)
#' )
read_contrib_state <- function(input) {
  result <- list(
    depth = input[["contrib_graph-depth"]], sort = input[["contrib_graph-sort"]],
    orientation = input[["contrib_graph-orientation"]]
  )
  return(result)
}
##########################################################################################
# READ PDP STATE
##########################################################################################
#' @title Read the selections of the partial dependence plot
#' @description Reads the feature and the options of the partial dependence plot of a tab.
#' @param input `input` of the tab module
#' @return named list
#' @keywords internal
#' @examples
#' rexplainerdashboard:::read_pdp_state(
#'   input = list("pdp-col" = "Age", "pdp-sample" = 100)
#' )
read_pdp_state <- function(input) {
  result <- list(
    pdp_col = input[["pdp-col"]], sample = input[["pdp-sample"]],
    gridpoints = input[["pdp-gridpoints"]], n_ice = input[["pdp-n_ice"]],
    drop_na = input[["pdp-drop_na"]], pdp_sort = input[["pdp-cats_sort"]]
  )
  return(result)
}

##########################################################################################
# MOD TAB DEPENDENCE UI
##########################################################################################
#' @title Build the dependence tab UI
#' @description Builds the UI of the dependence tab: the SHAP summary and the SHAP dependence plot.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param ... options of the tabs, see [run_app()]
#' @return a shiny tag
#' @importFrom shiny NS
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' tab <- mod_tab_dependence_ui(id = "dependence", explainer = explainer)
#' ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
#' server <- function(input, output, session) {
#'   mod_tab_dependence_server(id = "dependence", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_tab_dependence_ui <- function(id, explainer, ...) {
  ns <- shiny::NS(id)
  get_tab_options(...)
  summary <- build_panel_card("SHAP summary", mod_shap_summary_ui(ns("summary"), explainer),
    note = "Click a feature (or a dot) to show it in the dependence plot"
  )
  dependence <- build_panel_card("SHAP dependence",
    mod_shap_dependence_ui(ns("dependence"), explainer),
    note = "The SHAP value of a feature against its value"
  )
  result <- build_card_row(summary, dependence)
  return(result)
}
##########################################################################################
# MOD TAB DEPENDENCE SERVER
##########################################################################################
#' @title Run the dependence tab server
#' @description Runs the dependence tab: a click in the SHAP summary shows that feature in the
#'   dependence plot.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @param ... options of the tabs, see [run_app()]
#' @return reactive of the selections of the tab, for the report of the Download menu
#' @importFrom shiny moduleServer reactive
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_tab_dependence_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(
#'       "summary-summary_type" = "detailed",
#'       "summary-depth" = 5,
#'       "dependence-col" = "Age",
#'       "dependence-color_col" = "Sex"
#'     )
#'     # the dependence plot, as plotly JSON
#'     json <- output[["dependence-plot"]]
#'   }
#' )
mod_tab_dependence_server <- function(id, explainer, pos_label = NULL, ...) {
  get_tab_options(...)
  result <- shiny::moduleServer(id, function(input, output, session) {
    click <- mod_shap_summary_server("summary", explainer, pos_label = pos_label)
    mod_shap_dependence_server("dependence", explainer, pos_label = pos_label, click = click)
    shiny::reactive(c(
      read_summary_state(input),
      list(col = input[["dependence-col"]], color_col = input[["dependence-color_col"]]),
      read_dependence_state(input)
    ))
  })
  return(result)
}

##########################################################################################
# READ SUMMARY STATE
##########################################################################################
#' @title Read the selections of a summary plot
#' @description Reads the summary type, the number of features and the marked row of the SHAP or
#'   interaction summary of a tab.
#' @param input `input` of the tab module
#' @return named list
#' @keywords internal
#' @examples
#' rexplainerdashboard:::read_summary_state(
#'   input = list("summary-summary_type" = "detailed")
#' )
read_summary_state <- function(input) {
  result <- list(
    summary_type = input[["summary-summary_type"]], depth = input[["summary-depth"]],
    summary_index = read_mark_row(input[["summary-index"]])
  )
  return(result)
}
##########################################################################################
# READ DEPENDENCE STATE
##########################################################################################
#' @title Read the selections of a dependence plot
#' @description Reads the marked row, the outliers and the categories of the SHAP or interaction
#'   dependence plot of a tab.
#' @param input `input` of the tab module
#' @return named list
#' @keywords internal
#' @examples
#' rexplainerdashboard:::read_dependence_state(
#'   input = list("dependence-remove_outliers" = TRUE)
#' )
read_dependence_state <- function(input) {
  result <- list(
    index = read_mark_row(input[["dependence-index"]]),
    remove_outliers = input[["dependence-remove_outliers"]],
    cats_topx = input[["dependence-cats_topx"]], cats_sort = input[["dependence-cats_sort"]]
  )
  return(result)
}

##########################################################################################
# MOD TAB INTERACTIONS UI
##########################################################################################
#' @title Build the interactions tab UI
#' @description Builds the UI of the interactions tab: the SHAP interaction summary and the
#'   interaction dependence plots.
#' @param id module id
#' @param explainer an explainer of an xgboost, ranger or randomForest model, or with interaction
#'   values from `set_shap_interaction_values()`
#' @param ... options of the tabs, see [run_app()]
#' @return a shiny tag
#' @importFrom shiny NS
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' tab <- mod_tab_interactions_ui(id = "interactions", explainer = explainer)
#' ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
#' server <- function(input, output, session) {
#'   mod_tab_interactions_server(id = "interactions", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_tab_interactions_ui <- function(id, explainer, ...) {
  ns <- shiny::NS(id)
  get_tab_options(...)
  note <- "The part of each SHAP value that a feature has together with another feature"
  summary <- build_panel_card("Interaction summary",
    mod_interaction_summary_ui(ns("summary"), explainer),
    note = note
  )
  dependence <- build_panel_card("Interaction dependence",
    mod_interaction_dependence_ui(ns("dependence"), explainer),
    note = "Click a feature in the summary to show the pair"
  )
  result <- build_card_row(summary, dependence)
  return(result)
}
##########################################################################################
# MOD TAB INTERACTIONS SERVER
##########################################################################################
#' @title Run the interactions tab server
#' @description Runs the interactions tab: a click in the summary shows that pair of features in
#'   the dependence plots.
#' @param id module id
#' @param explainer an explainer of an xgboost, ranger or randomForest model, or with interaction
#'   values from `set_shap_interaction_values()`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @param ... options of the tabs, see [run_app()]
#' @return reactive of the selections of the tab, for the report of the Download menu
#' @importFrom shiny moduleServer reactive
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' shiny::testServer(
#'   app = mod_tab_interactions_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(
#'       "summary-col" = "Sex",
#'       "summary-summary_type" = "aggregate",
#'       "summary-depth" = 4,
#'       "dependence-col" = "Sex",
#'       "dependence-interact_col" = "Age"
#'     )
#'     # the dependence plot, as plotly JSON
#'     json <- output[["dependence-plot"]]
#'   }
#' )
mod_tab_interactions_server <- function(id, explainer, pos_label = NULL, ...) {
  get_tab_options(...)
  result <- shiny::moduleServer(id, function(input, output, session) {
    selection <- mod_interaction_summary_server("summary", explainer, pos_label = pos_label)
    mod_interaction_dependence_server("dependence", explainer,
      pos_label = pos_label,
      selection = selection
    )
    shiny::reactive(c(
      read_summary_state(input),
      list(
        summary_col = input[["summary-col"]], col = input[["dependence-col"]],
        interact_col = input[["dependence-interact_col"]]
      ),
      read_dependence_state(input)
    ))
  })
  return(result)
}

##########################################################################################
# MOD TAB TREES UI
##########################################################################################
#' @title Build the trees tab UI
#' @description Builds the UI of the trees tab: a row, the predictions of the individual trees, the
#'   decision path and the tree diagram.
#' @param id module id
#' @param explainer an explainer of a tree model
#' @param ... options of the tabs, see [run_app()]
#' @return a shiny tag list
#' @importFrom shiny NS tagList
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' tab <- mod_tab_trees_ui(id = "trees", explainer = explainer)
#' ui <- bslib::page_fluid(theme = get_dashboard_theme(), tab)
#' server <- function(input, output, session) {
#'   mod_tab_trees_server(id = "trees", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_tab_trees_ui <- function(id, explainer, ...) {
  ns <- shiny::NS(id)
  get_tab_options(...)
  observation <- build_panel_card("Observation", mod_random_index_ui(ns("index"), explainer))
  trees <- build_panel_card("Predictions of the individual trees",
    mod_tree_predictions_ui(ns("trees")),
    note = "Click a bar to show that tree"
  )
  path <- build_panel_card("Decision path", mod_decisionpath_table_ui(ns("path_table")))
  diagram <- build_panel_card("Tree diagram", mod_decisionpath_graph_ui(ns("path_graph")),
    note = "The path of this observation in orange"
  )
  result <- shiny::tagList(
    build_card_row(observation, trees, widths = c(4, 8)),
    build_card_row(path, diagram)
  )
  return(result)
}
##########################################################################################
# MOD TAB TREES SERVER
##########################################################################################
#' @title Run the trees tab server
#' @description Runs the trees tab: a click on the bar of a tree shows its decision path and its
#'   diagram.
#' @param id module id
#' @param explainer an explainer of a tree model; other explainers get an empty tab
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @param ... options of the tabs, see [run_app()]; this tab uses `feature_filters`
#' @return reactive of the selections of the tab, for the report of the Download menu
#' @importFrom shiny moduleServer reactive
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' shiny::testServer(
#'   app = mod_tab_trees_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs("index-index" = explainer$get_index(idx = 3))
#'     # the decision path, as HTML
#'     html <- output[["path_table-table"]]
#'   }
#' )
mod_tab_trees_server <- function(id, explainer, pos_label = NULL, ...) {
  opts <- get_tab_options(...)
  result <- shiny::moduleServer(id, function(input, output, session) {
    if (!isTRUE(explainer$is_tree_explainer)) {
      return(shiny::reactive(list()))
    }
    index <- mod_random_index_server("index", explainer,
      pos_label = pos_label,
      feature_filters = opts$feature_filters
    )
    highlight <- mod_tree_predictions_server("trees", explainer, index = index, pos_label = pos_label)
    mod_decisionpath_table_server("path_table", explainer,
      index = index, tree_idx = highlight,
      pos_label = pos_label
    )
    mod_decisionpath_graph_server("path_graph", explainer,
      index = index, tree_idx = highlight,
      pos_label = pos_label
    )
    shiny::reactive(list(index = read_mark_row(input[["index-index"]]), tree = highlight()))
  })
  return(result)
}

##########################################################################################
# MOD TAB OVERVIEW UI
##########################################################################################
#' @title Build the overview page UI
#' @description Builds the UI of the page with the main views: performance, the SHAP summary and
#'   dependence, and one prediction.
#' @details This is the page of `run_app(simple=TRUE)`.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param ... options of the tabs, see [run_app()]; this page uses `cutoff` and `orientation`
#' @return a shiny tag list
#' @importFrom shiny NS tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' page <- mod_tab_overview_ui(id = "overview", explainer = explainer)
#' ui <- bslib::page_fluid(theme = get_dashboard_theme(), page)
#' server <- function(input, output, session) {
#'   mod_tab_overview_server(id = "overview", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_tab_overview_ui <- function(id, explainer, ...) {
  ns <- shiny::NS(id)
  opts <- get_tab_options(...)
  is_clf <- inherits(explainer, "ClassifierExplainer")
  performance <- NULL
  if (!is.null(explainer$y) && is_clf) {
    cm <- build_panel_card("Confusion matrix", mod_confusion_matrix_ui(ns("cm"), explainer))
    roc <- build_panel_card("ROC curve", mod_roc_auc_ui(ns("roc")))
    cutoff <- mod_cutoff_ui(ns("cutoff"), value = opts$cutoff, explainer = explainer)
    performance <- shiny::tagList(build_control_bar(cutoff), build_card_row(cm, roc))
  }
  if (!is.null(explainer$y) && !is_clf) {
    pva <- build_panel_card("Predicted against observed", mod_predicted_vs_actual_ui(ns("pva")))
    residuals <- build_panel_card("Residuals", mod_residuals_ui(ns("residuals")))
    performance <- build_card_row(pva, residuals)
  }
  observation <- shiny::tagList(
    mod_random_index_ui(ns("index"), explainer),
    mod_prediction_summary_ui(ns("prediction"), explainer)
  )
  summary <- build_panel_card("SHAP summary", mod_shap_summary_ui(ns("summary"), explainer),
    note = "Click a feature to show it in the dependence plot"
  )
  dependence <- build_panel_card(
    "SHAP dependence",
    mod_shap_dependence_ui(ns("dependence"), explainer)
  )
  contributions <- build_panel_card(
    "Contributions",
    mod_contributions_graph_ui(ns("contrib"), explainer,
      orientation = opts$orientation
    )
  )
  result <- shiny::tagList(
    performance, build_card_row(summary, dependence),
    build_card_row(build_panel_card("Observation", observation), contributions)
  )
  return(result)
}
##########################################################################################
# MOD TAB OVERVIEW SERVER
##########################################################################################
#' @title Run the overview page server
#' @description Runs the page with the main views of `run_app(simple=TRUE)`.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @param ... options of the tabs, see [run_app()]; this page uses `feature_filters`
#' @return reactive of the selections of the page, for the report of the Download menu
#' @importFrom shiny moduleServer reactive
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_tab_overview_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(
#'       "summary-summary_type" = "aggregate",
#'       "summary-depth" = 5,
#'       "index-index" = explainer$get_index(idx = 3),
#'       "contrib-depth" = 4
#'     )
#'     # the contributions, as plotly JSON
#'     json <- output[["contrib-plot"]]
#'   }
#' )
mod_tab_overview_server <- function(id, explainer, pos_label = NULL, ...) {
  opts <- get_tab_options(...)
  result <- shiny::moduleServer(id, function(input, output, session) {
    cutoff <- NULL
    if (!is.null(explainer$y)) {
      if (inherits(explainer, "ClassifierExplainer")) {
        cutoff <- mod_cutoff_server("cutoff", explainer, pos_label = pos_label)
        mod_confusion_matrix_server("cm", explainer, cutoff, pos_label)
        mod_roc_auc_server("roc", explainer, cutoff, pos_label)
      } else {
        mod_predicted_vs_actual_server("pva", explainer)
        mod_residuals_server("residuals", explainer)
      }
    }
    click <- mod_shap_summary_server("summary", explainer, pos_label = pos_label)
    mod_shap_dependence_server("dependence", explainer, pos_label = pos_label, click = click)
    index <- mod_random_index_server("index", explainer,
      pos_label = pos_label,
      feature_filters = opts$feature_filters
    )
    mod_prediction_summary_server("prediction", explainer, index = index, pos_label = pos_label)
    mod_contributions_graph_server("contrib", explainer, index = index, pos_label = pos_label)
    shiny::reactive(c(
      list(
        cutoff = read_reactive(cutoff), percentage = input[["cm-percentage"]],
        normalize = input[["cm-normalize"]], log_x = input[["pva-log_x"]],
        log_y = input[["pva-log_y"]], residuals_vs = input[["residuals-vs"]],
        residuals_kind = input[["residuals-kind"]]
      ),
      read_summary_state(input),
      list(col = input[["dependence-col"]], color_col = input[["dependence-color_col"]]),
      read_dependence_state(input),
      list(
        row = read_mark_row(input[["index-index"]]),
        depth_contrib = input[["contrib-depth"]], sort = input[["contrib-sort"]],
        orientation = input[["contrib-orientation"]]
      )
    ))
  })
  return(result)
}

##########################################################################################
# BUILD TWO COLUMNS
##########################################################################################
#' @title Build two columns
#' @description Builds a row of two half-width columns, each with an optional heading above it.
#' @param left_title heading of the left column; `NULL` for none
#' @param left content of the left column
#' @param right_title heading of the right column; `NULL` for none
#' @param right content of the right column
#' @param heading function that makes a heading
#' @return a `shiny::fluidRow()`
#' @importFrom shiny column fluidRow h5
#' @keywords internal
#' @examples
#' rexplainerdashboard:::build_two_columns(
#'   left_title = "Left", left = shiny::p("one"),
#'   right_title = NULL, right = shiny::p("two")
#' )
build_two_columns <- function(left_title, left, right_title, right, heading = shiny::h5) {
  left_col <- shiny::column(6, if (!is.null(left_title)) heading(left_title), left)
  right_col <- shiny::column(6, if (!is.null(right_title)) heading(right_title), right)
  result <- shiny::fluidRow(left_col, right_col)
  return(result)
}
