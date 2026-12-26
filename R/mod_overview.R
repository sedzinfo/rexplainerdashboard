# Overview Shiny modules: importances, feature descriptions, partial dependence

##########################################################################################
# MOD IMPORTANCES UI
##########################################################################################
#' @title Build the importances UI
#' @description Builds the UI of the feature importances: the kind of importance, the number of
#'   features and a plot.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param no_permutations offer only the SHAP importances, so the permutation importances, which
#'   take long for large data, are never computed
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny NS selectInput tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(
#'   mod_importances_ui(id = "importances", explainer = explainer)
#' )
#' server <- function(input, output, session) {
#'   mod_importances_server(id = "importances", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_importances_ui <- function(id, explainer, no_permutations = FALSE) {
  ns <- shiny::NS(id)
  kinds <- if (is.null(explainer$y) || no_permutations) "shap" else c("shap", "permutation")
  kind_input <- shiny::selectInput(ns("kind"), "Importance type:", choices = kinds)
  result <- shiny::tagList(
    build_two_columns(
      NULL, kind_input, NULL,
      build_features_input(ns("depth"), explainer)
    ),
    plotly::plotlyOutput(ns("plot"))
  )
  return(result)
}
##########################################################################################
# MOD IMPORTANCES SERVER
##########################################################################################
#' @title Run the importances server
#' @description Runs the feature importances plot: SHAP or permutation importances.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer req
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_importances_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(kind = "permutation", depth = 5)
#'     # the plot, as plotly JSON
#'     json <- output$plot
#'   }
#' )
mod_importances_server <- function(id, explainer, pos_label = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    output$plot <- render_figure({
      shiny::req(input$kind, input$depth)
      explainer$plot_importances(
        kind = input$kind, topx = input$depth,
        pos_label = read_reactive(pos_label)
      )
    })
  })
  return(result)
}

##########################################################################################
# MOD FEATURE DESCRIPTIONS UI
##########################################################################################
#' @title Build the feature descriptions UI
#' @description Builds the UI of the table of feature descriptions, with its order.
#' @param id module id
#' @return a shiny tag list
#' @importFrom shiny NS selectInput tableOutput tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(mod_feature_descriptions_ui(id = "descriptions"))
#' server <- function(input, output, session) {
#'   mod_feature_descriptions_server(id = "descriptions", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_feature_descriptions_ui <- function(id) {
  ns <- shiny::NS(id)
  result <- shiny::tagList(
    shiny::selectInput(ns("sort"), "Sort by:", choices = c("alphabet", "shap")),
    shiny::tableOutput(ns("table"))
  )
  return(result)
}
##########################################################################################
# MOD FEATURE DESCRIPTIONS SERVER
##########################################################################################
#' @title Run the feature descriptions server
#' @description Runs the table of feature descriptions, by name or by importance.
#' @details A long feature name may break after each "_", so the table fits on a phone.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @return nothing useful; the module fills `output$table`
#' @importFrom htmltools htmlEscape
#' @importFrom shiny moduleServer
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_feature_descriptions_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(sort = "shap")
#'     # the table, as HTML
#'     html <- output$table
#'   }
#' )
mod_feature_descriptions_server <- function(id, explainer, pos_label = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    output$table <- render_table(
      {
        df <- explainer$get_descriptions_df(
          sort = input$sort %||% "alphabet",
          pos_label = read_reactive(pos_label)
        )
        # <wbr> marks where a long name may break; the text is escaped here, since the table
        # keeps HTML
        df$Feature <- gsub("_", "_<wbr>", htmltools::htmlEscape(df$Feature), fixed = TRUE)
        df$Description <- htmltools::htmlEscape(df$Description)
        df
      },
      html = TRUE
    )
  })
  return(result)
}

##########################################################################################
# MOD PDP UI
##########################################################################################
#' @title Build the partial dependence UI
#' @description Builds the UI of the partial dependence plot: a feature, the sample size, the
#'   number of grid points, the number of lines of single rows and a plot.
#' @details "Leave out missing values" drops the `na_fill` value from the grid and its rows from
#'   the lines. A categorical feature also gets the order of its categories.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny checkboxInput column fluidRow NS numericInput tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(mod_pdp_ui(id = "pdp", explainer = explainer))
#' server <- function(input, output, session) {
#'   index <- shiny::reactive(explainer$get_index(idx = 3))
#'   mod_pdp_server(id = "pdp", explainer = explainer, index = index)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_pdp_ui <- function(id, explainer) {
  ns <- shiny::NS(id)
  sample_input <- shiny::numericInput(ns("sample"), "Sample size:",
    value = min(300, nrow(explainer$X)),
    min = 10, max = nrow(explainer$X)
  )
  grid_input <- shiny::numericInput(ns("gridpoints"), "Grid points:", value = 10, min = 3, max = 30)
  ice_input <- shiny::numericInput(ns("n_ice"), "Lines of single rows:",
    value = min(100, nrow(explainer$X)), min = 0, max = nrow(explainer$X)
  )
  drop_na <- shiny::checkboxInput(ns("drop_na"), "Leave out missing values", value = TRUE)
  controls <- shiny::fluidRow(
    shiny::column(6, build_feature_select(ns("col"), explainer)),
    shiny::column(3, sample_input), shiny::column(3, grid_input)
  )
  more <- shiny::fluidRow(shiny::column(6, ice_input), shiny::column(6, drop_na))
  cats <- build_cats_panel(ns, explainer, "col", build_cats_sort_input(ns("cats_sort"), shap = FALSE))
  result <- shiny::tagList(controls, more, cats, plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD PDP SERVER
##########################################################################################
#' @title Run the partial dependence server
#' @description Runs the partial dependence plot, with the line of one row in orange.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param index reactive of a row name; or give `X_row`
#' @param X_row reactive of a data frame with one row of encoded features, such as the one of
#'   [mod_feature_input_server()]
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer req
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' args <- list(
#'   explainer = explainer,
#'   index = shiny::reactive(explainer$get_index(idx = 3))
#' )
#' shiny::testServer(app = mod_pdp_server, args = args, expr = {
#'   session$setInputs(
#'     col = "Age",
#'     sample = 50,
#'     gridpoints = 5,
#'     n_ice = 20,
#'     drop_na = TRUE
#'   )
#'   # the plot, as plotly JSON
#'   json <- output$plot
#' })
mod_pdp_server <- function(id, explainer, index = NULL, X_row = NULL, pos_label = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    output$plot <- render_figure({
      shiny::req(input$col, input$sample, input$gridpoints)
      n_ice <- input$n_ice
      n_ice <- if (is.numeric(n_ice) && length(n_ice) == 1 && !is.na(n_ice)) max(0, n_ice) else 100
      explainer$plot_pdp(input$col,
        index = read_reactive(index), X_row = read_reactive(X_row),
        sample = input$sample, n_grid_points = input$gridpoints,
        pos_label = read_reactive(pos_label), sort = input$cats_sort %||% "freq",
        drop_na = !isFALSE(input$drop_na), n_ice = n_ice
      )
    })
  })
  return(result)
}
