# SHAP Shiny modules: summary, dependence, contributions
#
# `mod_shap_summary_server()` and `mod_shap_dependence_server()` replicate
# the Python library's `ShapSummaryDependenceConnector`: clicking a point
# (detailed mode) or bar (aggregate mode) in the summary plot updates which
# feature/observation the dependence plot shows - via
# `plotly::event_data("plotly_click", source=)` reading `customdata`
# (packed as `"feature::index"`) rather than parsing hover text.

##########################################################################################
# MOD SHAP SUMMARY UI
##########################################################################################
#' @title Build the SHAP summary UI
#' @description Builds the UI of the SHAP summary: the summary type, the number of features and a
#'   plot.
#' @details The detailed summary also offers a row to mark in every feature.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny conditionalPanel NS selectInput tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(
#'   mod_shap_summary_ui(id = "summary", explainer = explainer)
#' )
#' server <- function(input, output, session) {
#'   mod_shap_summary_server(id = "summary", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_shap_summary_ui <- function(id, explainer) {
  ns <- shiny::NS(id)
  type_input <- shiny::selectInput(ns("summary_type"), "Summary type:",
    choices = c("aggregate", "detailed")
  )
  mark <- shiny::conditionalPanel("input.summary_type=='detailed'",
    build_mark_row_input(ns("index")),
    ns = ns
  )
  result <- shiny::tagList(
    build_two_columns(
      NULL, type_input, NULL,
      build_features_input(ns("depth"), explainer)
    ),
    mark, plotly::plotlyOutput(ns("plot"))
  )
  return(result)
}
##########################################################################################
# MOD SHAP SUMMARY SERVER
##########################################################################################
#' @title Run the SHAP summary server
#' @description Runs the SHAP summary, as bars of the mean absolute SHAP values or as a dot per row,
#'   and returns the last click.
#' @details It replaces the `ShapSummaryDependenceConnector` of the Python library: a click on a
#'   bar or a dot tells [mod_shap_dependence_server()] which feature and row to show.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @return reactive of `list(feature=,index=)` of the last click; `index` is `NULL` for a bar
#' @importFrom shiny moduleServer reactive reactiveVal req
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_shap_summary_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(
#'       summary_type = "detailed",
#'       depth = 5,
#'       index = explainer$get_index(idx = 3)
#'     )
#'     # the plot, as plotly JSON
#'     json <- output$plot
#'   }
#' )
mod_shap_summary_server <- function(id, explainer, pos_label = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    src <- session$ns("plot")
    drawn <- shiny::reactiveVal(FALSE)
    fill_index_choices(session, "index", explainer)
    output$plot <- render_figure({
      shiny::req(input$depth)
      on.exit(drawn(TRUE), add = TRUE)
      explainer$plot_shap_summary(
        topx = input$depth,
        detailed = identical(input$summary_type, "detailed"),
        pos_label = read_reactive(pos_label),
        highlight_index = read_mark_row(input$index), source = src
      )
    })
    shiny::reactive({
      shiny::req(drawn())
      ed <- get_plot_click(src, session)
      shiny::req(ed)
      parse_click(ed$customdata)
    })
  })
  return(result)
}

##########################################################################################
# GET PLOT CLICK
##########################################################################################
#' @title Get the last click on a plot
#' @description Gets the last click on the plotly plot of a source id.
#' @details Read it only once the plot has been drawn: plotly warns, after the flush, about a click
#'   source whose plot does not exist yet, which is the case for every plot on a tab that has not
#'   been opened.
#' @param source plotly source id of the plot
#' @param session shiny session
#' @return data frame of the clicked point, or `NULL` before a click
#' @importFrom plotly event_data
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_shap_summary_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(summary_type = "aggregate", depth = 5)
#'     json <- output$plot
#'     rexplainerdashboard:::get_plot_click(
#'       source = session$ns("plot"),
#'       session = session
#'     )
#'   }
#' )
get_plot_click <- function(source, session) {
  result <- plotly::event_data("plotly_click", source = source, session = session)
  return(result)
}

