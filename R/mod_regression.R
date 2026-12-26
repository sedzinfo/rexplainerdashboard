# Regression performance Shiny modules

##########################################################################################
# MOD REGRESSION SUMMARY UI
##########################################################################################
#' @title Build the regression metrics UI
#' @description Builds the UI of the metrics table of a regression model.
#' @param id module id
#' @return a shiny tag
#' @importFrom shiny NS tableOutput
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' ui <- bslib::page_fluid(mod_regression_summary_ui(id = "summary"))
#' server <- function(input, output, session) {
#'   mod_regression_summary_server(id = "summary", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_regression_summary_ui <- function(id) {
  result <- shiny::tableOutput(shiny::NS(id, "table"))
  return(result)
}
##########################################################################################
# MOD REGRESSION SUMMARY SERVER
##########################################################################################
#' @title Run the regression metrics server
#' @description Runs the metrics table of a regression model.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @param show_metrics metrics to show, in order, and metrics of your own, see
#'   `RegressionExplainer$compute_metrics()`; `NULL` for all
#' @return nothing useful; the module fills `output$table`
#' @importFrom shiny moduleServer
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' args <- list(explainer = explainer, show_metrics = c("rmse", "r2"))
#' shiny::testServer(app = mod_regression_summary_server, args = args, expr = {
#'   # the table, as HTML
#'   html <- output$table
#' })
mod_regression_summary_server <- function(id, explainer, show_metrics = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    output$table <- render_table(explainer$report_metrics(show_metrics = show_metrics))
  })
  return(result)
}

##########################################################################################
# MOD PREDICTED VS ACTUAL UI
##########################################################################################
#' @title Build the predicted against observed UI
#' @description Builds the UI of the plot of the predicted against the observed values: log axes
#'   and a plot.
#' @param id module id
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny checkboxInput NS tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' ui <- bslib::page_fluid(mod_predicted_vs_actual_ui(id = "pva"))
#' server <- function(input, output, session) {
#'   mod_predicted_vs_actual_server(id = "pva", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_predicted_vs_actual_ui <- function(id) {
  ns <- shiny::NS(id)
  log_x <- shiny::checkboxInput(ns("log_x"), "Log scale for the observed values", value = FALSE)
  log_y <- shiny::checkboxInput(ns("log_y"), "Log scale for the predicted values", value = FALSE)
  result <- shiny::tagList(build_two_columns(NULL, log_x, NULL, log_y), plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD PREDICTED VS ACTUAL SERVER
##########################################################################################
#' @title Run the predicted against observed server
#' @description Runs the plot of the predicted against the observed values.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' shiny::testServer(
#'   app = mod_predicted_vs_actual_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(log_x = TRUE, log_y = FALSE)
#'     # the plot, as plotly JSON
#'     json <- output$plot
#'   }
#' )
mod_predicted_vs_actual_server <- function(id, explainer) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    output$plot <- render_figure({
      explainer$plot_predicted_vs_actual(log_x = isTRUE(input$log_x), log_y = isTRUE(input$log_y))
    })
  })
  return(result)
}

##########################################################################################
# MOD RESIDUALS UI
##########################################################################################
#' @title Build the residuals UI
#' @description Builds the UI of the residuals plot: two dropdowns and a plot.
#' @param id module id
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny NS selectInput tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' ui <- bslib::page_fluid(mod_residuals_ui(id = "residuals"))
#' server <- function(input, output, session) {
#'   mod_residuals_server(id = "residuals", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_residuals_ui <- function(id) {
  ns <- shiny::NS(id)
  vs_input <- shiny::selectInput(ns("vs"), "Residuals vs:", choices = c("predicted", "actual"))
  kind_input <- shiny::selectInput(ns("kind"), "Residuals type:",
    choices = c("difference", "ratio", "log-ratio")
  )
  result <- shiny::tagList(
    build_two_columns(NULL, vs_input, NULL, kind_input),
    plotly::plotlyOutput(ns("plot"))
  )
  return(result)
}
##########################################################################################
# MOD RESIDUALS SERVER
##########################################################################################
#' @title Run the residuals server
#' @description Runs the residuals plot against the predicted or the observed values.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer req
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' shiny::testServer(
#'   app = mod_residuals_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(vs = "actual", kind = "ratio")
#'     # the plot, as plotly JSON
#'     json <- output$plot
#'   }
#' )
mod_residuals_server <- function(id, explainer) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    output$plot <- render_figure({
      shiny::req(input$kind)
      explainer$plot_residuals(vs_actual = identical(input$vs, "actual"), residuals = input$kind)
    })
  })
  return(result)
}

