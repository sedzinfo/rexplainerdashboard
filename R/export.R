##########################################################################################
# SAVE DASHBOARD HTML
##########################################################################################
#' @title Save a dashboard as HTML
#' @description Saves the tabs of a dashboard as one HTML page of plotly figures and tables.
#' @details The R counterpart of `to_html()` and `save_html()` in Python, and the page that the
#'   Download menu of [run_app()] saves. Zoom and hover work; without a server there are no
#'   dropdowns or click links. Each tab is a section: the importances and the feature
#'   descriptions; the performance; the predictions of the rows of `index`; what if, for the first
#'   of them; the SHAP summary and the dependence of the `n_dependence` most important features;
#'   the interactions of the most important feature; the trees, for the first row of `index` and
#'   the first tree. A tab of your own from [build_tab()] gets an empty list as its selections.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param file path of the `.html` file to write
#' @param title title of the page
#' @param tabs tabs to save, as the `tabs` of [run_app()]; `NULL` for the tabs that fit the
#'   explainer
#' @param index row names whose predictions are shown; `NULL` for the rows with the lowest, the
#'   middle and the highest prediction
#' @param topx number of features in the importance, summary and contribution plots
#' @param n_dependence number of dependence plots, most important features first
#' @param cutoff probability cutoff of the classifier views
#' @param pos_label class to explain (classifiers); `NULL` for the explainer's own
#' @param selfcontained `TRUE`: one file with every script inside (about 4 MB, mostly plotly.js);
#'   `FALSE`: the scripts go to a folder `<file>_files` next to the file
#' @param ... options of the tabs, as in [run_app()], such as `show_metrics` or `no_permutations`
#' @return the path of the file, invisibly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' file <- tempfile(fileext = ".html")
#' save_dashboard_html(
#'   explainer = explainer, file = file, title = "Titanic survival",
#'   tabs = c("importances", "model_summary"), selfcontained = FALSE
#' )
#' file.exists(file)
save_dashboard_html <- function(explainer, file, title = "Model Explainer", tabs = NULL, index = NULL, topx = 10,
                                n_dependence = 4, cutoff = 0.5, pos_label = NULL, selfcontained = TRUE, ...) {
  options <- get_tab_options(cutoff = cutoff, ...)
  tabs <- get_dashboard_tabs(tabs, explainer)
  index <- index %||% get_report_rows(explainer, pos_label)
  states <- get_report_states(explainer,
    index = index, topx = topx, n_dependence = n_dependence,
    pos_label = pos_label
  )
  sections <- build_report_sections(tabs, states, explainer, pos_label = pos_label, options = options)
  write_report_html(sections, file,
    title = title, explainer = explainer, pos_label = pos_label,
    selfcontained = selfcontained
  )
  return(invisible(file))
}

##########################################################################################
# GET REPORT STATES
##########################################################################################
#' @title Get the selections of a saved report
#' @description Gets the selections of every built-in tab for [save_dashboard_html()]: the rows,
#'   the number of features and the dependence plots.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param index row names whose predictions are shown
#' @param topx number of features in the importance, summary and contribution plots
#' @param n_dependence number of dependence plots, most important features first
#' @param pos_label class (classifiers)
#' @return named list with the selections of each tab, by tab id
#' @importFrom utils head
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' index <- rexplainerdashboard:::get_report_rows(explainer = explainer)
#' str(rexplainerdashboard:::get_report_states(
#'   explainer = explainer,
#'   index = index
#' ))
get_report_states <- function(explainer, index, topx = 10, n_dependence = 4, pos_label = NULL) {
  cols <- utils::head(explainer$get_columns_ranked_by_shap(pos_label), n_dependence)
  row <- index[1]
  result <- list(
    importances = list(depth = topx), model_summary = list(),
    contributions = list(index = index, depth = topx), whatif = list(index = row, depth = topx),
    shap_dependence = list(summary_type = "detailed", depth = topx, col = cols),
    interactions = list(depth = topx), decision_trees = list(index = row),
    simple = list(row = row, depth = topx, depth_contrib = topx)
  )
  return(result)
}

##########################################################################################
# BUILD REPORT SECTIONS
##########################################################################################
#' @title Build the sections of the report
#' @description Builds one section of the HTML report for each tab that has a report function.
#' @param tabs tabs, from [get_dashboard_tabs()]
#' @param states named list of the selections of the tabs, by tab id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label class (classifiers)
#' @param options named list of the options of the tabs, from [get_tab_options()]
#' @param progress `TRUE` to move the progress bar of the dashboard after each tab
#' @return list of htmltools tags
#' @importFrom shiny incProgress
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' tabs <- rexplainerdashboard:::get_dashboard_tabs(
#'   tabs = "importances",
#'   explainer = explainer
#' )
#' sections <- rexplainerdashboard:::build_report_sections(
#'   tabs = tabs, states = list(),
#'   explainer = explainer
#' )
build_report_sections <- function(tabs, states, explainer, pos_label = NULL, options = list(),
                                  progress = FALSE) {
  result <- list()
  for (tab in Filter(function(tab) !is.null(tab$report), tabs)) {
    args <- list(explainer = explainer, state = states[[tab$id]] %||% list(), pos_label = pos_label)
    content <- call_tab_function(tab$report, args, options)
    result <- c(result, list(build_report_section(tab$heading %||% tab$title, content)))
    if (progress) {
      shiny::incProgress(1 / length(tabs))
    }
  }
  return(result)
}

