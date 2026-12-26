# Low-level shared Shiny modules
#
# These replace the Python library's `PosLabelSelector`/`IndexSelector` plus
# the `Connector` classes: instead of N Dash element ids kept in sync via a
# broadcast callback, each composite owns one reactive for cross-cutting
# state (index/cutoff/pos_label/highlight) and every module that needs it
# receives it as an explicit reactive argument. Modules pass the positive
# class on to the explainer's methods; they never change the explainer, so
# one explainer can serve several sessions.

##########################################################################################
# MOD POS LABEL UI
##########################################################################################
#' @title Build the class selector UI
#' @description Builds the UI of the class selector: a dropdown of the classes of a classifier.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return a shiny tag, or `NULL` for a regression explainer
#' @importFrom shiny div NS selectInput span
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(
#'   mod_pos_label_ui(id = "pos_label", explainer = explainer)
#' )
#' server <- function(input, output, session) {
#'   mod_pos_label_server(id = "pos_label", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_pos_label_ui <- function(id, explainer) {
  ns <- shiny::NS(id)
  if (!inherits(explainer, "ClassifierExplainer")) {
    return(NULL)
  }
  select <- shiny::selectInput(ns("pos_label"), NULL,
    choices = explainer$labels,
    selected = explainer$pos_label_str, width = "11rem"
  )
  result <- shiny::div(class = "ed-pos-label", shiny::span("Positive class"), select)
  return(result)
}
##########################################################################################
# MOD POS LABEL SERVER
##########################################################################################
#' @title Run the class selector server
#' @description Runs the class selector and returns the chosen class.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return reactive of the class label, or of `NULL` for a regression explainer
#' @importFrom shiny moduleServer reactive
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_pos_label_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(pos_label = "Not survived")
#'     session$returned()
#'   }
#' )
mod_pos_label_server <- function(id, explainer) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    if (!inherits(explainer, "ClassifierExplainer")) {
      return(shiny::reactive(NULL))
    }
    shiny::reactive(input$pos_label %||% explainer$pos_label_str)
  })
  return(result)
}

