##########################################################################################
# DASHBOARD THEME
##########################################################################################
#' Look of the dashboard
#'
#' The default theme of [ExplainerDashboard()]: Bootstrap 5 with the flatly theme (as the
#' pkgdown sites), the system font, white cards on a light grey page. Pass your own
#' `bslib::bs_theme()` as `bootstrap` to [ExplainerDashboard()] to change it.
#' @return a `bslib::bs_theme()` object
#' @export
dashboard_theme<-function() {
  font<-bslib::font_collection("system-ui","-apple-system","Segoe UI","Roboto","Helvetica Neue",
                               "Arial","sans-serif")
  theme<-bslib::bs_theme(version=5,bootswatch="flatly",base_font=font,heading_font=font,
                         font_scale=0.9)
  result<-bslib::bs_add_rules(theme,dashboard_css())
  return(result)
}

##########################################################################################
# DASHBOARD CSS
##########################################################################################
# page plane light grey, cards white with a hairline border, notes and labels in the
# secondary ink of the plots
dashboard_css<-function() {
  result<-paste("body { background-color: #f5f6f8; }",
                ".card { border: 1px solid #e7e7e7; box-shadow: 0 1px 2px rgba(0, 0, 0, 0.04); }",
                ".card-header { background-color: #ffffff; font-weight: 600;",
                "  border-bottom: 1px solid #efefef; }",
                ".card-header .ed-note { font-weight: 400; font-size: 0.85em; color: #666666; }",
                ".ed-hero { margin-bottom: 0.75rem; }",
                ".ed-hero-value { font-size: 2.2rem; font-weight: 600; line-height: 1.15;",
                "  color: #191919; }",".ed-hero-label { color: #666666; }",
                ".navbar .ed-pos-label { display: flex; align-items: center; gap: 0.5rem;",
                "  color: #ffffff; }",".navbar .ed-pos-label .form-group { margin-bottom: 0; }",
                ".navbar .ed-pos-label .selectize-control { margin-bottom: 0; }",
                ".shiny-table { margin-bottom: 0; }",
                ".ed-controls .card-body { padding-bottom: 0; }",sep="\n")
  return(result)
}

##########################################################################################
# PANEL CARD
##########################################################################################
# a card with a header (and an optional note under it) around one part of the dashboard;
# it can be opened full screen
panel_card<-function(title,...,note=NULL,full_screen=TRUE) {
  heading<-shiny::div(shiny::div(title),if(!is.null(note)) shiny::div(class="ed-note",note))
  result<-bslib::card(bslib::card_header(heading),bslib::card_body(...),full_screen=full_screen)
  return(result)
}

##########################################################################################
# CARD ROW
##########################################################################################
# cards side by side on a wide screen, one below the other on a narrow one
card_row<-function(...,widths=c(6,6)) {
  result<-bslib::layout_columns(...,col_widths=bslib::breakpoints(sm=12,lg=widths))
  return(result)
}

##########################################################################################
# CONTROL BAR
##########################################################################################
# a card without a header for the controls that change every view of a tab
control_bar<-function(...) {
  result<-bslib::card(class="ed-controls",bslib::card_body(...))
  return(result)
}

##########################################################################################
# HERO NUMBER
##########################################################################################
# one number large, with what it is under it
hero_number<-function(value,label) {
  result<-shiny::div(class="ed-hero",shiny::div(class="ed-hero-value",value),
                     shiny::div(class="ed-hero-label",label))
  return(result)
}

##########################################################################################
# DASHBOARD FIGURE
##########################################################################################
# a plot inside a dashboard card: the card header names it, so no plot title; small margins
# and a plotly toolbar without the buttons this dashboard does not use
dashboard_figure<-function(fig) {
  unused<-c("select2d","lasso2d","autoScale2d","hoverClosestCartesian","hoverCompareCartesian",
            "toggleSpikelines")
  result<-fig %>%
    plotly::layout(title=list(text=""),margin=list(t=30,r=10,b=10,l=10)) %>%
    plotly::config(displaylogo=FALSE,modeBarButtonsToRemove=unused)
  return(result)
}

##########################################################################################
# RENDER FIGURE
##########################################################################################
# plotly::renderPlotly() for the dashboard: the figure gets the dashboard look
render_figure<-function(expr,env=parent.frame(),quoted=FALSE) {
  if(!quoted)
    expr<-substitute(expr)
  styled<-as.call(list(dashboard_figure,expr))
  result<-plotly::renderPlotly(styled,env=env,quoted=TRUE)
  return(result)
}

##########################################################################################
# RENDER TABLE
##########################################################################################
# shiny::renderTable() for the dashboard: striped, compact, the width of its card
render_table<-function(expr,env=parent.frame(),quoted=FALSE) {
  if(!quoted)
    expr<-substitute(expr)
  result<-shiny::renderTable(expr,env=env,quoted=TRUE,striped=TRUE,hover=TRUE,spacing="s",
                             width="100%")
  return(result)
}
