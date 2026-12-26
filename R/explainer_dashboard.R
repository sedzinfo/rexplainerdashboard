# name of the cookie that the page of a dashboard with logins sets, see build_login_ui()
.login_cookie <- "rexplainerdashboard_login"

##########################################################################################
# RUN APP
##########################################################################################
#' @title Run the explainer dashboard
#' @description Builds the Shiny app of the dashboard, which runs when printed: one tab per view
#'   and one class selector for every tab.
#' @details The R counterpart of `ExplainerDashboard(explainer, tabs=[...])` in Python. The class
#'   selector at the right of the navbar is passed to the methods of the explainer, never stored in
#'   it, so several users can open the same app at once.
#'
#'   The Download menu saves an HTML report of all tabs or of one tab, with the current
#'   selections: the row, the cutoff, the features (see [save_dashboard_html()]).
#'
#'   With `logins`, the browser asks for a username and a password before the dashboard opens
#'   (basic authentication, as `logins` in Python). Basic authentication sends the password as
#'   plain text, so serve such a dashboard over HTTPS.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer` from [build_explainer()]
#' @param tabs tabs to show, in order: the names "importances", "model_summary", "contributions",
#'   "whatif", "shap_dependence", "interactions" and "decision_trees", and tabs of your own from
#'   [build_tab()], in a list; `NULL` for the tabs that fit the explainer: "model_summary" needs
#'   `y`, "interactions" an xgboost, ranger or randomForest model (or interaction values from
#'   `set_shap_interaction_values()`), and "decision_trees" a tree model
#' @param title title in the navbar
#' @param bootstrap a `bslib::bs_theme()`; `NULL` for [get_dashboard_theme()]
#' @param simple one page with the main views instead of tabs, as `simple=True` in Python
#' @param download `TRUE` for the Download menu in the navbar
#' @param logins `NULL` for none, or who may open the dashboard: one pair
#'   `c("username","password")` or a list of pairs
#' @param ... options of the tabs, by name, as the `**kwargs` of Python:
#'   - `cutoff`: start of the cutoff of a classifier (0.5)
#'   - `show_metrics`: the metrics of the performance tables, in order (see `compute_metrics()`)
#'   - `no_permutations`: `TRUE` for SHAP importances only
#'   - `orientation`: "horizontal" or "vertical" bars of the contributions
#'   - `feature_filters`: the rows that "Random" picks from (see `get_random_index()`)
#'   - `n_cols`, `input_features`, `hide_features`, `sort_features`, `fill_row_first`,
#'     `feature_input_ranges` and `round`: the inputs of the what-if tab (see
#'     [mod_feature_input_ui()])
#' @return a Shiny app object; printing it runs the app, as does `shiny::runApp()`
#' @importFrom bslib nav_item nav_panel nav_spacer page_navbar
#' @importFrom shiny shinyApp
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' app <- run_app(
#'   explainer = explainer, title = "Titanic survival", cutoff = 0.4,
#'   hide_features = "No_of_siblings_plus_spouses_on_board"
#' )
#' if (interactive()) app
#' # a username and a password first
#' app <- run_app(
#'   explainer = explainer,
#'   logins = list(c("ann", "secret-1"), c("bob", "secret-2"))
#' )
run_app <- function(explainer, tabs = NULL, title = "Model Explainer", bootstrap = NULL, simple = FALSE,
                    download = TRUE, logins = NULL, ...) {
  options <- get_tab_options(...)
  auth <- check_logins(logins)
  is_clf <- inherits(explainer, "ClassifierExplainer")
  theme <- bootstrap %||% get_dashboard_theme()
  if (isTRUE(simple)) {
    tabs <- list(get_builtin_tab("simple", explainer))
  } else {
    tabs <- get_dashboard_tabs(tabs, explainer)
  }
  reports <- Filter(function(tab) !is.null(tab$report), tabs)
  download <- isTRUE(download) && length(reports) > 0

  # the Download menu and the positive class, at the right end of the navbar
  right <- list(bslib::nav_spacer())
  if (download) {
    right <- c(right, list(build_download_menu(reports)))
  }
  if (is_clf) {
    right <- c(right, list(bslib::nav_item(mod_pos_label_ui("pos_label", explainer))))
  }
  panels <- lapply(tabs, function(tab) {
    content <- call_tab_function(tab$ui, list(id = tab$id, explainer = explainer), options)
    bslib::nav_panel(tab$title, content, value = tab$id)
  })
  ui <- do.call(
    bslib::page_navbar,
    c(list(title = title, id = "dashboard_tabs", theme = theme, fillable = FALSE), panels, right)
  )
  secret <- NULL
  if (!is.null(auth)) {
    secret <- generate_login_secret()
    ui <- build_login_ui(ui, auth, secret, realm = title)
  }

  server <- function(input, output, session) {
    if (!is.null(auth) && !check_login(session$request, auth, secret)) {
      session$close()
      return(invisible(NULL))
    }
    pos_label <- mod_pos_label_server("pos_label", explainer)
    states <- list()
    for (tab in tabs) {
      if (!is.null(tab$server)) {
        args <- list(id = tab$id, explainer = explainer, pos_label = pos_label)
        states[[tab$id]] <- call_tab_function(tab$server, args, options)
      }
    }
    if (download) {
      serve_downloads(output, reports, states, explainer, pos_label, options, title)
    }
  }
  result <- shiny::shinyApp(ui, server)
  return(result)
}