##########################################################################################
# WRITE REPORT HTML
##########################################################################################
#' @title Write the report
#' @description Writes the HTML report: the title, the key facts of the model and the sections.
#' @param sections list of sections, from [build_report_sections()]
#' @param file path of the `.html` file to write
#' @param title title of the report
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label class (classifiers)
#' @param selfcontained `TRUE`: one file with every script inside; `FALSE`: the scripts go to a
#'   folder `<file>_files` next to the file
#' @return the path of the file, invisibly
#' @importFrom htmltools save_html tagList tags
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' sections <- list(rexplainerdashboard:::build_report_section(
#'   heading = "ROC",
#'   content = explainer$plot_roc_auc()
#' ))
#' file <- tempfile(fileext = ".html")
#' rexplainerdashboard:::write_report_html(
#'   sections = sections, file = file, title = "Titanic",
#'   explainer = explainer, selfcontained = FALSE
#' )
write_report_html <- function(sections, file, title, explainer, pos_label = NULL, selfcontained = TRUE) {
  viewport <- htmltools::tags$meta(name = "viewport", content = "width=device-width, initial-scale=1")
  head <- htmltools::tags$head(
    htmltools::tags$title(title), viewport,
    htmltools::tags$style(generate_report_css())
  )
  page <- htmltools::tagList(head, build_report_header(explainer, title, pos_label), sections)
  if (selfcontained) {
    write_selfcontained_html(page, file)
  } else {
    htmltools::save_html(page, file, libdir = paste0(sub("[.][^.]*$", "", basename(file)), "_files"))
  }
  return(invisible(file))
}

##########################################################################################
# BUILD REPORT IMPORTANCES
##########################################################################################
#' @title Build the importances of the report
#' @description Builds the importances tab of the HTML report: the SHAP and permutation
#'   importances and the feature descriptions.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param state selections of the tab: `depth`, and `sort` of the descriptions
#' @param pos_label class (classifiers)
#' @param ... options of the tabs, see [run_app()]; this tab uses `no_permutations`
#' @return named list of plotly figures and data frames, one card each
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' cards <- rexplainerdashboard:::build_report_importances(
#'   explainer = explainer,
#'   state = list(depth = 4)
#' )
#' names(cards)
build_report_importances <- function(explainer, state = list(), pos_label = NULL, ...) {
  opts <- get_tab_options(...)
  pl <- pos_label
  depth <- read_number(state$depth, 10)
  result <- list("SHAP importances" = explainer$plot_importances("shap", topx = depth, pos_label = pl))
  if (!is.null(explainer$y) && !isTRUE(opts$no_permutations)) {
    permutation <- explainer$plot_importances("permutation", topx = depth, pos_label = pl)
    result[["Permutation importances"]] <- permutation
  }
  if (length(explainer$descriptions) > 0) {
    descriptions <- explainer$get_descriptions_df(sort = state$sort %||% "alphabet", pos_label = pl)
    result[["Feature descriptions"]] <- descriptions
  }
  return(result)
}

