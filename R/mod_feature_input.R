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
#' rexplainerdashboard:::get_feature_input_id(
#'   col = "No_of_siblings_plus_spouses_on_board"
#' )
get_feature_input_id <- function(col) {
  result <- paste0("feat_", make.names(col))
  return(result)
}

##########################################################################################
# MOD FEATURE INPUT UI
##########################################################################################
#' @title Build the what-if inputs UI
#' @description Builds the UI of the what-if editor: an input per feature and a control to load the
#'   values of a row.
#' @details The features not shown (`input_features`, `hide_features`) keep inputs out of sight:
#'   the model needs every feature, so they take their values from the loaded row. A number input
#'   gets its lowest and highest value from the data, leaving out `na_fill`, or from
#'   `feature_input_ranges`, with the range under it; whole numbers step by 1, others by
#'   `10^-round`.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param n_cols number of columns of inputs
#' @param input_features features to show, in this order; `NULL` for all
#' @param hide_features features not to show
#' @param sort_features order of the features when `input_features` is `NULL`: "shap" (the most
#'   important first) or "alphabet"
#' @param fill_row_first fill the inputs row by row, the most important on the top row; `FALSE`
#'   fills them column by column
#' @param feature_input_ranges named list: numeric feature -> its lowest and highest value
#' @param round number of decimals of the ranges and of the step
#' @return a shiny tag list
#' @importFrom shiny actionButton column div fluidRow NS selectizeInput tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(mod_feature_input_ui(
#'   id = "features", explainer = explainer, n_cols = 3,
#'   hide_features = "Fare",
#'   feature_input_ranges = list(Age = c(0, 100))
#' ))
#' server <- function(input, output, session) {
#'   mod_feature_input_server(id = "features", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_feature_input_ui <- function(id, explainer, n_cols = 3, input_features = NULL, hide_features = NULL,
                                 sort_features = c("shap", "alphabet"), fill_row_first = TRUE,
                                 feature_input_ranges = NULL, round = 2) {
  ns <- shiny::NS(id)
  Xc <- explainer$X_cats
  shown <- get_input_features(explainer, input_features, hide_features, match.arg(sort_features))
  check_feature_input_ranges(explainer, feature_input_ranges)
  # every feature gets an input: the hidden ones still make up the row
  widgets <- lapply(names(Xc), function(col) {
    build_feature_input_widget(
      ns(get_feature_input_id(col)), col, Xc[[col]], explainer$na_fill,
      feature_input_ranges[[col]], round
    )
  })
  names(widgets) <- names(Xc)
  hidden <- unname(widgets[setdiff(names(Xc), shown)])
  widgets <- unname(widgets[shown])
  n_cols <- max(1, min(as.integer(n_cols), length(widgets)))
  if (fill_row_first) {
    grid <- build_widget_rows(widgets, n_cols)
  } else {
    per_col <- ceiling(length(widgets) / n_cols)
    grid <- shiny::fluidRow(lapply(
      seq_len(n_cols),
      function(i) build_widget_column(widgets, i, per_col, n_cols)
    ))
  }
  load_select <- shiny::selectizeInput(ns("load_index"), "Load values from observation:", choices = NULL)
  load_button <- shiny::actionButton(ns("load"), "Load", style = "margin-top:25px;")
  result <- shiny::tagList(
    shiny::fluidRow(shiny::column(6, load_select), shiny::column(2, load_button)),
    grid, shiny::div(style = "display: none;", hidden)
  )
  return(result)
}

##########################################################################################
# GET INPUT FEATURES
##########################################################################################
#' @title Get the features of the what-if inputs
#' @description Gets the features that get a visible what-if input, in their order.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param input_features features to show, in this order; `NULL` for all
#' @param hide_features features not to show
#' @param sort_features "shap" (the most important first) or "alphabet", when `input_features` is
#'   `NULL`
#' @return character vector of features
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' rexplainerdashboard:::get_input_features(
#'   explainer = explainer, hide_features = "Fare",
#'   sort_features = "alphabet"
#' )
get_input_features <- function(explainer, input_features = NULL, hide_features = NULL,
                               sort_features = "shap") {
  features <- names(explainer$X_cats)
  hide_features <- check_feature_names(hide_features, features, "hide_features")
  if (!is.null(input_features)) {
    shown <- check_feature_names(input_features, features, "input_features")
  } else if (identical(sort_features, "alphabet")) {
    shown <- sort(features)
  } else {
    shown <- explainer$get_columns_ranked_by_shap()
  }
  result <- setdiff(shown, hide_features)
  if (length(result) == 0) {
    stop("No what-if inputs are left after input_features and hide_features", call. = FALSE)
  }
  return(result)
}

