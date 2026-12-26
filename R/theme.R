##########################################################################################
# GET DASHBOARD THEME
##########################################################################################
#' @title Get the dashboard theme
#' @description Gets the look of the dashboard: Bootstrap 5 with the flatly theme, the system font,
#'   and white cards on a light gray page.
#' @details It is the default theme of [run_app()], as on the pkgdown sites. To change it, pass your
#'   own `bslib::bs_theme()` as `bootstrap` to [run_app()].
#' @return a `bslib::bs_theme()` object
#' @importFrom bslib bs_add_rules bs_theme font_collection
#' @export
#' @examples
#' theme <- get_dashboard_theme()
#' bslib::theme_bootswatch(theme)
get_dashboard_theme <- function() {
  font <- bslib::font_collection(
    "system-ui", "-apple-system", "Segoe UI", "Roboto", "Helvetica Neue",
    "Arial", "sans-serif"
  )
  theme <- bslib::bs_theme(
    version = 5, bootswatch = "flatly", base_font = font, heading_font = font,
    font_scale = 0.9
  )
  result <- bslib::bs_add_rules(theme, generate_dashboard_css())
  return(result)
}

##########################################################################################
# GENERATE DASHBOARD CSS
##########################################################################################
#' @title Generate the dashboard CSS
#' @description Generates the CSS rules of the dashboard.
#' @details The page is light gray, the cards white with a hairline border, and notes and labels
#'   have the secondary ink of the plots.
#' @return character string of CSS rules
#' @keywords internal
#' @examples
#' cat(rexplainerdashboard:::generate_dashboard_css())
generate_dashboard_css <- function() {
  result <- paste("body { background-color: #f5f6f8; }",
    ".card { border: 1px solid #e7e7e7; box-shadow: 0 1px 2px rgba(0, 0, 0, 0.04); }",
    ".card-header { background-color: #ffffff; font-weight: 600;",
    "  border-bottom: 1px solid #efefef; }",
    ".card-header .ed-note { font-weight: 400; font-size: 0.85em; color: #666666; }",
    ".ed-hero { margin-bottom: 0.75rem; }",
    ".ed-hero-value { font-size: 2.2rem; font-weight: 600; line-height: 1.15;",
    "  color: #191919; }", ".ed-hero-label { color: #666666; }",
    ".navbar .ed-pos-label { display: flex; align-items: center; gap: 0.5rem;",
    "  color: #ffffff; }", ".navbar .ed-pos-label .form-group { margin-bottom: 0; }",
    ".navbar .ed-pos-label .selectize-control { margin-bottom: 0; }",
    ".shiny-table { margin-bottom: 0; }",
    ".ed-controls .card-body { padding-bottom: 0; }",
    sep = "\n"
  )
  return(result)
}

##########################################################################################
# BUILD PANEL CARD
##########################################################################################
#' @title Build a panel card
#' @description Builds a card with a header, and an optional note under it, around one part of the
#'   dashboard.
#' @details The card can be opened full screen.
#' @param title header of the card
#' @param ... content of the card
#' @param note text under the header; `NULL` for none
#' @param full_screen let the card open full screen
#' @return a `bslib::card()`
#' @importFrom bslib card card_body card_header
#' @importFrom shiny div
#' @keywords internal
#' @examples
#' card <- rexplainerdashboard:::build_panel_card(
#'   title = "Feature importances", shiny::p("A plot"),
#'   note = "How much each feature moves the predictions"
#' )
build_panel_card <- function(title, ..., note = NULL, full_screen = TRUE) {
  heading <- shiny::div(shiny::div(title), if (!is.null(note)) shiny::div(class = "ed-note", note))
  result <- bslib::card(bslib::card_header(heading), bslib::card_body(...), full_screen = full_screen)
  return(result)
}

##########################################################################################
# BUILD CARD ROW
##########################################################################################
#' @title Build a row of cards
#' @description Builds a row of cards, side by side on a wide screen and one below the other on a
#'   narrow one.
#' @param ... cards
#' @param widths widths of the cards on a wide screen, out of 12
#' @return a `bslib::layout_columns()`
#' @importFrom bslib breakpoints layout_columns
#' @keywords internal
#' @examples
#' left <- rexplainerdashboard:::build_panel_card(
#'   title = "Left",
#'   shiny::p("one")
#' )
#' right <- rexplainerdashboard:::build_panel_card(
#'   title = "Right",
#'   shiny::p("two")
#' )
#' row <- rexplainerdashboard:::build_card_row(left, right, widths = c(7, 5))
build_card_row <- function(..., widths = c(6, 6)) {
  result <- bslib::layout_columns(..., col_widths = bslib::breakpoints(sm = 12, lg = widths))
  return(result)
}