##########################################################################################
# PARSE CLICK
##########################################################################################
#' @title Parse a clicked point
#' @description Gets the feature and the row of a clicked point from its `customdata`.
#' @details The dots of the SHAP summary hold "feature::index", the bars of the importances only
#'   the feature.
#' @param customdata `customdata` of the clicked point
#' @return list with `feature` and `index`; `index` is `NULL` for a bar
#' @keywords internal
#' @examples
#' rexplainerdashboard:::parse_click(
#'   customdata = "Age::Palsson, Master. Gosta Leonard"
#' )
#' rexplainerdashboard:::parse_click(customdata = "Age")
parse_click <- function(customdata) {
  cd <- as.character(customdata)[1]
  if (grepl("::", cd, fixed = TRUE)) {
    parts <- strsplit(cd, "::", fixed = TRUE)[[1]]
    return(list(feature = parts[1], index = paste(parts[-1], collapse = "::")))
  }
  result <- list(feature = cd, index = NULL)
  return(result)
}

##########################################################################################
# MOD SHAP DEPENDENCE UI
##########################################################################################
#' @title Build the SHAP dependence UI
#' @description Builds the UI of the SHAP dependence plot: a feature, a feature for the color, a row
#'   to mark, the outliers and a plot.
#' @details "Leave out outliers" drops the rows whose numeric feature, or color feature, lies more
#'   than 1.5 times the interquartile range beyond the quartiles. A categorical feature also gets
#'   the number and the order of its categories.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny checkboxInput NS tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(
#'   mod_shap_dependence_ui(id = "dependence", explainer = explainer)
#' )
#' server <- function(input, output, session) {
#'   mod_shap_dependence_server(id = "dependence", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_shap_dependence_ui <- function(id, explainer) {
  ns <- shiny::NS(id)
  color_input <- build_feature_select(ns("color_col"), explainer, "Color by:", none = TRUE)
  outliers <- shiny::checkboxInput(ns("remove_outliers"), "Leave out outliers", value = FALSE)
  result <- shiny::tagList(
    build_two_columns(
      NULL, build_feature_select(ns("col"), explainer), NULL,
      color_input
    ),
    build_two_columns(NULL, build_mark_row_input(ns("index")), NULL, outliers),
    build_cats_panel(ns, explainer, "col", build_cats_inputs(ns)),
    plotly::plotlyOutput(ns("plot"))
  )
  return(result)
}
##########################################################################################
# MOD SHAP DEPENDENCE SERVER
##########################################################################################
#' @title Run the SHAP dependence server
#' @description Runs the SHAP dependence plot of a feature; a click in the SHAP summary picks the
#'   feature, the color and the row to mark.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @param click reactive of `list(feature=,index=)` from [mod_shap_summary_server()], or `NULL`
#' @return nothing useful; the module fills `output$plot`
#' @importFrom shiny moduleServer observeEvent req updateSelectInput
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shiny::testServer(
#'   app = mod_shap_dependence_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(col = "Age", color_col = "Sex", remove_outliers = TRUE)
#'     # the plot, as plotly JSON
#'     json <- output$plot
#'   }
#' )
mod_shap_dependence_server <- function(id, explainer, pos_label = NULL, click = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    fill_index_choices(session, "index", explainer)
    if (!is.null(click)) {
      shiny::observeEvent(click(), {
        sel <- click()
        if (!is.null(sel$feature) && sel$feature %in% names(explainer$X_cats)) {
          shiny::updateSelectInput(session, "col", selected = sel$feature)
          top <- explainer$get_top_shap_interactions(sel$feature,
            topx = 1,
            pos_label = read_reactive(pos_label)
          )
          shiny::updateSelectInput(session, "color_col", selected = if (length(top)) top else "None")
        }
        if (!is.null(sel$index)) {
          fill_index_choices(session, "index", explainer, selected = sel$index)
        }
      })
    }
    output$plot <- render_figure({
      shiny::req(input$col)
      no_color <- is.null(input$color_col) || identical(input$color_col, "None")
      color_col <- if (no_color) NULL else input$color_col
      explainer$plot_dependence(input$col,
        color_col = color_col,
        highlight_index = read_mark_row(input$index),
        pos_label = read_reactive(pos_label),
        topx = read_topx(input$cats_topx), sort = input$cats_sort %||% "freq",
        remove_outliers = isTRUE(input$remove_outliers)
      )
    })
  })
  return(result)
}