##########################################################################################
# CHECK FEATURE NAMES
##########################################################################################
#' @title Check a list of feature names
#' @description Checks that feature names are known and given once, and stops with an error
#'   otherwise.
#' @param x feature names to check
#' @param features the features of the explainer
#' @param name name of the argument, for the error message
#' @return `x` as a character vector
#' @keywords internal
#' @examples
#' rexplainerdashboard:::check_feature_names(
#'   x = c("Age", "Fare"), features = c("Age", "Fare", "Sex"),
#'   name = "input_features"
#' )
check_feature_names <- function(x, features, name) {
  x <- as.character(x)
  if (anyDuplicated(x)) {
    stop(name, " has a feature twice", call. = FALSE)
  }
  unknown <- setdiff(x, features)
  if (length(unknown) > 0) {
    stop(name, " has unknown features: ", paste(unknown, collapse = ", "), call. = FALSE)
  }
  return(x)
}

##########################################################################################
# CHECK FEATURE INPUT RANGES
##########################################################################################
#' @title Check the ranges of the what-if inputs
#' @description Checks that `feature_input_ranges` gives numeric features a lowest and a highest
#'   value, and stops with an error otherwise.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param feature_input_ranges named list: numeric feature -> its lowest and highest value
#' @return `NULL`, invisibly
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' rexplainerdashboard:::check_feature_input_ranges(
#'   explainer = explainer,
#'   feature_input_ranges = list(Age = c(0, 100))
#' )
check_feature_input_ranges <- function(explainer, feature_input_ranges) {
  if (length(feature_input_ranges) == 0) {
    return(invisible(NULL))
  }
  if (!is.list(feature_input_ranges) || is.null(names(feature_input_ranges))) {
    stop("feature_input_ranges must be a named list: feature -> c(lowest,highest)", call. = FALSE)
  }
  for (col in names(feature_input_ranges)) {
    if (!is.numeric(explainer$X_cats[[col]])) {
      stop("feature_input_ranges: ", col, " is not a numeric feature", call. = FALSE)
    }
    rng <- feature_input_ranges[[col]]
    if (!is.numeric(rng) || length(rng) != 2 || anyNA(rng) || rng[1] > rng[2]) {
      stop("feature_input_ranges: ", col, " needs c(lowest,highest)", call. = FALSE)
    }
  }
  return(invisible(NULL))
}

##########################################################################################
# BUILD FEATURE INPUT WIDGET
##########################################################################################
#' @title Build the input of a feature
#' @description Builds the what-if input of one feature: a number that starts at the median, or a
#'   dropdown of the levels of a category.
#' @details The median and the range leave out the `na_fill` value. The range goes under the
#'   number. The dropdown offers the levels that occur, since a model may not know a level that no
#'   row has. A category with missing values, such as a one-hot group with rows that have none of
#'   its columns set, also offers "NA".
#' @param input_id id of the input
#' @param col feature name, the label of the input
#' @param v values of the feature
#' @param na_fill value that stands for a missing value
#' @param range lowest and highest value of a number; `NULL` for those of the data
#' @param round number of decimals of the range and of the step
#' @return a shiny tag
#' @importFrom htmltools tagAppendChild
#' @importFrom shiny div numericInput selectInput
#' @importFrom stats median
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' rexplainerdashboard:::build_feature_input_widget(
#'   input_id = "feat_Age", col = "Age",
#'   v = explainer$X_cats$Age, na_fill = -999
#' )
build_feature_input_widget <- function(input_id, col, v, na_fill = NULL, range = NULL, round = 2) {
  if (is.numeric(v)) {
    ok <- !is.na(v)
    if (!is.null(na_fill)) {
      ok <- ok & v != na_fill
    }
    x <- v[ok]
    whole <- length(x) > 0 && all(x == base::round(x))
    rng <- if (length(x) > 0) base::round(base::range(x), round)
    if (!is.null(range)) {
      rng <- as.numeric(range)
    }
    start <- if (length(x) > 0) stats::median(x) else 0
    if (!whole) {
      start <- base::round(start, round)
    }
    input <- shiny::numericInput(input_id, col,
      value = start, min = rng[1] %||% NA, max = rng[2] %||% NA,
      step = if (whole) 1 else 10^(-round)
    )
    if (length(rng) == 2) {
      input <- htmltools::tagAppendChild(input, shiny::div(
        class = "form-text",
        paste("Range:", rng[1], "to", rng[2])
      ))
    }
    return(input)
  }
  lv <- levels(droplevels(as.factor(v)))
  if (anyNA(v)) {
    lv <- c(lv, "NA")
  }
  result <- shiny::selectInput(input_id, col, choices = lv, selected = lv[1])
  return(result)
}