##########################################################################################
# GET TAB OPTIONS
##########################################################################################
#' @title Get the options of the tabs
#' @description Gets the options of the tabs from the named arguments of [run_app()], with the
#'   defaults for those not given.
#' @param ... options by name; see [run_app()]
#' @return named list of every option
#' @keywords internal
#' @examples
#' str(rexplainerdashboard:::get_tab_options(
#'   cutoff = 0.3,
#'   orientation = "vertical"
#' ))
get_tab_options <- function(...) {
  options <- list(...)
  result <- list(
    cutoff = 0.5, show_metrics = NULL, no_permutations = FALSE, orientation = "horizontal",
    feature_filters = NULL, n_cols = 3, input_features = NULL, hide_features = NULL,
    sort_features = "shap", fill_row_first = TRUE, feature_input_ranges = NULL, round = 2
  )
  if (length(options) == 0) {
    return(result)
  }
  if (is.null(names(options)) || any(names(options) == "")) {
    stop("Give every option of the tabs by name, such as cutoff=0.4", call. = FALSE)
  }
  unknown <- setdiff(names(options), names(result))
  if (length(unknown) > 0) {
    stop("Unknown option(s) of the tabs: ", paste(unknown, collapse = ", "), ". The options are: ",
      paste(names(result), collapse = ", "),
      call. = FALSE
    )
  }
  # [<- with list() keeps the options set to NULL
  for (name in names(options)) {
    result[name] <- list(options[[name]])
  }
  return(result)
}

##########################################################################################
# BUILD TAB
##########################################################################################
#' @title Build a tab of your own
#' @description Builds a tab for [run_app()] from a UI function, a server function and a function
#'   that puts the tab in the HTML report.
#' @details The R counterpart of a tab made of an `ExplainerComponent` in Python. The dashboard
#'   calls `ui(id=,explainer=)` and `server(id=,explainer=,pos_label=)`, where `pos_label` is a
#'   reactive of the chosen class; functions with `...` also get the options of [run_app()]. The
#'   server can return a reactive of a list: the selections of the tab. The Download menu passes
#'   them to `report(explainer=,state=,pos_label=)`, where `pos_label` is the class itself.
#'   `report` returns plotly figures, data frames or htmltools tags, alone or in a list: each one
#'   becomes a card of the report, with its name in the list as the title.
#' @param title title of the tab in the navbar
#' @param ui function that builds the UI of the tab, such as [mod_tab_importances_ui()]
#' @param server function that runs the server of the tab, such as
#'   [mod_tab_importances_server()]; `NULL` for none
#' @param report function that builds the tab for the HTML report; `NULL` to leave the tab out of
#'   the report
#' @param id module id of the tab: a letter, then letters, digits and `_`; `NULL` to make it from
#'   the title
#' @return a list of class `dashboard_tab`
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' ui <- function(id, explainer) {
#'   plotly::plotlyOutput(shiny::NS(id, "plot"))
#' }
#' server <- function(id, explainer, pos_label) {
#'   shiny::moduleServer(id, function(input, output, session) {
#'     output$plot <- plotly::renderPlotly(
#'       explainer$plot_roc_auc(pos_label = pos_label())
#'     )
#'   })
#' }
#' report <- function(explainer, state, pos_label) {
#'   list("ROC curve" = explainer$plot_roc_auc(pos_label = pos_label))
#' }
#' tab <- build_tab(
#'   title = "ROC curve",
#'   ui = ui,
#'   server = server,
#'   report = report
#' )
#' app <- run_app(explainer = explainer, tabs = list("importances", tab))
#' if (interactive()) app
build_tab <- function(title, ui, server = NULL, report = NULL, id = NULL) {
  if (!is.character(title) || length(title) != 1 || is.na(title) || !nzchar(title)) {
    stop("title must be one string", call. = FALSE)
  }
  if (!is.function(ui)) {
    stop("ui must be a function", call. = FALSE)
  }
  if (!is.null(server) && !is.function(server)) {
    stop("server must be a function or NULL", call. = FALSE)
  }
  if (!is.null(report) && !is.function(report)) {
    stop("report must be a function or NULL", call. = FALSE)
  }
  id <- id %||% generate_tab_id(title)
  if (!is.character(id) || length(id) != 1 || !grepl("^[A-Za-z][A-Za-z0-9_]*$", id)) {
    stop("id must start with a letter and have only letters, digits and _", call. = FALSE)
  }
  result <- structure(list(id = id, title = title, ui = ui, server = server, report = report),
    class = "dashboard_tab"
  )
  return(result)
}