##########################################################################################
# BUILD REPORT CLASSIFIER PERFORMANCE
##########################################################################################
#' @title Build the classifier performance of the report
#' @description Builds the performance tab of a classifier for the HTML report: the metrics, the
#'   confusion matrix and the curves at one cutoff.
#' @param explainer a `ClassifierExplainer`
#' @param state selections of the tab: `cutoff`; `percentage`, `normalize` and `all_classes` of
#'   the confusion matrix; `binning`, `bin_size`, `quantiles` and `multiclass` of the calibration;
#'   `classification_percentage`; `lift_percentage` and `wizard` of the lift curve
#' @param pos_label class
#' @param ... options of the tabs, see [run_app()]; this tab uses `cutoff` and `show_metrics`
#' @return named list of plotly figures and data frames, one card each
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' cards <- rexplainerdashboard:::build_report_classifier_performance(
#'   explainer = explainer,
#'   state = list(cutoff = 0.4)
#' )
#' names(cards)
build_report_classifier_performance <- function(explainer, state = list(), pos_label = NULL, ...) {
  opts <- get_tab_options(...)
  pl <- pos_label
  cutoff <- read_number(state$cutoff, opts$cutoff)
  quantiles <- if (identical(state$binning, "quantiles")) read_number(state$quantiles, 10)
  metrics <- explainer$report_metrics(cutoff = cutoff, pos_label = pl, show_metrics = opts$show_metrics)
  cm <- explainer$plot_confusion_matrix(
    cutoff = cutoff, percentage = !isFALSE(state$percentage),
    pos_label = pl, binary = !isTRUE(state$all_classes),
    normalize = state$normalize %||% "all"
  )
  precision <- explainer$plot_precision(
    bin_size = read_number(state$bin_size, 0.1), cutoff = cutoff,
    pos_label = pl, quantiles = quantiles,
    multiclass = isTRUE(state$multiclass)
  )
  classification <- explainer$plot_classification(
    cutoff = cutoff,
    percentage = isTRUE(state$classification_percentage),
    pos_label = pl
  )
  lift <- explainer$plot_lift_curve(
    cutoff = cutoff, pos_label = pl,
    percentage = !isFALSE(state$lift_percentage),
    add_wizard = !isFALSE(state$wizard)
  )
  result <- list(
    metrics, cm, explainer$plot_roc_auc(cutoff = cutoff, pos_label = pl),
    explainer$plot_pr_auc(cutoff = cutoff, pos_label = pl), precision, classification, lift,
    explainer$plot_cumulative_precision(cutoff = cutoff, pos_label = pl)
  )
  names(result) <- c(
    paste("Performance at cutoff", cutoff), "Confusion matrix", "ROC curve",
    "Precision-recall curve", "Calibration", "Classification", "Lift curve",
    "Cumulative precision"
  )
  return(result)
}

##########################################################################################
# BUILD REPORT REGRESSION PERFORMANCE
##########################################################################################
#' @title Build the regression performance of the report
#' @description Builds the performance tab of a regression model for the HTML report: the
#'   metrics, the predicted against observed values, the residuals and the values against one
#'   feature.
#' @param explainer a `RegressionExplainer`
#' @param state selections of the tab: `log_x` and `log_y`; `residuals_vs` and `residuals_kind`;
#'   `col`, `display`, `winsor`, `points`, `cats_topx` and `cats_sort` of the plot against a
#'   feature
#' @param pos_label not used; every report function takes the same arguments
#' @param ... options of the tabs, see [run_app()]; this tab uses `show_metrics`
#' @return named list of plotly figures and data frames, one card each
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' cards <- rexplainerdashboard:::build_report_regression_performance(
#'   explainer = explainer,
#'   state = list(col = "Age")
#' )
#' names(cards)
build_report_regression_performance <- function(explainer, state = list(), pos_label = NULL, ...) {
  opts <- get_tab_options(...)
  col <- state$col %||% explainer$get_columns_ranked_by_shap()[1]
  display <- state$display %||% (if (is.null(explainer$y)) "predicted" else "observed")
  winsor <- min(49, max(0, read_number(state$winsor, 0)))
  metrics <- explainer$report_metrics(show_metrics = opts$show_metrics)
  pva <- explainer$plot_predicted_vs_actual(log_x = isTRUE(state$log_x), log_y = isTRUE(state$log_y))
  residuals <- explainer$plot_residuals(
    vs_actual = identical(state$residuals_vs, "actual"),
    residuals = state$residuals_kind %||% "difference"
  )
  vscol <- explainer$plot_y_vs_feature(col,
    display = display, points = !isFALSE(state$points),
    winsor = winsor, topx = read_topx(state$cats_topx),
    sort = state$cats_sort %||% "freq"
  )
  result <- list(metrics, pva, residuals, vscol)
  names(result) <- c("Performance", "Predicted against observed", "Residuals", paste("Against", col))
  return(result)
}

##########################################################################################
# BUILD REPORT PREDICTIONS
##########################################################################################
#' @title Build the predictions of the report
#' @description Builds the predictions tab of the HTML report: for each row, the prediction, the
#'   contributions, the partial dependence and the contributions table.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param state selections of the tab: `index` (one or more rows); `depth`, `sort` and
#'   `orientation` of the contributions; `pdp_col`, `sample`, `gridpoints`, `n_ice`, `drop_na` and
#'   `pdp_sort` of the partial dependence
#' @param pos_label class (classifiers)
#' @param ... options of the tabs, see [run_app()]; this tab uses `orientation`
#' @return named list of plotly figures and data frames, one card each
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' state <- list(index = explainer$get_index(idx = 3), depth = 5)
#' cards <- rexplainerdashboard:::build_report_predictions(
#'   explainer = explainer,
#'   state = state
#' )
#' names(cards)
build_report_predictions <- function(explainer, state = list(), pos_label = NULL, ...) {
  opts <- get_tab_options(...)
  index <- state$index %||% get_report_rows(explainer, pos_label)
  result <- list()
  for (idx in index) {
    result <- c(result, build_report_prediction(explainer, state, pos_label, opts,
      index = idx,
      label = paste("row", idx)
    ))
  }
  return(result)
}