##########################################################################################
# MOD REGRESSION VS COL UI
##########################################################################################
#' @title Build the values against a feature UI
#' @description Builds the UI of the plot of the observed, predicted or residual values against a
#'   feature.
#' @details "Winsor" leaves the lowest and the highest values off the y axis. A categorical feature
#'   also gets the number and the order of its categories, and whether to show every point.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny checkboxInput NS numericInput selectInput tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' ui <- bslib::page_fluid(
#'   mod_regression_vs_col_ui(id = "vscol", explainer = explainer)
#' )
#' server <- function(input, output, session) {
#'   mod_regression_vs_col_server(id = "vscol", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_regression_vs_col_ui <- function(id, explainer) {
  ns <- shiny::NS(id)
  displays <- if (is.null(explainer$y)) {
    "predicted"
  } else {
    c(
      "observed", "predicted", "difference", "ratio",
      "log-ratio"
    )
  }
  display_input <- shiny::selectInput(ns("display"), "Display:", choices = displays)
  winsor <- shiny::numericInput(ns("winsor"), "Winsor (% off each end of the y axis):",
    value = 0, min = 0,
    max = 49
  )
  points <- shiny::checkboxInput(ns("points"), "Show every point", value = TRUE)
  cats <- build_cats_panel(ns, explainer, "col", build_cats_inputs(ns), points)
  result <- shiny::tagList(
    build_two_columns(
      NULL, build_feature_select(ns("col"), explainer), NULL,
      display_input
    ),
    winsor, cats, plotly::plotlyOutput(ns("plot"))
  )
  return(result)
}
##########################################################################################
# MOD REGRESSION VS COL SERVER
##########################################################################################
#' @title Run the values against a feature server
#' @description Runs the plot of the observed, predicted or residual values against a feature.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer req
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' shiny::testServer(
#'   app = mod_regression_vs_col_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(
#'       col = "Sex",
#'       display = "observed",
#'       winsor = 2,
#'       cats_topx = 2,
#'       cats_sort = "freq"
#'     )
#'     # the plot, as plotly JSON
#'     json <- output$plot
#'   }
#' )
mod_regression_vs_col_server <- function(id, explainer) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    output$plot <- render_figure({
      shiny::req(input$col, input$display)
      winsor <- input$winsor
      winsor <- if (is.numeric(winsor) && length(winsor) == 1 && !is.na(winsor)) min(49, max(0, winsor)) else 0
      explainer$plot_y_vs_feature(input$col,
        display = input$display, points = !isFALSE(input$points),
        winsor = winsor, topx = read_topx(input$cats_topx),
        sort = input$cats_sort %||% "freq"
      )
    })
  })
  return(result)
}

##########################################################################################
# MOD REGRESSION PREDICTION SUMMARY UI
##########################################################################################
#' @title Build the predicted value UI
#' @description Builds the UI of the predicted value of one row: one large number, a table and the
#'   percentile of the prediction.
#' @param id module id
#' @return a shiny tag list
#' @importFrom shiny checkboxInput NS tableOutput tagList uiOutput
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' ui <- bslib::page_fluid(
#'   mod_regression_prediction_summary_ui(id = "prediction")
#' )
#' server <- function(input, output, session) {
#'   index <- shiny::reactive(explainer$get_index(idx = 3))
#'   mod_regression_prediction_summary_server(
#'     id = "prediction",
#'     explainer = explainer,
#'     index = index
#'   )
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_regression_prediction_summary_ui <- function(id) {
  ns <- shiny::NS(id)
  result <- shiny::tagList(
    shiny::uiOutput(ns("hero")), shiny::tableOutput(ns("table")),
    shiny::checkboxInput(ns("percentile"), "Show percentile", value = TRUE)
  )
  return(result)
}
##########################################################################################
# MOD REGRESSION PREDICTION SUMMARY SERVER
##########################################################################################
#' @title Run the predicted value server
#' @description Runs the predicted value of one row: the value, large, a table with the observed
#'   value and, if asked, the percentile of the prediction among all rows.
#' @param id module id
#' @param explainer a `RegressionExplainer`
#' @param index reactive of a row name; or give `X_row`
#' @param X_row reactive of a data frame with one row of encoded features
#' @return nothing useful; the module fills `output$hero` and `output$table`
#' @importFrom shiny moduleServer reactive renderUI req
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' args <- list(
#'   explainer = explainer,
#'   index = shiny::reactive(explainer$get_index(idx = 3))
#' )
#' shiny::testServer(
#'   app = mod_regression_prediction_summary_server,
#'   args = args,
#'   expr = {
#'     session$setInputs(percentile = TRUE)
#'     # the large number and the table, as HTML
#'     hero <- output$hero
#'     html <- output$table
#'   }
#' )
mod_regression_prediction_summary_server <- function(id, explainer, index = NULL, X_row = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    prediction <- shiny::reactive({
      idx <- read_reactive(index)
      xrow <- read_reactive(X_row)
      shiny::req(!is.null(idx) || !is.null(xrow))
      explainer$get_prediction_result_df(index = idx, X_row = xrow)
    })
    output$hero <- shiny::renderUI({
      df <- prediction()
      value <- trimws(paste(format(df$Predicted, big.mark = ","), explainer$units))
      note <- NULL
      if (!isFALSE(input$percentile)) {
        pct <- explainer$get_prediction_percentile(
          index = read_reactive(index),
          X_row = read_reactive(X_row)
        )
        note <- paste0("percentile among all predictions: ", round(100 * pct), "%")
      }
      build_hero_number(value, paste("predicted", explainer$target), note = note)
    })
    output$table <- render_table(prediction())
  })
  return(result)
}