##########################################################################################
# GENERATE TAB ID
##########################################################################################
#' @title Generate the id of a tab
#' @description Generates a module id from the title of a tab: lowercase letters, digits and `_`.
#' @param title title of the tab
#' @return character string
#' @keywords internal
#' @examples
#' rexplainerdashboard:::generate_tab_id(title = "ROC curve (test data)")
#' rexplainerdashboard:::generate_tab_id(title = "2024")
generate_tab_id <- function(title) {
  id <- gsub("^_+|_+$", "", gsub("[^a-z0-9]+", "_", tolower(title)))
  if (!grepl("^[a-z]", id)) {
    id <- paste0("tab_", id)
  }
  result <- sub("_$", "", id)
  return(result)
}

##########################################################################################
# GET DASHBOARD TABS
##########################################################################################
#' @title Get the tabs of a dashboard
#' @description Gets the tabs of a dashboard from the `tabs` of [run_app()]: names of built-in
#'   tabs and tabs from [build_tab()].
#' @param tabs character vector of tab names, a tab from [build_tab()], a list of both, or `NULL`
#'   for the tabs that fit the explainer
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return list of tabs of class `dashboard_tab`
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' tabs <- rexplainerdashboard:::get_dashboard_tabs(
#'   tabs = c("importances", "whatif"),
#'   explainer = explainer
#' )
#' vapply(tabs, function(tab) tab$title, character(1))
get_dashboard_tabs <- function(tabs, explainer) {
  tabs <- tabs %||% get_default_tabs(explainer)
  if (inherits(tabs, "dashboard_tab")) {
    tabs <- list(tabs)
  }
  if (is.character(tabs)) {
    tabs <- as.list(tabs)
  }
  is_name <- vapply(tabs, function(tab) is.character(tab) && length(tab) == 1, logical(1))
  is_tab <- vapply(tabs, inherits, logical(1), what = "dashboard_tab")
  if (!is.list(tabs) || length(tabs) == 0 || !all(is_name | is_tab)) {
    stop("tabs must be names of tabs and tabs from build_tab()", call. = FALSE)
  }
  tab_names <- unlist(tabs[is_name])
  unknown <- setdiff(tab_names, c(
    "importances", "model_summary", "contributions", "whatif",
    "shap_dependence", "interactions", "decision_trees"
  ))
  if (length(unknown) > 0) {
    stop("Unknown tab(s): ", paste(unknown, collapse = ", "), call. = FALSE)
  }
  if ("model_summary" %in% tab_names && is.null(explainer$y)) {
    stop("The model_summary tab needs the observed outcome: build the explainer with y", call. = FALSE)
  }
  result <- lapply(tabs, function(tab) if (is.character(tab)) get_builtin_tab(tab, explainer) else tab)
  ids <- vapply(result, function(tab) tab$id, character(1))
  taken <- unique(c(ids[duplicated(ids)], intersect(ids, c("all", "pos_label", "dashboard_tabs"))))
  if (length(taken) > 0) {
    stop("Tab id(s) used twice or kept for the dashboard: ", paste(taken, collapse = ", "),
      ". Give the tab another id",
      call. = FALSE
    )
  }
  return(result)
}