##########################################################################################
# MOD RANDOM INDEX UI
##########################################################################################
#' @title Build the row selector UI
#' @description Builds the UI of the row selector: a dropdown of row names, a "Random" button and
#'   the filters of "Random".
#' @details A classifier is filtered by observed class, and by a range of the predicted probability
#'   or of its percentile. Regression is filtered by a range of the predicted or the observed value,
#'   and of the residual or the absolute residual. The filters that need the observed outcome are
#'   left out when the explainer has no `y`.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param label label of the dropdown; `NULL` for the `index_name` of the explainer
#' @return a shiny tag list
#' @importFrom shiny actionButton icon NS selectizeInput tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(
#'   mod_random_index_ui(id = "index", explainer = explainer)
#' )
#' server <- function(input, output, session) {
#'   mod_random_index_server(id = "index", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_random_index_ui <- function(id, explainer, label = NULL) {
  ns <- shiny::NS(id)
  label <- label %||%
    if (identical(explainer$index_name, "index")) "Observation" else explainer$index_name
  filters <- if (inherits(explainer, "ClassifierExplainer")) {
    build_classifier_filters(ns, explainer)
  } else {
    build_regression_filters(ns, explainer)
  }
  # the choices are sent by the server (server-side selectize): a dropdown with
  # every row name in the page would be slow for large data
  result <- shiny::tagList(
    shiny::selectizeInput(ns("index"), label, choices = NULL),
    shiny::actionButton(ns("random"), "Random", icon = shiny::icon("dice")),
    filters
  )
  return(result)
}
##########################################################################################
# BUILD CLASSIFIER FILTERS
##########################################################################################
#' @title Build the filters of "Random" for a classifier
#' @description Builds the filters of a classifier: the observed classes, and a range of the
#'   predicted probability or of its percentile.
#' @param ns namespace function of the module
#' @param explainer a `ClassifierExplainer`
#' @return a shiny tag list
#' @importFrom shiny conditionalPanel selectInput sliderInput tagList
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' rexplainerdashboard:::build_classifier_filters(
#'   ns = shiny::NS("index"),
#'   explainer = explainer
#' )
build_classifier_filters <- function(ns, explainer) {
  labels <- NULL
  if (!is.null(explainer$y)) {
    labels <- shiny::selectInput(ns("filter_labels"), "Restrict to observed label:",
      choices = explainer$labels, selected = explainer$labels, multiple = TRUE
    )
  }
  on <- shiny::selectInput(ns("filter_on"), "Restrict by:",
    choices = c("predicted probability" = "proba", "percentile" = "percentile")
  )
  proba <- shiny::conditionalPanel("input.filter_on!='percentile'",
    shiny::sliderInput(ns("filter_proba"), "Predicted probability:",
      min = 0, max = 1, value = c(0, 1), step = 0.01
    ),
    ns = ns
  )
  percentile <- shiny::conditionalPanel("input.filter_on=='percentile'",
    shiny::sliderInput(ns("filter_percentile"),
      "Percentile of the prediction:",
      min = 0,
      max = 1, value = c(0, 1), step = 0.01
    ),
    ns = ns
  )
  result <- shiny::tagList(labels, on, proba, percentile)
  return(result)
}
##########################################################################################
# BUILD REGRESSION FILTERS
##########################################################################################
#' @title Build the filters of "Random" for regression
#' @description Builds the filters of a regression model: a range of the predicted or the observed
#'   value, and of the residual or the absolute residual.
#' @param ns namespace function of the module
#' @param explainer a `RegressionExplainer`
#' @return a shiny tag list
#' @importFrom shiny conditionalPanel selectInput tagList
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' rexplainerdashboard:::build_regression_filters(
#'   ns = shiny::NS("index"),
#'   explainer = explainer
#' )
build_regression_filters <- function(ns, explainer) {
  has_y <- !is.null(explainer$y)
  choices <- c("predicted value" = "preds")
  if (has_y) {
    choices <- c(choices, "observed value" = "y")
  }
  on <- shiny::selectInput(ns("filter_on"), "Restrict by:", choices = choices)
  preds <- shiny::conditionalPanel("input.filter_on!='y'",
    build_range_slider(
      ns("filter_preds"), "Predicted value:",
      explainer$preds
    ),
    ns = ns
  )
  if (!has_y) {
    return(shiny::tagList(on, preds))
  }
  y <- shiny::conditionalPanel("input.filter_on=='y'",
    build_range_slider(ns("filter_y"), "Observed value:", explainer$y),
    ns = ns
  )
  kind <- shiny::selectInput(ns("residuals_kind"), "Residuals:",
    choices = c("residual" = "residuals", "absolute residual" = "abs_residuals")
  )
  residuals <- shiny::conditionalPanel("input.residuals_kind!='abs_residuals'",
    build_range_slider(
      ns("filter_residuals"),
      "Residual (observed minus predicted):",
      explainer$residuals
    ),
    ns = ns
  )
  abs_residuals <- shiny::conditionalPanel("input.residuals_kind=='abs_residuals'",
    build_range_slider(
      ns("filter_abs_residuals"),
      "Absolute residual:",
      explainer$abs_residuals
    ),
    ns = ns
  )
  result <- shiny::tagList(on, preds, y, kind, residuals, abs_residuals)
  return(result)
}