##########################################################################################
# MOD CONTRIBUTIONS GRAPH UI
##########################################################################################
#' @title Build the contributions plot UI
#' @description Builds the UI of the contributions to one prediction: the number of features, the
#'   order, the direction of the bars and a plot.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param orientation bars to start with: "horizontal" or "vertical"
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny column fluidRow NS selectInput tagList
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(mod_contributions_graph_ui(
#'   id = "contrib", explainer = explainer,
#'   orientation = "vertical"
#' ))
#' server <- function(input, output, session) {
#'   index <- shiny::reactive(explainer$get_index(idx = 3))
#'   mod_contributions_graph_server(
#'     id = "contrib",
#'     explainer = explainer,
#'     index = index
#'   )
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_contributions_graph_ui <- function(id, explainer, orientation = c("horizontal", "vertical")) {
  ns <- shiny::NS(id)
  sort_input <- shiny::selectInput(ns("sort"), "Sort:",
    choices = c("abs", "high-to-low", "low-to-high", "importance")
  )
  orientation_input <- shiny::selectInput(ns("orientation"), "Bars:",
    choices = c("horizontal", "vertical"),
    selected = match.arg(orientation)
  )
  controls <- shiny::fluidRow(
    shiny::column(4, build_features_input(ns("depth"), explainer)),
    shiny::column(4, sort_input), shiny::column(4, orientation_input)
  )
  result <- shiny::tagList(controls, plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD CONTRIBUTIONS GRAPH SERVER
##########################################################################################
#' @title Run the contributions plot server
#' @description Runs the waterfall of the contributions of the features to one prediction.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param index reactive of a row name; or give `X_row`
#' @param X_row reactive of a data frame with one row of encoded features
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
#' shiny::testServer(app = mod_contributions_graph_server, args = args, expr = {
#'   session$setInputs(depth = 4, sort = "abs", orientation = "vertical")
#'   # the plot, as plotly JSON
#'   json <- output$plot
#' })
mod_contributions_graph_server <- function(id, explainer, index = NULL, X_row = NULL, pos_label = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    output$plot <- render_figure({
      idx <- read_reactive(index)
      xrow <- read_reactive(X_row)
      shiny::req(!is.null(idx) || !is.null(xrow), input$depth)
      explainer$plot_contributions(
        index = idx, X_row = xrow, topx = input$depth, sort = input$sort %||% "abs",
        pos_label = read_reactive(pos_label),
        orientation = input$orientation %||% "horizontal"
      )
    })
  })
  return(result)
}

##########################################################################################
# MOD CONTRIBUTIONS TABLE UI
##########################################################################################
#' @title Build the contributions table UI
#' @description Builds the UI of the contributions to one prediction as a table.
#' @param id module id
#' @return a shiny tag
#' @importFrom shiny NS tableOutput
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(mod_contributions_table_ui(id = "contrib"))
#' server <- function(input, output, session) {
#'   index <- shiny::reactive(explainer$get_index(idx = 3))
#'   mod_contributions_table_server(
#'     id = "contrib",
#'     explainer = explainer,
#'     index = index
#'   )
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_contributions_table_ui <- function(id) {
  result <- shiny::tableOutput(shiny::NS(id, "table"))
  return(result)
}
##########################################################################################
# MOD CONTRIBUTIONS TABLE SERVER
##########################################################################################
#' @title Run the contributions table server
#' @description Runs the table of the contributions of the features to one prediction.
#' @param id module id
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param index reactive of a row name; or give `X_row`
#' @param X_row reactive of a data frame with one row of encoded features
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @return nothing useful; the module fills `output$table`
#' @importFrom shiny moduleServer req
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' args <- list(
#'   explainer = explainer,
#'   index = shiny::reactive(explainer$get_index(idx = 3))
#' )
#' shiny::testServer(app = mod_contributions_table_server, args = args, expr = {
#'   # the table, as HTML
#'   html <- output$table
#' })
mod_contributions_table_server <- function(id, explainer, index = NULL, X_row = NULL, pos_label = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    output$table <- render_table({
      idx <- read_reactive(index)
      xrow <- read_reactive(X_row)
      shiny::req(!is.null(idx) || !is.null(xrow))
      explainer$get_contrib_summary_df(index = idx, X_row = xrow, pos_label = read_reactive(pos_label))
    })
  })
  return(result)
}