##########################################################################################
# BUILD CONTROL BAR
##########################################################################################
#' @title Build a control bar
#' @description Builds a card without a header for the controls that change every view of a tab.
#' @param ... inputs
#' @return a `bslib::card()`
#' @importFrom bslib card card_body
#' @keywords internal
#' @examples
#' cutoff <- shiny::sliderInput(
#'   inputId = "cutoff",
#'   label = "Cutoff:",
#'   min = 0,
#'   max = 1,
#'   value = 0.5
#' )
#' bar <- rexplainerdashboard:::build_control_bar(cutoff)
build_control_bar <- function(...) {
  result <- bslib::card(class = "ed-controls", bslib::card_body(...))
  return(result)
}

##########################################################################################
# BUILD HERO NUMBER
##########################################################################################
#' @title Build a large number
#' @description Builds one large number with what it is under it.
#' @param value the number, as text
#' @param label what the number is
#' @param note one more line under the label; `NULL` for none
#' @return a `shiny::div()`
#' @importFrom shiny div
#' @keywords internal
#' @examples
#' rexplainerdashboard:::build_hero_number(
#'   value = "72%", label = "predicted probability of Survived",
#'   note = "percentile among all predictions: 85%"
#' )
build_hero_number <- function(value, label, note = NULL) {
  result <- shiny::div(
    class = "ed-hero", shiny::div(class = "ed-hero-value", value),
    shiny::div(class = "ed-hero-label", label),
    if (!is.null(note)) shiny::div(class = "ed-hero-label", note)
  )
  return(result)
}

##########################################################################################
# STYLE DASHBOARD FIGURE
##########################################################################################
#' @title Style a dashboard figure
#' @description Prepares a plotly figure for a dashboard card: no title, small margins, and a
#'   toolbar without the buttons the dashboard does not use.
#' @details The header of the card names the plot, so the plot needs no title.
#' @param fig a plotly figure
#' @return the styled figure
#' @importFrom plotly %>% config layout
#' @keywords internal
#' @examples
#' fig <- plotly::plot_ly(x = 1:3, y = c(2, 1, 3), type = "bar")
#' fig <- rexplainerdashboard:::style_dashboard_figure(fig = fig)
style_dashboard_figure <- function(fig) {
  unused <- c(
    "select2d", "lasso2d", "autoScale2d", "hoverClosestCartesian", "hoverCompareCartesian",
    "toggleSpikelines"
  )
  result <- fig %>%
    plotly::layout(title = list(text = ""), margin = list(t = 30, r = 10, b = 10, l = 10)) %>%
    plotly::config(displaylogo = FALSE, modeBarButtonsToRemove = unused)
  return(result)
}

##########################################################################################
# RENDER FIGURE
##########################################################################################
#' @title Render a dashboard figure
#' @description Renders a plotly figure in Shiny with the look of the dashboard.
#' @details The counterpart of `plotly::renderPlotly()`: the figure goes through
#'   `style_dashboard_figure()` first.
#' @param expr expression that gives a plotly figure
#' @param env environment to evaluate `expr` in
#' @param quoted `expr` is already quoted
#' @return a render function for `plotly::plotlyOutput()`
#' @importFrom plotly renderPlotly
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(plotly::plotlyOutput(outputId = "plot"))
#' server <- function(input, output, session) {
#'   output$plot <- rexplainerdashboard:::render_figure(
#'     explainer$plot_importances(kind = "shap")
#'   )
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
render_figure <- function(expr, env = parent.frame(), quoted = FALSE) {
  if (!quoted) {
    expr <- substitute(expr)
  }
  styled <- as.call(list(style_dashboard_figure, expr))
  result <- plotly::renderPlotly(styled, env = env, quoted = TRUE)
  return(result)
}

##########################################################################################
# RENDER TABLE
##########################################################################################
#' @title Render a dashboard table
#' @description Renders a table in Shiny with the look of the dashboard: striped, compact and as
#'   wide as its card.
#' @param expr expression that gives a data frame
#' @param env environment to evaluate `expr` in
#' @param quoted `expr` is already quoted
#' @param html `TRUE` when the cells hold HTML, escaped by the caller, so it is not escaped again
#' @return a render function for `shiny::tableOutput()`
#' @importFrom shiny renderTable
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- bslib::page_fluid(shiny::tableOutput(outputId = "table"))
#' server <- function(input, output, session) {
#'   output$table <- rexplainerdashboard:::render_table(
#'     expr = explainer$report_metrics(cutoff = 0.5)
#'   )
#' }
#' if (interactive()) shiny::shinyApp(ui = ui, server = server)
render_table <- function(expr, env = parent.frame(), quoted = FALSE, html = FALSE) {
  if (!quoted) {
    expr <- substitute(expr)
  }
  # NULL is the default of xtable: escape the text
  sanitize <- if (isTRUE(html)) function(x) x else NULL
  result <- shiny::renderTable(expr,
    env = env, quoted = TRUE, striped = TRUE, hover = TRUE, spacing = "s",
    width = "100%", sanitize.text.function = sanitize
  )
  return(result)
}