##########################################################################################
# BUILD REPORT PREDICTION
##########################################################################################
#' @title Build the cards of one prediction
#' @description Builds the cards of one row for the HTML report: the prediction, the
#'   contributions, the partial dependence and the contributions table.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param state selections of the tab, see [build_report_predictions()]
#' @param pos_label class (classifiers)
#' @param options named list of the options of the tabs, from [get_tab_options()]
#' @param index row name; or give `X_row`
#' @param X_row data frame with one row of encoded features
#' @param label text after the title of each card, such as the row name; `NULL` for none
#' @return named list of plotly figures and data frames, one card each
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' cards <- rexplainerdashboard:::build_report_prediction(
#'   explainer = explainer, state = list(),
#'   pos_label = NULL, options = list(),
#'   index = explainer$get_index(idx = 2)
#' )
#' names(cards)
build_report_prediction <- function(explainer, state, pos_label, options, index = NULL, X_row = NULL,
                                    label = NULL) {
  pl <- pos_label
  col <- state$pdp_col %||% explainer$get_columns_ranked_by_shap(pl)[1]
  prediction <- explainer$get_prediction_result_df(index = index, X_row = X_row)
  contributions <- explainer$plot_contributions(
    index = index, X_row = X_row,
    topx = read_number(state$depth, 10),
    sort = state$sort %||% "abs", pos_label = pl,
    orientation = state$orientation %||%
      options$orientation %||% "horizontal"
  )
  pdp <- explainer$plot_pdp(col,
    index = index, X_row = X_row, sample = read_number(state$sample, 300),
    n_grid_points = read_number(state$gridpoints, 10), pos_label = pl,
    sort = state$pdp_sort %||% "freq", drop_na = !isFALSE(state$drop_na),
    n_ice = max(0, read_number(state$n_ice, 100))
  )
  table <- explainer$get_contrib_summary_df(index = index, X_row = X_row, pos_label = pl)
  result <- list(prediction, contributions, pdp, table)
  titles <- c("Prediction", "Contributions", paste("Partial dependence of", col), "Contributions table")
  names(result) <- if (is.null(label)) titles else paste0(titles, " (", label, ")")
  return(result)
}

##########################################################################################
# BUILD REPORT WHATIF
##########################################################################################
#' @title Build the what-if tab of the report
#' @description Builds the what-if tab of the HTML report: the feature values, the prediction, the
#'   contributions, the partial dependence and the contributions table of an edited row.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param state selections of the tab: `X_row` (the edited row) or `index` (a stored row), and
#'   those of [build_report_predictions()]
#' @param pos_label class (classifiers)
#' @param ... options of the tabs, see [run_app()]; this tab uses `orientation`
#' @return named list of plotly figures and data frames, one card each
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' X_row <- explainer$get_X_row(index = explainer$get_index(idx = 3))
#' X_row$Age <- 60
#' cards <- rexplainerdashboard:::build_report_whatif(
#'   explainer = explainer,
#'   state = list(X_row = X_row)
#' )
#' cards[["Feature values"]]
build_report_whatif <- function(explainer, state = list(), pos_label = NULL, ...) {
  opts <- get_tab_options(...)
  X_row <- state$X_row
  index <- if (is.null(X_row)) state$index %||% get_report_rows(explainer, pos_label)[1]
  values <- explainer$get_X_cats_row(index = index, X_row = X_row)
  shown <- vapply(values, function(v) format_value(v[[1]], explainer$na_fill), character(1))
  features <- data.frame(Feature = names(values), Value = unname(shown), stringsAsFactors = FALSE)
  result <- c(
    list("Feature values" = features),
    build_report_prediction(explainer, state, pos_label, opts, index = index, X_row = X_row)
  )
  return(result)
}