##########################################################################################
# MOD INTERACTION SUMMARY UI
##########################################################################################
#' @title Build the interaction summary UI
#' @description Builds the UI of the SHAP interaction summary of one feature: the feature, the
#'   summary type, the number of features and a plot.
#' @details The detailed summary also offers a row to mark in every feature.
#' @param id module id
#' @param explainer an explainer of an xgboost, ranger or randomForest model
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny column conditionalPanel fluidRow NS selectInput tagList
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' ui <- bslib::page_fluid(
#'   mod_interaction_summary_ui(id = "summary", explainer = explainer)
#' )
#' server <- function(input, output, session) {
#'   mod_interaction_summary_server(id = "summary", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_interaction_summary_ui <- function(id, explainer) {
  ns <- shiny::NS(id)
  type_input <- shiny::selectInput(ns("summary_type"), "Summary type:",
    choices = c("aggregate", "detailed")
  )
  controls <- shiny::fluidRow(
    shiny::column(6, build_feature_select(ns("col"), explainer)),
    shiny::column(3, type_input),
    shiny::column(
      3,
      build_features_input(ns("depth"), explainer, "Features:")
    )
  )
  mark <- shiny::conditionalPanel("input.summary_type=='detailed'",
    build_mark_row_input(ns("index")),
    ns = ns
  )
  result <- shiny::tagList(controls, mark, plotly::plotlyOutput(ns("plot")))
  return(result)
}
##########################################################################################
# MOD INTERACTION SUMMARY SERVER
##########################################################################################
#' @title Run the interaction summary server
#' @description Runs the SHAP interaction summary of one feature, as bars or as dots, and returns
#'   the selection.
#' @param id module id
#' @param explainer an explainer of an xgboost, ranger or randomForest model
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @return reactive of `list(col=,feature=,index=)`: the chosen feature and the feature and row of
#'   the last click
#' @importFrom shiny moduleServer reactive reactiveVal req
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' shiny::testServer(
#'   app = mod_interaction_summary_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(
#'       col = "Sex",
#'       summary_type = "detailed",
#'       depth = 4,
#'       index = explainer$get_index(idx = 3)
#'     )
#'     # the plot, as plotly JSON
#'     json <- output$plot
#'   }
#' )
mod_interaction_summary_server <- function(id, explainer, pos_label = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    src <- session$ns("plot")
    drawn <- shiny::reactiveVal(FALSE)
    fill_index_choices(session, "index", explainer)
    output$plot <- render_figure({
      shiny::req(input$col, input$depth)
      on.exit(drawn(TRUE), add = TRUE)
      explainer$plot_interactions(input$col,
        topx = input$depth, pos_label = read_reactive(pos_label),
        detailed = identical(input$summary_type, "detailed"),
        highlight_index = read_mark_row(input$index), source = src
      )
    })
    shiny::reactive({
      ed <- if (drawn()) get_plot_click(src, session)
      sel <- if (is.null(ed)) list(feature = NULL, index = NULL) else parse_click(ed$customdata)
      c(list(col = input$col), sel)
    })
  })
  return(result)
}