##########################################################################################
# GET BUILTIN TAB
##########################################################################################
#' @title Get a built-in tab
#' @description Gets one of the tabs of the package as a tab of [build_tab()], with its UI, server
#'   and report.
#' @param tab_id name of the tab, such as "importances"; "simple" for the page of
#'   `run_app(simple=TRUE)`
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return a list of class `dashboard_tab`, with the heading of the tab in the report as `heading`
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' tab <- rexplainerdashboard:::get_builtin_tab(
#'   tab_id = "importances",
#'   explainer = explainer
#' )
#' tab$heading
get_builtin_tab <- function(tab_id, explainer) {
  is_clf <- inherits(explainer, "ClassifierExplainer")
  # short titles, so the tabs and the class selector fit on one line of the navbar
  titles <- c(
    importances = "Importances", model_summary = "Performance", contributions = "Predictions",
    whatif = "What if", shap_dependence = "Dependence", interactions = "Interactions",
    decision_trees = "Trees", simple = "Overview"
  )
  headings <- c(
    importances = "Feature importances", model_summary = "Model performance",
    contributions = "Individual predictions", whatif = "What if",
    shap_dependence = "SHAP summary and dependence", interactions = "Feature interactions",
    decision_trees = "Decision trees", simple = "Overview"
  )
  if (!tab_id %in% names(titles)) {
    stop("Unknown tab: ", tab_id, call. = FALSE)
  }
  summary_ui <- if (is_clf) mod_tab_classifier_performance_ui else mod_tab_regression_performance_ui
  summary_report <- if (is_clf) {
    build_report_classifier_performance
  } else {
    build_report_regression_performance
  }
  ui <- switch(tab_id,
    importances = mod_tab_importances_ui,
    model_summary = summary_ui,
    contributions = mod_tab_predictions_ui,
    whatif = mod_tab_whatif_ui,
    shap_dependence = mod_tab_dependence_ui,
    interactions = mod_tab_interactions_ui,
    decision_trees = mod_tab_trees_ui,
    simple = mod_tab_overview_ui
  )
  report <- switch(tab_id,
    importances = build_report_importances,
    model_summary = summary_report,
    contributions = build_report_predictions,
    whatif = build_report_whatif,
    shap_dependence = build_report_dependence,
    interactions = build_report_interactions,
    decision_trees = build_report_trees,
    simple = build_report_overview
  )
  result <- build_tab(titles[[tab_id]],
    ui = ui, server = get_tab_server(tab_id, is_clf), report = report,
    id = tab_id
  )
  result$heading <- headings[[tab_id]]
  return(result)
}

##########################################################################################
# GET DEFAULT TABS
##########################################################################################
#' @title Get the default tabs
#' @description Gets the tabs that fit an explainer, for when `tabs` is not given.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @return character vector of tab ids
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' rexplainerdashboard:::get_default_tabs(explainer = explainer)
get_default_tabs <- function(explainer) {
  tabs <- "importances"
  if (!is.null(explainer$y)) {
    tabs <- c(tabs, "model_summary")
  }
  tabs <- c(tabs, "contributions", "whatif", "shap_dependence")
  if (explainer$check_interactions_available()) {
    tabs <- c(tabs, "interactions")
  }
  if (isTRUE(explainer$is_tree_explainer)) {
    tabs <- c(tabs, "decision_trees")
  }
  return(tabs)
}

##########################################################################################
# GET TAB SERVER
##########################################################################################
#' @title Get the server of a tab
#' @description Gets the module server function of one tab.
#' @param tab_id id of the tab, such as "importances"; "simple" for the page of
#'   `run_app(simple=TRUE)`
#' @param is_clf `TRUE` for a classifier
#' @return module server function
#' @keywords internal
#' @examples
#' server <- rexplainerdashboard:::get_tab_server(
#'   tab_id = "importances",
#'   is_clf = TRUE
#' )
#' identical(server, mod_tab_importances_server)
get_tab_server <- function(tab_id, is_clf) {
  stats_server <- if (is_clf) {
    mod_tab_classifier_performance_server
  } else {
    mod_tab_regression_performance_server
  }
  result <- switch(tab_id,
    importances = mod_tab_importances_server,
    model_summary = stats_server,
    contributions = mod_tab_predictions_server,
    whatif = mod_tab_whatif_server,
    shap_dependence = mod_tab_dependence_server,
    interactions = mod_tab_interactions_server,
    decision_trees = mod_tab_trees_server,
    simple = mod_tab_overview_server
  )
  return(result)
}