##########################################################################################
# BUILD REPORT DEPENDENCE
##########################################################################################
#' @title Build the dependence tab of the report
#' @description Builds the dependence tab of the HTML report: the SHAP summary and the SHAP
#'   dependence plots.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param state selections of the tab: `summary_type`, `depth` and `summary_index` of the summary;
#'   `col` (one or more features), `color_col` ("None" for no color, `NULL` for the strongest
#'   interaction), `index`, `remove_outliers`, `cats_topx` and `cats_sort` of the dependence plots
#' @param pos_label class (classifiers)
#' @param ... options of the tabs, see [run_app()]
#' @return named list of plotly figures, one card each
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' state <- list(summary_type = "aggregate", col = c("Age", "Fare"))
#' cards <- rexplainerdashboard:::build_report_dependence(
#'   explainer = explainer,
#'   state = state
#' )
#' names(cards)
build_report_dependence <- function(explainer, state = list(), pos_label = NULL, ...) {
  get_tab_options(...)
  pl <- pos_label
  detailed <- !identical(state$summary_type, "aggregate")
  summary <- explainer$plot_shap_summary(
    topx = read_number(state$depth, 10), detailed = detailed,
    pos_label = pl,
    highlight_index = if (detailed) state$summary_index
  )
  result <- list("SHAP summary" = summary)
  cols <- state$col %||% explainer$get_columns_ranked_by_shap(pl)[1]
  for (i in seq_along(cols)) {
    color_col <- if (is.null(state$color_col)) {
      explainer$get_top_shap_interactions(cols[i], topx = 1, pos_label = pl)
    } else {
      state$color_col[min(i, length(state$color_col))]
    }
    if (length(color_col) == 0 || identical(color_col, "None")) {
      color_col <- NULL
    }
    fig <- explainer$plot_dependence(cols[i],
      color_col = color_col, highlight_index = state$index,
      pos_label = pl, topx = read_topx(state$cats_topx),
      sort = state$cats_sort %||% "freq",
      remove_outliers = isTRUE(state$remove_outliers)
    )
    result[[paste("SHAP dependence of", cols[i])]] <- fig
  }
  return(result)
}

##########################################################################################
# BUILD REPORT INTERACTIONS
##########################################################################################
#' @title Build the interactions tab of the report
#' @description Builds the interactions tab of the HTML report: the interaction summary of one
#'   feature and the interaction dependence of one pair, both ways.
#' @param explainer an explainer with SHAP interaction values
#' @param state selections of the tab: `summary_col`, `summary_type`, `depth` and `summary_index`
#'   of the summary; `col`, `interact_col`, `index`, `remove_outliers`, `cats_topx` and
#'   `cats_sort` of the dependence plots
#' @param pos_label class (classifiers)
#' @param ... options of the tabs, see [run_app()]
#' @return named list of plotly figures, one card each
#' @keywords internal
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' cards <- rexplainerdashboard:::build_report_interactions(
#'   explainer = explainer,
#'   state = list(summary_col = "Sex")
#' )
#' names(cards)
build_report_interactions <- function(explainer, state = list(), pos_label = NULL, ...) {
  get_tab_options(...)
  pl <- pos_label
  col <- state$summary_col %||% explainer$get_columns_ranked_by_shap(pl)[1]
  detailed <- identical(state$summary_type, "detailed")
  summary <- explainer$plot_interactions(col,
    topx = read_number(state$depth, 10), pos_label = pl,
    detailed = detailed,
    highlight_index = if (detailed) state$summary_index
  )
  dep_col <- state$col %||% col
  interact_col <- state$interact_col %||%
    setdiff(explainer$get_interactions_df(dep_col, pos_label = pl)$Feature, dep_col)[1]
  args <- list(
    highlight_index = state$index, pos_label = pl, topx = read_topx(state$cats_topx),
    sort = state$cats_sort %||% "freq", remove_outliers = isTRUE(state$remove_outliers)
  )
  result <- list(
    summary,
    do.call(explainer$plot_interaction_dependence, c(list(dep_col, interact_col), args)),
    do.call(explainer$plot_interaction_dependence, c(list(interact_col, dep_col), args))
  )
  names(result) <- c(
    paste("Interactions of", col),
    paste("Interaction of", dep_col, "with", interact_col),
    paste("Interaction of", interact_col, "with", dep_col)
  )
  return(result)
}

##########################################################################################
# BUILD REPORT TREES
##########################################################################################
#' @title Build the trees tab of the report
#' @description Builds the trees tab of the HTML report: the predictions of the individual trees
#'   for one row, and the decision path and the diagram of one tree.
#' @param explainer an explainer of a tree model; other explainers give an empty list
#' @param state selections of the tab: `index` (the row) and `tree`
#' @param pos_label class (classifiers)
#' @param ... options of the tabs, see [run_app()]
#' @return named list of a plotly figure, a data frame and a visNetwork diagram, one card each
#' @keywords internal
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' state <- list(index = explainer$get_index(idx = 3), tree = 2)
#' cards <- rexplainerdashboard:::build_report_trees(
#'   explainer = explainer,
#'   state = state
#' )
#' names(cards)
build_report_trees <- function(explainer, state = list(), pos_label = NULL, ...) {
  get_tab_options(...)
  if (!isTRUE(explainer$is_tree_explainer)) {
    return(list())
  }
  pl <- pos_label
  index <- state$index %||% get_report_rows(explainer, pl)[1]
  tree <- read_number(state$tree, 1)
  tree_df <- get_tree_predictions(explainer, index = index, pos_label = pl)
  final <- explainer$get_prediction(index = index, pos_label = pl)
  result <- list(
    plot_tree_predictions(tree_df, final_prediction = final, highlight_tree = tree),
    get_decisionpath_summary_df(explainer, tree_idx = tree, index = index, pos_label = pl),
    plot_decision_tree(explainer, tree_idx = tree, index = index, pos_label = pl)
  )
  names(result) <- c(
    paste0("Predictions of the individual trees (row ", index, ")"),
    paste("Decision path in tree", tree), paste("Tree", tree)
  )
  return(result)
}