##########################################################################################
# BUILD WIDGET ROWS
##########################################################################################
#' @title Build rows of inputs
#' @description Builds the what-if inputs row by row, `n_cols` inputs per row.
#' @param widgets list of inputs
#' @param n_cols number of inputs per row
#' @return a shiny tag list of `shiny::fluidRow()`
#' @importFrom shiny column fluidRow tagList
#' @keywords internal
#' @examples
#' widgets <- list(
#'   shiny::numericInput(inputId = "a", label = "a", value = 1),
#'   shiny::numericInput(inputId = "b", label = "b", value = 2),
#'   shiny::numericInput(inputId = "c", label = "c", value = 3)
#' )
#' rexplainerdashboard:::build_widget_rows(widgets = widgets, n_cols = 2)
build_widget_rows <- function(widgets, n_cols) {
  starts <- seq(1, length(widgets), by = n_cols)
  rows <- lapply(starts, function(s) {
    part <- widgets[s:min(s + n_cols - 1, length(widgets))]
    shiny::fluidRow(lapply(part, function(w) shiny::column(12 %/% n_cols, w)))
  })
  result <- shiny::tagList(rows)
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
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_feature_input_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(
#'       feat_Age = 30,
#'       feat_PassengerClass = 1,
#'       feat_Fare = 50,
#'       feat_Sex = "female",
#'       feat_No_of_siblings_plus_spouses_on_board = 0
#'     )
#'     session$returned()
#'   }
#' )
mod_feature_input_server <- function(id, explainer, load_from = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    cols <- names(explainer$X_cats)
    shiny::updateSelectizeInput(session, "load_index", choices = explainer$get_index_list(), server = TRUE)
    shiny::observeEvent(input$load, {
      shiny::req(input$load_index)
      fill_feature_inputs(session, explainer, input$load_index)
    })
    if (!is.null(load_from)) {
      shiny::observeEvent(load_from(), {
        shiny::req(load_from())
        fill_feature_inputs(session, explainer, load_from())
      })
    }
    shiny::reactive({
      shiny::req(length(cols) > 0)
      vals <- stats::setNames(lapply(cols, function(col) input[[get_feature_input_id(col)]]), cols)
      shiny::req(!any(vapply(vals, is.null, logical(1))))
      expand_cats_row(as.data.frame(vals, stringsAsFactors = FALSE, check.names = FALSE), explainer)
    })
  })
  return(result)
}

##########################################################################################
# FILL FEATURE INPUTS
##########################################################################################
#' @title Fill the what-if inputs
#' @description Puts the values of a stored row into the what-if inputs.
#' @details A missing category selects "NA".
#' @param session shiny session of the what-if module
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param index row name
#' @return `NULL`, invisibly
#' @importFrom shiny updateNumericInput updateSelectInput
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_feature_input_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     rexplainerdashboard:::fill_feature_inputs(
#'       session = session,
#'       explainer = explainer,
#'       index = explainer$get_index(idx = 3)
#'     )
#'   }
#' )
fill_feature_inputs <- function(session, explainer, index) {
  row <- explainer$get_X_cats_row(index = index)
  for (col in names(row)) {
    v <- row[[col]][1]
    if (is.numeric(explainer$X_cats[[col]])) {
      shiny::updateNumericInput(session, get_feature_input_id(col), value = v)
    } else {
      shiny::updateSelectInput(session, get_feature_input_id(col),
        selected = if (is.na(v)) "NA" else as.character(v)
      )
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
#' @details An emptied number input (`NA`) becomes the `na_fill` value, and "NA" in a dropdown a
#'   missing value. A factor keeps its levels and a logical column stays logical.
#' @param row_cats data frame with one row, one-hot groups merged
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return data frame with one row and the columns of `explainer$X`
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' row <- explainer$get_X_cats_row(index = explainer$get_index(idx = 3))
#' rexplainerdashboard:::expand_cats_row(row_cats = row, explainer = explainer)
expand_cats_row <- function(row_cats, explainer) {
  out <- explainer$X[1, , drop = FALSE]
  rownames(out) <- "what-if"
  for (col in names(row_cats)) {
    v <- row_cats[[col]][1]
    if (col %in% names(explainer$cats)) {
      out <- set_feature_value(out, col, as.character(v), explainer$cats)
    } else if (col %in% names(out)) {
      if (is.numeric(explainer$X[[col]])) {
        v <- suppressWarnings(as.numeric(v))
        out[[col]] <- if (is.na(v)) explainer$na_fill else v
      } else {
        if (identical(as.character(v), "NA")) {
          v <- NA
        }
        out <- set_feature_value(out, col, v, explainer$cats)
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
#' widgets <- list(
#'   shiny::numericInput(inputId = "a", label = "a", value = 1),
#'   shiny::numericInput(inputId = "b", label = "b", value = 2)
#' )
#' rexplainerdashboard:::build_widget_column(
#'   widgets = widgets,
#'   i = 1,
#'   per_col = 1,
#'   n_cols = 2
#' )
build_widget_column <- function(widgets, i, per_col, n_cols) {
  lo <- (i - 1) * per_col + 1
  hi <- min(i * per_col, length(widgets))
  if (lo > hi) {
    return(shiny::column(12 %/% n_cols))
  }
  result <- shiny::column(12 %/% n_cols, widgets[lo:hi])
  return(result)
}