##########################################################################################
# CALL TAB FUNCTION
##########################################################################################
#' @title Call a function of a tab
#' @description Calls the UI, server or report function of a tab with the arguments it takes: a
#'   function with `...` gets every argument and every option, another one only those it names.
#' @param f function to call
#' @param args named list of the arguments, such as `id` and `explainer`
#' @param options named list of the options of the tabs, from [get_tab_options()]
#' @return the value of `f`
#' @keywords internal
#' @examples
#' f <- function(id, cutoff = 0.5) paste(id, cutoff)
#' rexplainerdashboard:::call_tab_function(
#'   f = f, args = list(id = "roc", explainer = NULL),
#'   options = list(cutoff = 0.3, round = 2)
#' )
call_tab_function <- function(f, args, options = list()) {
  formal_names <- names(formals(f))
  if (!"..." %in% formal_names) {
    args <- args[names(args) %in% formal_names]
    options <- options[names(options) %in% formal_names]
  }
  options <- options[setdiff(names(options), names(args))]
  result <- do.call(f, c(args, options))
  return(result)
}

##########################################################################################
# BUILD DOWNLOAD MENU
##########################################################################################
#' @title Build the Download menu
#' @description Builds the Download menu of the navbar: the report of all tabs and of each tab; a
#'   single link for a dashboard of one page.
#' @param tabs tabs with a report, from [get_dashboard_tabs()]
#' @return a bslib nav item or nav menu
#' @importFrom bslib nav_item nav_menu
#' @importFrom shiny downloadLink
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' tabs <- rexplainerdashboard:::get_dashboard_tabs(
#'   tabs = c("importances", "whatif"),
#'   explainer = explainer
#' )
#' menu <- rexplainerdashboard:::build_download_menu(tabs = tabs)
build_download_menu <- function(tabs) {
  if (length(tabs) == 1) {
    return(bslib::nav_item(shiny::downloadLink("download_all", "Download", class = "nav-link")))
  }
  links <- lapply(tabs, function(tab) {
    bslib::nav_item(shiny::downloadLink(paste0("download_", tab$id), tab$title,
      class = "dropdown-item"
    ))
  })
  all <- bslib::nav_item(shiny::downloadLink("download_all", "All tabs", class = "dropdown-item"))
  result <- do.call(bslib::nav_menu, c(list(title = "Download", align = "right", all), links))
  return(result)
}

##########################################################################################
# SERVE DOWNLOADS
##########################################################################################
#' @title Serve the downloads
#' @description Serves the links of the Download menu: the report of all tabs and of each tab,
#'   with the current selections.
#' @param output `output` of the dashboard server
#' @param tabs tabs with a report, from [get_dashboard_tabs()]
#' @param states named list of the reactives that the tab servers return
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @param options named list of the options of the tabs, from [get_tab_options()]
#' @param title title of the dashboard
#' @return `NULL`, invisibly
#' @importFrom shiny outputOptions
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' tabs <- rexplainerdashboard:::get_dashboard_tabs(
#'   tabs = "importances",
#'   explainer = explainer
#' )
#' server <- function(input, output, session) {
#'   rexplainerdashboard:::serve_downloads(
#'     output = output, tabs = tabs, states = list(),
#'     explainer = explainer, pos_label = NULL,
#'     options = list(), title = "Titanic"
#'   )
#' }
#' shiny::testServer(app = server, expr = {
#'   # the path of the report
#'   file <- output$download_all
#' })
serve_downloads <- function(output, tabs, states, explainer, pos_label, options, title) {
  output$download_all <- build_download_handler(
    tabs, states, explainer, pos_label, options, title,
    "dashboard.html"
  )
  # the links sit in a closed menu: without this they would get no address
  shiny::outputOptions(output, "download_all", suspendWhenHidden = FALSE)
  if (length(tabs) == 1) {
    return(invisible(NULL))
  }
  for (tab in tabs) {
    output_id <- paste0("download_", tab$id)
    output[[output_id]] <- build_download_handler(
      list(tab), states, explainer, pos_label, options,
      paste(title, "-", tab$title),
      paste0(tab$id, ".html")
    )
    shiny::outputOptions(output, output_id, suspendWhenHidden = FALSE)
  }
  return(invisible(NULL))
}