##########################################################################################
# BUILD REPORT OVERVIEW
##########################################################################################
#' @title Build the overview page of the report
#' @description Builds the page of `run_app(simple=TRUE)` for the HTML report: the performance,
#'   the SHAP summary and dependence, and one prediction.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param state selections of the page: `cutoff`, `percentage` and `normalize` (classifiers);
#'   `log_x`, `log_y`, `residuals_vs` and `residuals_kind` (regression); those of
#'   [build_report_dependence()]; `row`, `depth_contrib`, `sort` and `orientation` of the
#'   prediction
#' @param pos_label class (classifiers)
#' @param ... options of the tabs, see [run_app()]; this page uses `cutoff` and `orientation`
#' @return named list of plotly figures and data frames, one card each
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' cards <- rexplainerdashboard:::build_report_overview(explainer = explainer)
#' names(cards)
build_report_overview <- function(explainer, state = list(), pos_label = NULL, ...) {
  opts <- get_tab_options(...)
  pl <- pos_label
  result <- list()
  if (!is.null(explainer$y) && inherits(explainer, "ClassifierExplainer")) {
    cutoff <- read_number(state$cutoff, opts$cutoff)
    cm <- explainer$plot_confusion_matrix(
      cutoff = cutoff, percentage = !isFALSE(state$percentage),
      pos_label = pl, normalize = state$normalize %||% "all"
    )
    result <- list(
      "Confusion matrix" = cm,
      "ROC curve" = explainer$plot_roc_auc(cutoff = cutoff, pos_label = pl)
    )
  }
  if (!is.null(explainer$y) && !inherits(explainer, "ClassifierExplainer")) {
    pva <- explainer$plot_predicted_vs_actual(log_x = isTRUE(state$log_x), log_y = isTRUE(state$log_y))
    residuals <- explainer$plot_residuals(
      vs_actual = identical(state$residuals_vs, "actual"),
      residuals = state$residuals_kind %||% "difference"
    )
    result <- list("Predicted against observed" = pva, Residuals = residuals)
  }
  row <- state$row %||% get_report_rows(explainer, pl)[1]
  prediction <- explainer$get_prediction_result_df(index = row)
  contributions <- explainer$plot_contributions(
    index = row, topx = read_number(state$depth_contrib, 10),
    sort = state$sort %||% "abs", pos_label = pl,
    orientation = state$orientation %||% opts$orientation
  )
  cards <- list(prediction, contributions)
  names(cards) <- paste0(c("Prediction", "Contributions"), " (row ", row, ")")
  result <- c(result, build_report_dependence(explainer, state, pl), cards)
  return(result)
}

##########################################################################################
# BUILD REPORT SECTION
##########################################################################################
#' @title Build a section of the report
#' @description Builds a section of the HTML report: a heading and a grid of cards.
#' @param heading heading of the section
#' @param content what a report function returns: plotly figures, data frames, htmlwidgets or
#'   htmltools tags, alone or in a list; the names of the list are the titles of the cards
#' @return an htmltools tag
#' @importFrom htmltools tags
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' content <- list(
#'   "SHAP importances" = explainer$plot_importances(kind = "shap")
#' )
#' section <- rexplainerdashboard:::build_report_section(
#'   heading = "Feature importances",
#'   content = content
#' )
build_report_section <- function(heading, content) {
  result <- htmltools::tags$section(
    htmltools::tags$h2(heading),
    htmltools::tags$div(class = "grid", build_report_cards(content))
  )
  return(result)
}

##########################################################################################
# BUILD REPORT CARDS
##########################################################################################
#' @title Build the cards of a section
#' @description Builds one card of the HTML report for each item of what a report function
#'   returns.
#' @param content plotly figures, data frames, htmlwidgets or htmltools tags, alone or in a list;
#'   the names of the list are the titles of the cards
#' @return list of htmltools tags
#' @keywords internal
#' @examples
#' cards <- rexplainerdashboard:::build_report_cards(
#'   content = list(Cars = head(mtcars[, 1:3], n = 3))
#' )
build_report_cards <- function(content) {
  if (is.null(content)) {
    return(list())
  }
  single <- c("shiny.tag", "shiny.tag.list", "html", "htmlwidget", "data.frame", "character")
  if (inherits(content, single) || !is.list(content)) {
    content <- list(content)
  }
  titles <- names(content) %||% rep("", length(content))
  result <- lapply(seq_along(content), function(i) build_report_card(titles[i], content[[i]]))
  return(result)
}