##########################################################################################
# BUILD RANGE SLIDER
##########################################################################################
#' @title Build a range slider
#' @description Builds a slider of a range that covers all the values of `x`, set to the whole
#'   range.
#' @param input_id id of the input
#' @param label label of the input
#' @param x numeric values
#' @return a shiny tag
#' @importFrom shiny sliderInput
#' @keywords internal
#' @examples
#' rexplainerdashboard:::build_range_slider(
#'   input_id = "filter_y", label = "Observed value:",
#'   x = c(1.234, 5.678)
#' )
build_range_slider <- function(input_id, label, x) {
  rng <- compute_slider_range(x)
  result <- shiny::sliderInput(input_id, label, min = rng[1], max = rng[2], value = rng)
  return(result)
}
##########################################################################################
# COMPUTE SLIDER RANGE
##########################################################################################
#' @title Compute the range of a slider
#' @description Computes the ends of a range slider: the lowest and the highest value, rounded
#'   outward to two decimals, so the slider at its ends keeps every row.
#' @param x numeric vector
#' @return two numbers
#' @keywords internal
#' @examples
#' rexplainerdashboard:::compute_slider_range(x = c(3.14159, 512.3291, NA))
compute_slider_range <- function(x) {
  result <- c(floor(100 * min(x, na.rm = TRUE)) / 100, ceiling(100 * max(x, na.rm = TRUE)) / 100)
  return(result)
}
##########################################################################################
# MOD RANDOM INDEX SERVER
##########################################################################################
#' @title Run the row selector server
#' @description Runs the row selector and returns the chosen row name.
#' @details The dropdown gets its choices from the server, so it stays quick with many rows.
#'   "Random" picks a row within the filters, or shows a notice when no row matches.
#'   `feature_filters` keeps "Random" to rows with some feature values, as in
#'   `get_random_index()`.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`; the probability and
#'   percentile filters are of this class
#' @param feature_filters named list of feature filters, see `get_random_index()`, or a reactive of
#'   one; `NULL` for none
#' @return reactive of the row name
#' @importFrom shiny moduleServer observeEvent reactive req showNotification updateSelectizeInput
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' args <- list(explainer = explainer, feature_filters = list(Sex = "female"))
#' shiny::testServer(app = mod_random_index_server, args = args, expr = {
#'   session$setInputs(
#'     index = "Palsson, Master. Gosta Leonard", filter_labels = "Survived",
#'     filter_on = "percentile", filter_percentile = c(0.5, 1), random = 1
#'   )
#'   session$returned()
#' })
mod_random_index_server <- function(id, explainer, pos_label = NULL, feature_filters = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    idx_list <- explainer$get_index_list()
    shiny::updateSelectizeInput(session, "index", choices = idx_list, selected = idx_list[1], server = TRUE)
    shiny::observeEvent(input$random, {
      filters <- list(
        labels = input$filter_labels, on = input$filter_on, proba = input$filter_proba,
        percentile = input$filter_percentile, preds = input$filter_preds, y = input$filter_y,
        residuals_kind = input$residuals_kind, residuals = input$filter_residuals,
        abs_residuals = input$filter_abs_residuals
      )
      ff <- if (is.function(feature_filters)) feature_filters() else feature_filters
      idx <- tryCatch(
        pick_random_index(explainer, filters,
          pos_label = read_reactive(pos_label),
          feature_filters = ff
        ),
        error = function(e) NULL
      )
      if (is.null(idx)) {
        shiny::showNotification("No observation matches the filter.", type = "warning")
        return()
      }
      shiny::updateSelectizeInput(session, "index", choices = idx_list, selected = idx, server = TRUE)
    })
    shiny::reactive({
      shiny::req(input$index)
      input$index
    })
  })
  return(result)
}