##########################################################################################
# BUILD DOWNLOAD HANDLER
##########################################################################################
#' @title Build a download of the report
#' @description Builds the download handler that writes the HTML report of some tabs, with the
#'   current selections of the dashboard.
#' @param tabs tabs to write, from [get_dashboard_tabs()]
#' @param states named list of the reactives that the tab servers return
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label reactive of the positive class (classifiers), or `NULL`
#' @param options named list of the options of the tabs, from [get_tab_options()]
#' @param title title of the report
#' @param filename name of the downloaded file
#' @return a shiny download handler
#' @importFrom shiny downloadHandler incProgress withProgress
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' tabs <- rexplainerdashboard:::get_dashboard_tabs(
#'   tabs = "importances",
#'   explainer = explainer
#' )
#' handler <- rexplainerdashboard:::build_download_handler(
#'   tabs = tabs, states = list(),
#'   explainer = explainer, pos_label = NULL,
#'   options = list(), title = "Titanic",
#'   filename = "importances.html"
#' )
build_download_handler <- function(tabs, states, explainer, pos_label, options, title, filename) {
  # the arguments are read later, when a link is clicked: force them now, inside a loop
  force(tabs)
  force(states)
  force(options)
  force(title)
  force(filename)
  content <- function(file) {
    pl <- read_reactive(pos_label)
    shiny::withProgress(message = "Writing the report", value = 0, {
      sections <- list()
      for (tab in tabs) {
        args <- list(explainer = explainer, state = read_tab_state(states[[tab$id]]), pos_label = pl)
        sections <- c(
          sections,
          list(build_report_section(
            tab$heading %||% tab$title,
            call_tab_function(tab$report, args, options)
          ))
        )
        shiny::incProgress(1 / length(tabs))
      }
      write_report_html(sections, file, title = title, explainer = explainer, pos_label = pl)
    })
  }
  result <- shiny::downloadHandler(filename = filename, content = content, contentType = "text/html")
  return(result)
}

##########################################################################################
# READ TAB STATE
##########################################################################################
#' @title Read the state of a tab
#' @description Reads the selections of a tab from the reactive that its server returns.
#' @param state the value that the server of the tab returned
#' @return named list; empty when the server returned no reactive, or when the reactive fails
#' @importFrom shiny is.reactive
#' @keywords internal
#' @examples
#' rexplainerdashboard:::read_tab_state(state = NULL)
#' shiny::isolate(rexplainerdashboard:::read_tab_state(
#'   state = shiny::reactive(list(depth = 5))
#' ))
read_tab_state <- function(state) {
  if (!shiny::is.reactive(state)) {
    return(list())
  }
  result <- tryCatch(state(), error = function(e) list())
  if (!is.list(result)) {
    result <- list()
  }
  return(result)
}

##########################################################################################
# CHECK LOGINS
##########################################################################################
#' @title Check the logins
#' @description Checks the usernames and passwords of [run_app()] and turns them into the
#'   Authorization headers that a browser sends after the login.
#' @param logins `NULL`, one pair `c("username","password")` or a list of pairs
#' @return `NULL`, or character vector of the accepted Authorization headers
#' @importFrom jsonlite base64_enc
#' @keywords internal
#' @examples
#' rexplainerdashboard:::check_logins(
#'   logins = list(c("ann", "secret-1"), c("bob", "secret-2"))
#' )
check_logins <- function(logins) {
  if (is.null(logins)) {
    return(NULL)
  }
  if (is.character(logins)) {
    logins <- list(logins)
  }
  pairs <- is.list(logins) && length(logins) > 0 &&
    all(vapply(
      logins, function(x) is.character(x) && length(x) == 2 && !anyNA(x) && all(nzchar(x)),
      logical(1)
    ))
  if (!pairs) {
    stop("logins must be one pair c(\"username\",\"password\") or a list of pairs", call. = FALSE)
  }
  if (any(grepl(":", vapply(logins, function(x) x[1], character(1)), fixed = TRUE))) {
    stop("A username cannot contain \":\"", call. = FALSE)
  }
  result <- vapply(logins, function(x) {
    # base64_enc() breaks long text into lines, which a header does not have
    encoded <- jsonlite::base64_enc(charToRaw(enc2utf8(paste0(x[1], ":", x[2]))))
    paste("Basic", gsub("\n", "", encoded, fixed = TRUE))
  }, character(1))
  return(result)
}