##########################################################################################
# BUILD REPORT CARD
##########################################################################################
#' @title Build a card of the report
#' @description Builds one card of the HTML report: a title and a figure, a table or other HTML.
#' @param title title of the card; `NULL`, `NA` or "" for none
#' @param content a plotly figure, a data frame, an htmlwidget, an htmltools tag or text
#' @return an htmltools tag
#' @importFrom htmltools tags
#' @importFrom plotly plotly_build
#' @keywords internal
#' @examples
#' rexplainerdashboard:::build_report_card(
#'   title = "Cars",
#'   content = head(mtcars[, 1:3], n = 3)
#' )
build_report_card <- function(title, content) {
  if (inherits(content, "plotly")) {
    content <- plotly::plotly_build(content)
  }
  if (is.data.frame(content)) {
    content <- htmltools::tags$div(class = "table", generate_html_table(content))
  }
  if (is.character(content) && !inherits(content, "html")) {
    content <- htmltools::tags$p(content)
  }
  heading <- if (length(title) == 1 && !is.na(title) && nzchar(title)) htmltools::tags$h3(title)
  result <- htmltools::tags$div(class = "card", heading, content)
  return(result)
}

##########################################################################################
# WRITE SELFCONTAINED HTML
##########################################################################################
#' @title Write a self-contained HTML file
#' @description Writes a page as one HTML file with every script and stylesheet it needs inside it.
#' @details Inlining with pandoc reads the page as Markdown and can break the JSON data of the
#'   plots, so the dependencies are inlined here.
#' @param page an htmltools tag or tag list
#' @param file path of the file to write
#' @return `NULL`, invisibly
#' @importFrom htmltools renderTags resolveDependencies
#' @keywords internal
#' @examples
#' fig <- plotly::plot_ly(x = 1:3, y = c(2, 1, 3), type = "bar")
#' page <- htmltools::tagList(htmltools::tags$h1("A plot"), fig)
#' file <- tempfile(fileext = ".html")
#' rexplainerdashboard:::write_selfcontained_html(page = page, file = file)
#' file.exists(file)
write_selfcontained_html <- function(page, file) {
  rendered <- htmltools::renderTags(page)
  inlined <- character(0)
  for (dep in htmltools::resolveDependencies(rendered$dependencies)) {
    dir <- dep$src$file
    if (!is.null(dir) && !is.null(dep$package)) {
      dir <- system.file(dir, package = dep$package)
    }
    for (css in dep$stylesheet) {
      inlined <- c(
        inlined,
        if (is.null(dir)) {
          sprintf('<link rel="stylesheet" href="%s/%s">', dep$src$href, css)
        } else {
          paste0("<style>", read_text(file.path(dir, css)), "</style>")
        }
      )
    }
    for (js in dep$script) {
      if (is.list(js)) {
        js <- js$src
      }
      inlined <- c(
        inlined,
        if (is.null(dir)) {
          sprintf('<script src="%s/%s"></script>', dep$src$href, js)
        } else {
          # "</script" would end the script early; "<\/script" means the same
          paste0(
            "<script>",
            gsub("</script", "<\\/script", read_text(file.path(dir, js)),
              ignore.case = TRUE
            ), "</script>"
          )
        }
      )
    }
    if (!is.null(dep$head)) {
      inlined <- c(inlined, dep$head)
    }
  }
  html <- c(
    "<!DOCTYPE html>", "<html>", "<head>", '<meta charset="utf-8"/>', inlined,
    as.character(rendered$head), "</head>", "<body>", as.character(rendered$html), "</body>",
    "</html>"
  )
  # as bytes, so the scripts reach the file unchanged
  con <- file(file, open = "wb")
  on.exit(close(con))
  writeBin(charToRaw(enc2utf8(paste0(paste(html, collapse = "\n"), "\n"))), con)
  return(invisible(NULL))
}

##########################################################################################
# READ TEXT
##########################################################################################
#' @title Read a text file
#' @description Reads a UTF-8 text file into one string, byte for byte.
#' @details The file is read as bytes: on Windows a text connection stops a line at the byte 0x1A,
#'   which plotly.js has in a string, and the page then draws no plots. A byte order mark at the
#'   start is left out.
#' @param path path of the file
#' @return character string
#' @keywords internal
#' @examples
#' file <- tempfile()
#' writeLines(text = c("a", "b"), con = file)
#' rexplainerdashboard:::read_text(path = file)
read_text <- function(path) {
  bytes <- readBin(path, what = "raw", n = file.size(path))
  if (length(bytes) >= 3 && identical(bytes[1:3], as.raw(c(0xef, 0xbb, 0xbf)))) {
    bytes <- bytes[-(1:3)]
  }
  result <- rawToChar(bytes)
  Encoding(result) <- "UTF-8"
  return(result)
}