##########################################################################################
# PICK RANDOM INDEX
##########################################################################################
#' @title Pick a random row within the filters
#' @description Picks a random row name within the filters of the row selector.
#' @details `filters` holds the values of the filter inputs: `labels` (observed classes), `on`
#'   ("proba" or "percentile" for a classifier, "preds" or "y" for regression), the ranges `proba`,
#'   `percentile`, `preds` and `y`, `residuals_kind` ("residuals" or "abs_residuals") and the
#'   ranges `residuals` and `abs_residuals`. A missing value means no filter, except `labels`: no
#'   label means no row. When no row matches, it stops with an error.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param filters named list of the values of the filter inputs
#' @param pos_label class of the probability and percentile filters (classifiers)
#' @param feature_filters named list of feature filters, see `get_random_index()`
#' @return row name
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' filters <- list(labels = "Survived", on = "proba", proba = c(0.5, 1))
#' rexplainerdashboard:::pick_random_index(
#'   explainer = explainer,
#'   filters = filters
#' )
pick_random_index <- function(explainer, filters = list(), pos_label = NULL, feature_filters = NULL) {
  if (inherits(explainer, "ClassifierExplainer")) {
    y_vals <- NULL
    if (!is.null(explainer$y)) {
      y_vals <- explainer$y_values[explainer$labels %in% filters$labels]
    }
    args <- list(y_values = y_vals, feature_filters = feature_filters, pos_label = pos_label)
    if (identical(filters$on, "percentile")) {
      args$pred_percentile_min <- filters$percentile[1]
      args$pred_percentile_max <- filters$percentile[2]
    } else {
      args$pred_proba_min <- filters$proba[1]
      args$pred_proba_max <- filters$proba[2]
    }
    return(do.call(explainer$get_random_index, args))
  }
  args <- list(feature_filters = feature_filters)
  if (identical(filters$on, "y")) {
    args$y_min <- filters$y[1]
    args$y_max <- filters$y[2]
  } else {
    args$pred_min <- filters$preds[1]
    args$pred_max <- filters$preds[2]
  }
  if (identical(filters$residuals_kind, "abs_residuals")) {
    args$abs_residuals_min <- filters$abs_residuals[1]
    args$abs_residuals_max <- filters$abs_residuals[2]
  } else {
    args$residuals_min <- filters$residuals[1]
    args$residuals_max <- filters$residuals[2]
  }
  result <- do.call(explainer$get_random_index, args)
  return(result)
}

##########################################################################################
# MOD CUTOFF UI
##########################################################################################
#' @title Build the cutoff UI
#' @description Builds the UI of the cutoff: a slider of the probability cutoff of a classifier,
#'   and with an explainer a slider of the share of rows to label positive.
#' @details The two sliders follow each other: moving the share sets the cutoff that labels that
#'   share of the rows, those with the highest probabilities, positive (Python's
#'   CutoffPercentileComponent).
#' @param id module id
#' @param value cutoff to start with
#' @param explainer a `ClassifierExplainer` for the second slider; `NULL` for the cutoff only
#' @return a shiny tag
#' @importFrom shiny NS sliderInput
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(
#'   mod_cutoff_ui(id = "cutoff", value = 0.5, explainer = explainer)
#' )
#' server <- function(input, output, session) {
#'   mod_cutoff_server(id = "cutoff", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_cutoff_ui <- function(id, value = 0.5, explainer = NULL) {
  ns <- shiny::NS(id)
  cutoff <- shiny::sliderInput(ns("cutoff"), "Cutoff:",
    min = 0.01, max = 0.99, value = value, step = 0.01,
    width = if (is.null(explainer)) "32rem" else "100%"
  )
  if (is.null(explainer)) {
    return(cutoff)
  }
  share <- round(100 * explainer$compute_percentile_from_cutoff(value))
  percentile <- shiny::sliderInput(ns("percentile"), "Label the top % of rows positive:",
    min = 0,
    max = 100, value = share, step = 1, post = "%", width = "100%"
  )
  result <- build_two_columns(NULL, cutoff, NULL, percentile)
  return(result)
}
##########################################################################################
# MOD CUTOFF SERVER
##########################################################################################
#' @title Run the cutoff server
#' @description Runs the cutoff slider and returns the chosen cutoff; with an explainer it keeps the
#'   slider of the share of rows labeled positive in step with it.
#' @param id module id
#' @param explainer a `ClassifierExplainer` when the UI has the second slider; `NULL` otherwise
#' @param pos_label reactive of the positive class, or `NULL`
#' @return reactive of the cutoff
#' @importFrom shiny moduleServer observeEvent reactive updateSliderInput
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_cutoff_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(cutoff = 0.5, percentile = 50)
#'     session$setInputs(percentile = 20)
#'     session$returned()
#'   }
#' )
mod_cutoff_server <- function(id, explainer = NULL, pos_label = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    if (!is.null(explainer)) {
      # a value the server sends comes back as an input change: skip that one change, so the
      # two sliders do not keep moving each other
      skip <- new.env(parent = emptyenv())
      skip$cutoff <- FALSE
      skip$percentile <- FALSE
      shiny::observeEvent(list(input$cutoff, read_reactive(pos_label)),
        {
          if (isTRUE(skip$cutoff)) {
            skip$cutoff <- FALSE
            return()
          }
          share <- round(100 * explainer$compute_percentile_from_cutoff(
            input$cutoff,
            read_reactive(pos_label)
          ))
          if (!isTRUE(all.equal(share, input$percentile))) {
            skip$percentile <- TRUE
            shiny::updateSliderInput(session, "percentile", value = share)
          }
        },
        ignoreInit = TRUE
      )
      shiny::observeEvent(input$percentile,
        {
          if (isTRUE(skip$percentile)) {
            skip$percentile <- FALSE
            return()
          }
          cutoff <- explainer$compute_cutoff_from_percentile(
            input$percentile / 100,
            read_reactive(pos_label)
          )
          cutoff <- min(0.99, max(0.01, round(cutoff, 2)))
          if (!isTRUE(all.equal(cutoff, input$cutoff))) {
            skip$cutoff <- TRUE
            shiny::updateSliderInput(session, "cutoff", value = cutoff)
          }
        },
        ignoreInit = TRUE
      )
    }
    shiny::reactive(input$cutoff %||% 0.5)
  })
  return(result)
}