##########################################################################################
# MOD INTERACTION DEPENDENCE UI
##########################################################################################
#' @title Build the interaction dependence UI
#' @description Builds the UI of the SHAP interaction dependence plots: two features, a row to
#'   mark, the outliers and two plots.
#' @details The first plot shows the interaction against the first feature, the second plot against
#'   the other feature. "Leave out outliers" drops the rows whose numeric features lie more than 1.5
#'   times the interquartile range beyond the quartiles. A categorical feature also gets the number
#'   and the order of its categories.
#' @param id module id
#' @param explainer an explainer of an xgboost, ranger or randomForest model
#' @return a shiny tag list
#' @importFrom plotly plotlyOutput
#' @importFrom shiny checkboxInput NS tagList
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' ui <- bslib::page_fluid(
#'   mod_interaction_dependence_ui(id = "dependence", explainer = explainer)
#' )
#' server <- function(input, output, session) {
#'   mod_interaction_dependence_server(id = "dependence", explainer = explainer)
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
mod_interaction_dependence_ui <- function(id, explainer) {
  ns <- shiny::NS(id)
  cols <- explainer$get_columns_ranked_by_shap()
  second <- build_feature_select(ns("interact_col"), explainer, "Interaction with:",
    selected = cols[min(2, length(cols))]
  )
  outliers <- shiny::checkboxInput(ns("remove_outliers"), "Leave out outliers", value = FALSE)
  result <- shiny::tagList(
    build_two_columns(
      NULL, build_feature_select(ns("col"), explainer), NULL,
      second
    ),
    build_two_columns(NULL, build_mark_row_input(ns("index")), NULL, outliers),
    build_cats_panel(
      ns, explainer, c("col", "interact_col"),
      build_cats_inputs(ns)
    ),
    plotly::plotlyOutput(ns("plot")), plotly::plotlyOutput(ns("plot_reverse"))
  )
  return(result)
}
##########################################################################################
# MOD INTERACTION DEPENDENCE SERVER
##########################################################################################
#' @title Run the interaction dependence server
#' @description Runs the SHAP interaction dependence plots of a pair of features, in both
#'   directions; a selection in the interaction summary picks the pair and the row to mark.
#' @param id module id
#' @param explainer an explainer of an xgboost, ranger or randomForest model
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @param selection reactive of `list(col=,feature=,index=)` from
#'   [mod_interaction_summary_server()], or `NULL`
#' @return nothing useful; the module fills `output$plot` and `output$plot_reverse`
#' @importFrom shiny moduleServer observeEvent reactive req updateSelectInput
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' shiny::testServer(
#'   app = mod_interaction_dependence_server,
#'   args = list(explainer = explainer),
#'   expr = {
#'     session$setInputs(
#'       col = "Age",
#'       interact_col = "Sex",
#'       remove_outliers = TRUE
#'     )
#'     # the plots, as plotly JSON
#'     json <- output$plot
#'     json_reverse <- output$plot_reverse
#'   }
#' )
mod_interaction_dependence_server <- function(id, explainer, pos_label = NULL, selection = NULL) {
  result <- shiny::moduleServer(id, function(input, output, session) {
    fill_index_choices(session, "index", explainer)
    if (!is.null(selection)) {
      shiny::observeEvent(selection(), {
        sel <- selection()
        if (!is.null(sel$col)) {
          shiny::updateSelectInput(session, "col", selected = sel$col)
        }
        if (!is.null(sel$feature) && !identical(sel$feature, sel$col)) {
          shiny::updateSelectInput(session, "interact_col", selected = sel$feature)
        }
        if (!is.null(sel$index)) {
          fill_index_choices(session, "index", explainer, selected = sel$index)
        }
      })
    }
    # the options of both plots
    plot_options <- shiny::reactive(list(
      highlight_index = read_mark_row(input$index),
      pos_label = read_reactive(pos_label),
      topx = read_topx(input$cats_topx),
      sort = input$cats_sort %||% "freq",
      remove_outliers = isTRUE(input$remove_outliers)
    ))
    output$plot <- render_figure({
      shiny::req(input$col, input$interact_col)
      do.call(
        explainer$plot_interaction_dependence,
        c(list(input$col, input$interact_col), plot_options())
      )
    })
    output$plot_reverse <- render_figure({
      shiny::req(input$col, input$interact_col)
      do.call(
        explainer$plot_interaction_dependence,
        c(list(input$interact_col, input$col), plot_options())
      )
    })
  })
  return(result)
}