##########################################################################################
# CHECK LOGIN
##########################################################################################
#' @title Check a login
#' @description Checks whether a request carries an accepted login, or the cookie that the page of
#'   the dashboard sets after a login.
#' @param req the request: the `req` of a UI function, or `session$request`
#' @param auth accepted Authorization headers, from [check_logins()]
#' @param secret value of the cookie; `NULL` to accept only the Authorization header
#' @return `TRUE` or `FALSE`
#' @keywords internal
#' @examples
#' auth <- rexplainerdashboard:::check_logins(logins = c("ann", "first-secret"))
#' rexplainerdashboard:::check_login(
#'   req = list(HTTP_AUTHORIZATION = auth),
#'   auth = auth,
#'   secret = NULL
#' )
#' rexplainerdashboard:::check_login(
#'   req = list(HTTP_COOKIE = "rexplainerdashboard_login=abc"),
#'   auth = auth, secret = "abc"
#' )
check_login <- function(req, auth, secret = NULL) {
  header <- req$HTTP_AUTHORIZATION
  if (is.character(header) && length(header) == 1 && header %in% auth) {
    return(TRUE)
  }
  cookies <- req$HTTP_COOKIE
  if (is.null(secret) || !is.character(cookies) || length(cookies) != 1) {
    return(FALSE)
  }
  pairs <- trimws(strsplit(cookies, ";", fixed = TRUE)[[1]])
  result <- paste0(.login_cookie, "=", secret) %in% pairs
  return(result)
}

##########################################################################################
# BUILD LOGIN UI
##########################################################################################
#' @title Build the UI behind a login
#' @description Builds the UI function of a dashboard with logins: the browser asks for a username
#'   and a password until the request carries an accepted one.
#' @details The page sets a cookie with `secret`, which the server also accepts: Safari does not
#'   send the login with the WebSocket of the app.
#' @param page the UI of the dashboard
#' @param auth accepted Authorization headers, from [check_logins()]
#' @param secret value of the cookie, from [generate_login_secret()]
#' @param realm text that the browser shows when it asks for the login
#' @return a function of the request, for `shiny::shinyApp()`
#' @importFrom htmltools HTML tagList tags
#' @importFrom shiny httpResponse
#' @keywords internal
#' @examples
#' auth <- rexplainerdashboard:::check_logins(logins = c("ann", "first-secret"))
#' ui <- rexplainerdashboard:::build_login_ui(
#'   page = shiny::p("The dashboard"), auth = auth, secret = "abc",
#'   realm = "Titanic"
#' )
#' ui(req = list())$status
#' ui(req = list(HTTP_AUTHORIZATION = auth))
build_login_ui <- function(page, auth, secret, realm) {
  script <- sprintf("document.cookie='%s=%s; path=/; SameSite=Strict';", .login_cookie, secret)
  cookie <- htmltools::tags$head(htmltools::tags$script(htmltools::HTML(script)))
  authorized <- htmltools::tagList(cookie, page)
  challenge <- sprintf('Basic realm="%s", charset="UTF-8"', gsub('"', "'", realm, fixed = TRUE))
  result <- function(req) {
    if (check_login(req, auth)) {
      return(authorized)
    }
    return(shiny::httpResponse(401, "text/plain; charset=UTF-8", "Login required",
      headers = list("WWW-Authenticate" = challenge)
    ))
  }
  return(result)
}

##########################################################################################
# GENERATE LOGIN SECRET
##########################################################################################
#' @title Generate the secret of the login cookie
#' @description Generates a random string for the login cookie of a dashboard, without changing
#'   the random numbers of the user.
#' @return character string of 40 letters and digits
#' @keywords internal
#' @examples
#' set.seed(1)
#' rexplainerdashboard:::generate_login_secret()
#' runif(1) # the same as right after set.seed(1)
generate_login_secret <- function() {
  had_seed <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  if (had_seed) {
    old_seed <- get(".Random.seed", envir = globalenv(), inherits = FALSE)
  }
  on.exit(if (had_seed) {
    assign(".Random.seed", old_seed, envir = globalenv())
  } else {
    rm(".Random.seed", envir = globalenv())
  })
  # a seed from the clock and the process id, not from the stream of the user
  set.seed(NULL)
  result <- paste(sample(c(letters, LETTERS, 0:9), 40, replace = TRUE), collapse = "")
  return(result)
}