##########################################################################################
# BUILD FEATURES INPUT
##########################################################################################
#' @title Build the number of features input
#' @description Builds the "Number of features" input of several plots.
#' @param input_id id of the input
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param label label of the input
#' @return a shiny tag
#' @importFrom shiny numericInput
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' rexplainerdashboard:::build_features_input(
#'   input_id = "depth",
#'   explainer = explainer
#' )
build_features_input <- function(input_id, explainer, label = "Number of features:") {
  result <- shiny::numericInput(input_id, label,
    value = min(10, explainer$n_features), min = 1,
    max = explainer$n_features
  )
  return(result)
}
##########################################################################################
# BUILD FEATURE SELECT
##########################################################################################
#' @title Build a feature dropdown
#' @description Builds a dropdown of the features, the most important first.
#' @param input_id id of the input
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param label label of the dropdown
#' @param none put "None" first
#' @param selected the feature selected at the start; `NULL` for the first
#' @return a shiny tag
#' @importFrom shiny selectInput
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' rexplainerdashboard:::build_feature_select(
#'   input_id = "col",
#'   explainer = explainer,
#'   none = TRUE
#' )
build_feature_select <- function(input_id, explainer, label = "Feature:", none = FALSE, selected = NULL) {
  cols <- explainer$get_columns_ranked_by_shap()
  if (none) {
    cols <- c("None", cols)
  }
  result <- shiny::selectInput(input_id, label, choices = cols, selected = selected)
  return(result)
}