##########################################################################################
# GET REPORT ROWS
##########################################################################################
#' @title Get the rows of the report
#' @description Gets the rows with the lowest, the middle and the highest prediction, for the
#'   report.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label class (classifiers)
#' @return row names
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' rexplainerdashboard:::get_report_rows(explainer = explainer)
get_report_rows <- function(explainer, pos_label = NULL) {
  is_clf <- inherits(explainer, "ClassifierExplainer")
  p <- if (is_clf) explainer$get_pred_probas(pos_label) else explainer$preds
  ord <- order(p)
  result <- rownames(explainer$X)[unique(ord[c(1, ceiling(length(ord) / 2), length(ord))])]
  return(result)
}

##########################################################################################
# BUILD REPORT HEADER
##########################################################################################
#' @title Build the header of the report
#' @description Builds the title and the key facts of the model for the HTML report.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param title title of the report
#' @param pos_label class (classifiers)
#' @return an htmltools tag list
#' @importFrom htmltools tagList tags
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' header <- rexplainerdashboard:::build_report_header(
#'   explainer = explainer,
#'   title = "Titanic survival"
#' )
build_report_header <- function(explainer, title, pos_label = NULL) {
  facts <- c(
    Model = paste(class(explainer$model), collapse = "/"), Rows = nrow(explainer$X),
    Features = paste0(explainer$n_features, " (", ncol(explainer$X), " encoded columns)"),
    SHAP = paste0(explainer$shap_method, ", ", explainer$model_output, " scale"),
    Outcome = explainer$target
  )
  if (inherits(explainer, "ClassifierExplainer")) {
    facts["Classes"] <- paste(explainer$labels, collapse = ", ")
    facts["Positive class"] <- explainer$labels[resolve_pos_label(explainer, pos_label)]
  }
  spans <- lapply(names(facts), function(n) htmltools::tags$span(htmltools::tags$b(n), facts[[n]]))
  result <- htmltools::tagList(htmltools::tags$h1(title), htmltools::tags$p(class = "facts", spans))
  return(result)
}

##########################################################################################
# GENERATE HTML TABLE
##########################################################################################
#' @title Generate an HTML table
#' @description Generates an HTML table from a data frame.
#' @details A cell may break after each "_", so a long feature name does not make the table wider
#'   than a phone.
#' @param df data frame
#' @return an htmltools tag
#' @importFrom htmltools HTML htmlEscape tags
#' @keywords internal
#' @examples
#' rexplainerdashboard:::generate_html_table(df = head(mtcars[, 1:3], n = 3))
generate_html_table <- function(df) {
  rows <- lapply(seq_len(nrow(df)), function(i) {
    cells <- lapply(df[i, ], function(v) {
      text <- gsub("_", "_<wbr>", htmltools::htmlEscape(format(v)), fixed = TRUE)
      htmltools::tags$td(htmltools::HTML(text))
    })
    htmltools::tags$tr(cells)
  })
  header <- htmltools::tags$tr(lapply(names(df), htmltools::tags$th))
  result <- htmltools::tags$table(htmltools::tags$thead(header), htmltools::tags$tbody(rows))
  return(result)
}

##########################################################################################
# GENERATE REPORT CSS
##########################################################################################
#' @title Generate the report CSS
#' @description Generates the CSS rules of the HTML report, for wide screens and phones.
#' @return character string of CSS rules
#' @keywords internal
#' @examples
#' cat(rexplainerdashboard:::generate_report_css())
generate_report_css <- function() {
  result <- paste("body { font-family: system-ui, sans-serif; margin: 2em; color: #222; }",
    "@media (max-width: 600px) { body { margin: 0.75em; } }",
    ".facts span { display: inline-block; margin-right: 1.5em; }",
    ".facts b { margin-right: 0.4em; }",
    ".grid { display: grid; gap: 1em;",
    "  grid-template-columns: repeat(auto-fill, minmax(min(560px, 100%), 1fr)); }",
    ".card { min-width: 0; padding: 0.75em; border: 1px solid #e3e3e3;",
    "  border-radius: 6px; }",
    ".card h3 { margin: 0 0 0.5em 0; font-size: 1.05em; }",
    ".table { overflow-x: auto; }",
    "table { border-collapse: collapse; margin: 0.5em 0; }",
    "td, th { border-bottom: 1px solid #ddd; padding: 4px 10px; text-align: left; }",
    "section { margin-bottom: 2em; }",
    sep = "\n"
  )
  return(result)
}