##########################################################################################
# BUILD CATS PANEL
##########################################################################################
#' @title Build a panel for categorical features
#' @description Builds a panel that is shown only while a categorical feature is chosen.
#' @details The browser shows or hides the panel at once, without asking the server.
#' @param ns namespace function of the module
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param inputs ids of the feature dropdowns that show the panel, without the namespace
#' @param ... content of the panel
#' @return a `shiny::conditionalPanel()`
#' @importFrom jsonlite toJSON
#' @importFrom shiny conditionalPanel
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' rexplainerdashboard:::build_cats_panel(
#'   ns = shiny::NS("dependence"), explainer = explainer,
#'   inputs = "col", shiny::p("Sex is chosen")
#' )
build_cats_panel <- function(ns, explainer, inputs, ...) {
  cats <- as.character(jsonlite::toJSON(as.character(explainer$cat_cols)))
  condition <- paste0(cats, ".indexOf(input.", inputs, ")>=0", collapse = "||")
  result <- shiny::conditionalPanel(condition, ..., ns = ns)
  return(result)
}
##########################################################################################
# BUILD CATS INPUTS
##########################################################################################
#' @title Build the inputs of the categories
#' @description Builds the inputs of the number and the order of the categories of a feature.
#' @param ns namespace function of the module
#' @param topx number of categories to start with
#' @param sort order to start with: "freq", "alphabet" or "shap"
#' @return a `shiny::fluidRow()`
#' @importFrom shiny numericInput
#' @keywords internal
#' @examples
#' rexplainerdashboard:::build_cats_inputs(
#'   ns = shiny::NS("dependence"),
#'   topx = 10,
#'   sort = "freq"
#' )
build_cats_inputs <- function(ns, topx = 10, sort = "freq") {
  topx_input <- shiny::numericInput(ns("cats_topx"), "Categories:", value = topx, min = 1)
  result <- build_two_columns(NULL, topx_input, NULL, build_cats_sort_input(ns("cats_sort"), sort))
  return(result)
}
##########################################################################################
# BUILD CATS SORT INPUT
##########################################################################################
#' @title Build the input of the order of the categories
#' @description Builds the dropdown of the order of the categories of a feature.
#' @param input_id id of the input
#' @param selected order to start with: "freq", "alphabet" or "shap"
#' @param shap offer the order by mean absolute SHAP value
#' @return a shiny tag
#' @importFrom shiny selectInput
#' @keywords internal
#' @examples
#' rexplainerdashboard:::build_cats_sort_input(
#'   input_id = "cats_sort",
#'   selected = "alphabet"
#' )
build_cats_sort_input <- function(input_id, selected = "freq", shap = TRUE) {
  choices <- c(
    "most frequent first" = "freq", "alphabetical" = "alphabet",
    "largest SHAP first" = "shap"
  )
  if (!shap) {
    choices <- choices[1:2]
  }
  result <- shiny::selectInput(input_id, "Sort categories:", choices = choices, selected = selected)
  return(result)
}
##########################################################################################
# BUILD MARK ROW INPUT
##########################################################################################
#' @title Build the input of a row to mark
#' @description Builds a dropdown of the row names, empty at the start, to mark one row in a plot.
#' @details The choices come from the server, with [fill_index_choices()]. The cross clears it.
#' @param input_id id of the input
#' @param label label of the dropdown
#' @return a shiny tag
#' @importFrom shiny selectizeInput
#' @keywords internal
#' @examples
#' rexplainerdashboard:::build_mark_row_input(input_id = "index")
build_mark_row_input <- function(input_id, label = "Mark a row:") {
  result <- shiny::selectizeInput(input_id, label,
    choices = NULL,
    options = list(placeholder = "None", plugins = list("remove_button"))
  )
  return(result)
}
##########################################################################################
# FILL INDEX CHOICES
##########################################################################################
#' @title Fill a dropdown with the row names
#' @description Sends the row names to a dropdown of rows, from the server, so it stays quick with
#'   many rows.
#' @param session shiny session of the module
#' @param input_id id of the dropdown
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param selected row name to select; `NULL` for none
#' @return `NULL`, invisibly
#' @importFrom shiny updateSelectizeInput
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' server <- function(input, output, session) {
#'   rexplainerdashboard:::fill_index_choices(
#'     session = session,
#'     input_id = "index",
#'     explainer = explainer
#'   )
#' }
fill_index_choices <- function(session, input_id, explainer, selected = NULL) {
  shiny::updateSelectizeInput(session, input_id,
    choices = explainer$get_index_list(), selected = selected,
    server = TRUE
  )
  return(invisible(NULL))
}
##########################################################################################
# READ MARK ROW
##########################################################################################
#' @title Read the row to mark
#' @description Reads the value of a dropdown of rows: `NULL` when it is empty.
#' @param value value of the input
#' @return row name, or `NULL`
#' @keywords internal
#' @examples
#' rexplainerdashboard:::read_mark_row(value = "")
read_mark_row <- function(value) {
  if (is.null(value) || !nzchar(value[1])) {
    return(NULL)
  }
  result <- value[1]
  return(result)
}
##########################################################################################
# READ TOPX
##########################################################################################
#' @title Read a number of categories
#' @description Reads the value of a "Categories" input: `NULL` (all categories) when it is empty
#'   or less than 1.
#' @param value value of the input
#' @return whole number, or `NULL`
#' @keywords internal
#' @examples
#' rexplainerdashboard:::read_topx(value = NA)
read_topx <- function(value) {
  if (!is.numeric(value) || length(value) != 1 || is.na(value) || value < 1) {
    return(NULL)
  }
  result <- as.integer(value)
  return(result)
}
