# The dashboard as a whole: the options of run_app(), tabs of your own, the Download menu, the
# report of every tab and the logins; and the row selector, the cutoff, the what-if inputs and
# show_metrics.

##########################################################################################
# CAPTURE INPUT MESSAGES
##########################################################################################
# keep the messages a module sends to its inputs, such as updateSliderInput(): the mock session
# of testServer() drops them
capture_input_messages <- function(session) {
  log <- new.env()
  log$messages <- list()
  root <- session$rootScope()
  unlockBinding("sendInputMessage", root)
  root$sendInputMessage <- function(inputId, message) {
    log$messages[[length(log$messages) + 1]] <- list(id = inputId, message = message)
  }
  return(log)
}

##########################################################################################
# GET UI HTML
##########################################################################################
# the page a browser gets from an app, or the status of the response
get_ui_html <- function(app, headers = list()) {
  req <- list2env(c(list(
    REQUEST_METHOD = "GET", PATH_INFO = "/", QUERY_STRING = "",
    HTTP_HOST = "localhost"
  ), headers))
  res <- app$httpHandler(req)
  result <- if (res$status == 200) res$content else res$status
  return(result)
}

##########################################################################################
# READ HTML
##########################################################################################
read_html <- function(file) {
  result <- paste(readLines(file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  return(result)
}

test_that("the options of run_app() reach the tabs", {
  ex <- build_demo_explainer(type = "classifier")
  expect_error(get_tab_options(cutof = 0.3), "Unknown option")
  expect_error(get_tab_options(0.3), "by name")
  opts <- get_tab_options(cutoff = 0.3, show_metrics = NULL)
  expect_equal(opts$cutoff, 0.3)
  expect_true("show_metrics" %in% names(opts))
  expect_error(run_app(ex, cutof = 0.3), "Unknown option")

  html <- as.character(mod_tab_classifier_performance_ui("performance", ex, cutoff = 0.3))
  expect_match(html, 'data-from="0.3"', fixed = TRUE)
  html <- as.character(mod_tab_importances_ui("importances", ex, no_permutations = TRUE))
  expect_no_match(html, 'value="permutation"', fixed = TRUE)
  html <- as.character(mod_tab_predictions_ui("predictions", ex, orientation = "vertical"))
  expect_match(html, '<option value="vertical" selected>', fixed = TRUE)
  html <- as.character(mod_tab_whatif_ui("whatif", ex, hide_features = "Fare", n_cols = 2))
  hidden_from <- regexpr("display: none;", html, fixed = TRUE)
  expect_gt(regexpr("feat_Fare", html, fixed = TRUE), hidden_from)
  expect_lt(regexpr("feat_Age", html, fixed = TRUE), hidden_from)

  # run_app() passes the options on: the page has them
  page <- get_ui_html(run_app(ex, tabs = c("model_summary", "whatif"), cutoff = 0.3, hide_features = "Fare"))
  expect_match(page, 'data-from="0.3"', fixed = TRUE)
  expect_gt(
    regexpr("whatif-features-feat_Fare", page, fixed = TRUE),
    regexpr("display: none;", page, fixed = TRUE)
  )
})

test_that("show_metrics picks the metrics of the performance tables", {
  ex <- build_demo_explainer(type = "classifier")
  args <- list(explainer = ex, show_metrics = c("f1", "accuracy"))
  shiny::testServer(mod_tab_classifier_performance_server, args = args, {
    session$setInputs("cutoff-cutoff" = 0.5)
    html <- output[["summary-table"]]
    expect_lt(regexpr("f1", html, fixed = TRUE), regexpr("accuracy", html, fixed = TRUE))
    expect_no_match(html, "roc_auc", fixed = TRUE)
  })
  reg <- build_demo_explainer(type = "regression")
  shiny::testServer(mod_tab_regression_performance_server,
    args = list(explainer = reg, show_metrics = "rmse"),
    {
      html <- output[["summary-table"]]
      expect_match(html, "rmse", fixed = TRUE)
      expect_no_match(html, "mape", fixed = TRUE)
    }
  )
})

test_that("the cutoff and the share of rows labeled positive follow each other", {
  ex <- build_demo_explainer(type = "classifier")
  share <- round(100 * ex$compute_percentile_from_cutoff(0.4))
  html <- as.character(mod_cutoff_ui("cutoff", value = 0.4, explainer = ex))
  expect_match(html, paste0('data-from="', share, '"'), fixed = TRUE)
  shiny::testServer(mod_cutoff_server, args = list(explainer = ex), {
    log <- capture_input_messages(session)
    session$setInputs(cutoff = 0.5, percentile = 50)
    session$setInputs(percentile = 20)
    expect_length(log$messages, 1)
    expect_equal(log$messages[[1]]$id, "cutoff")
    cutoff <- as.numeric(log$messages[[1]]$message$value)
    expect_equal(cutoff, round(ex$compute_cutoff_from_percentile(0.2), 2))
    # the slider sends the new cutoff back: that change does not move the share again
    session$setInputs(cutoff = cutoff)
    expect_length(log$messages, 1)
    expect_equal(session$returned(), cutoff)
    session$setInputs(cutoff = 0.8)
    expect_equal(log$messages[[2]]$id, "percentile")
    expect_equal(
      as.numeric(log$messages[[2]]$message$value),
      round(100 * ex$compute_percentile_from_cutoff(0.8))
    )
  })
})

test_that("Random picks rows within the filters", {
  ex <- build_demo_explainer(type = "classifier")
  set.seed(1)
  p <- ex$get_pred_probas()
  names(p) <- rownames(ex$X)
  pct <- ex$get_pred_percentiles()
  names(pct) <- rownames(ex$X)
  for (i in 1:5) {
    idx <- pick_random_index(ex, list(labels = ex$labels, on = "proba", proba = c(0.7, 1)))
    expect_gte(p[[idx]], 0.7)
    idx <- pick_random_index(ex, list(labels = ex$labels, on = "percentile", percentile = c(0.9, 1)))
    expect_gte(pct[[idx]], 0.9)
    idx <- pick_random_index(ex, list(labels = ex$labels), feature_filters = list(
      Sex = "female",
      Age = c(20, 40)
    ))
    expect_equal(as.character(ex$X_cats[idx, "Sex"]), "female")
    expect_true(ex$X_cats[idx, "Age"] >= 20 && ex$X_cats[idx, "Age"] <= 40)
  }
  reg <- build_demo_explainer(type = "regression")
  res <- reg$y - reg$preds
  names(res) <- rownames(reg$X)
  q <- stats::quantile(reg$y, c(0.25, 0.75), names = FALSE)
  limit <- stats::quantile(abs(res), 0.75, names = FALSE)
  for (i in 1:5) {
    idx <- pick_random_index(reg, list(
      on = "y", y = q, residuals_kind = "abs_residuals",
      abs_residuals = c(0, limit)
    ))
    y <- reg$y[reg$get_idx(idx)]
    expect_true(y >= q[1] && y <= q[2] && abs(res[[idx]]) <= limit)
  }
  expect_match(
    paste(as.character(build_regression_filters(shiny::NS("index"), reg)),
      collapse = ""
    ),
    "filter_abs_residuals",
    fixed = TRUE
  )

  # the module: feature filters as a reactive, the row goes to the dropdown
  args <- list(explainer = ex, feature_filters = shiny::reactive(list(Sex = "male")))
  shiny::testServer(mod_random_index_server, args = args, {
    log <- capture_input_messages(session)
    session$setInputs(
      index = ex$get_index_list()[1], filter_labels = ex$labels, filter_on = "proba",
      filter_proba = c(0, 1)
    )
    session$setInputs(random = 1)
    picked <- log$messages[[length(log$messages)]]$message$value
    expect_equal(as.character(ex$X_cats[picked, "Sex"]), "male")
  })
})

test_that("the what-if inputs follow the options", {
  ex <- build_demo_explainer(type = "classifier")
  expect_equal(get_input_features(ex, input_features = c("Fare", "Age")), c("Fare", "Age"))
  expect_equal(
    get_input_features(ex, hide_features = "Fare", sort_features = "alphabet"),
    setdiff(sort(names(ex$X_cats)), "Fare")
  )
  expect_equal(get_input_features(ex), ex$get_columns_ranked_by_shap())
  expect_error(get_input_features(ex, input_features = c("Age", "Age")), "twice")
  expect_error(get_input_features(ex, hide_features = "Deck"), "unknown")
  expect_error(get_input_features(ex, input_features = "Age", hide_features = "Age"), "No what-if")
  expect_error(check_feature_input_ranges(ex, list(Sex = c(0, 1))), "not a numeric")
  expect_error(check_feature_input_ranges(ex, list(Age = c(10, 1))), "lowest")

  html <- as.character(mod_feature_input_ui("f", ex, n_cols = 2, input_features = c("Fare", "Age", "Sex")))
  expect_lt(regexpr("feat_Fare", html, fixed = TRUE), regexpr("feat_Age", html, fixed = TRUE))
  # three inputs, two to a row: two rows of inputs after the row of "Load"
  expect_equal(lengths(regmatches(html, gregexpr('class="col-sm-6"', html, fixed = TRUE))), 3 + 1)

  age <- as.character(build_feature_input_widget("feat_Age", "Age", c(0.5, 30, 80, -999), na_fill = -999))
  expect_match(age, 'min="0.5"', fixed = TRUE)
  expect_match(age, 'max="80"', fixed = TRUE)
  expect_match(age, 'step="0.01"', fixed = TRUE)
  expect_match(age, "Range: 0.5 to 80", fixed = TRUE)
  ranged <- as.character(build_feature_input_widget("feat_Age", "Age", c(1, 2, 3), range = c(0, 100)))
  expect_match(ranged, 'step="1"', fixed = TRUE)
  expect_match(ranged, "Range: 0 to 100", fixed = TRUE)
  # a one-hot group with a row that has none of its columns set offers "NA"
  sex <- as.character(build_feature_input_widget("feat_Sex", "Sex", ex$X_cats$Sex))
  expect_match(sex, '<option value="NA">NA</option>', fixed = TRUE)
  row <- expand_cats_row(data.frame(
    Age = 30, PassengerClass = 1, Fare = 10, Sex = "NA",
    No_of_siblings_plus_spouses_on_board = 0
  ), ex)
  expect_true(all(row[, ex$cats$Sex] == 0))
  missing_row <- rownames(ex$X)[is.na(ex$X_cats$Sex)]
  shiny::testServer(mod_feature_input_server, args = list(explainer = ex), {
    log <- capture_input_messages(session)
    fill_feature_inputs(session, ex, missing_row)
    sent <- Filter(function(m) m$id == "feat_Sex", log$messages)
    expect_equal(sent[[1]]$message$value, "NA")
  })
})

test_that("tabs of your own sit next to the built-in tabs", {
  ex <- build_demo_explainer(type = "classifier")
  expect_error(build_tab(title = "", ui = function(id, explainer) NULL), "title")
  expect_error(build_tab(title = "A", ui = "no"), "ui must")
  expect_error(build_tab(title = "A", ui = function(id) NULL, id = "1a"), "id must")
  expect_equal(generate_tab_id("ROC curve (test)"), "roc_curve_test")
  expect_equal(generate_tab_id("2024"), "tab_2024")

  f <- function(id, cutoff = 0.5) paste(id, cutoff)
  expect_equal(call_tab_function(f, list(id = "a", explainer = ex), list(cutoff = 0.3, round = 2)), "a 0.3")
  g <- function(...) names(list(...))
  expect_setequal(call_tab_function(g, list(id = "a"), list(cutoff = 0.3)), c("id", "cutoff"))

  ui <- function(id, explainer) plotly::plotlyOutput(shiny::NS(id, "plot"))
  server <- function(id, explainer, pos_label) {
    shiny::moduleServer(id, function(input, output, session) {
      output$plot <- plotly::renderPlotly(explainer$plot_roc_auc(pos_label = pos_label()))
      shiny::reactive(list(note = "from the server"))
    })
  }
  report <- function(explainer, state, pos_label) {
    list("ROC curve" = explainer$plot_roc_auc(pos_label = pos_label), Note = state$note)
  }
  tab <- build_tab(title = "ROC curve", ui = ui, server = server, report = report)
  expect_s3_class(tab, "dashboard_tab")
  tabs <- get_dashboard_tabs(list("importances", tab), ex)
  expect_equal(vapply(tabs, function(t) t$id, character(1)), c("importances", "roc_curve"))
  expect_error(get_dashboard_tabs(list(tab, tab), ex), "used twice")
  expect_error(get_dashboard_tabs(list(build_tab(title = "All", ui = ui)), ex), "kept for")
  expect_error(get_dashboard_tabs(list("nope", tab), ex), "Unknown tab")
  expect_error(get_dashboard_tabs(list(5), ex), "tabs must")

  app <- run_app(ex, tabs = list("importances", tab))
  expect_match(get_ui_html(app), 'data-value="roc_curve"', fixed = TRUE)
  shiny::testServer(app, {
    session$setInputs("pos_label-pos_label" = "Survived")
    expect_no_error(output[["roc_curve-plot"]])
    html <- read_html(output[["download_roc_curve"]])
    expect_match(html, "from the server", fixed = TRUE)
    expect_no_match(html, "Feature importances", fixed = TRUE)
  })
})

test_that("the Download menu saves the report of the current selections", {
  ex <- build_demo_explainer(type = "classifier")
  app <- run_app(ex, tabs = c("importances", "model_summary"))
  page <- get_ui_html(app)
  for (id in c("download_all", "download_importances", "download_model_summary")) {
    expect_match(page, paste0('id="', id, '"'), fixed = TRUE)
  }
  expect_no_match(get_ui_html(run_app(ex, tabs = "importances", download = FALSE)), "download_all",
    fixed = TRUE
  )
  # one page: one link
  expect_no_match(get_ui_html(run_app(ex, simple = TRUE)), "download_importances", fixed = TRUE)
  shiny::testServer(app, {
    session$setInputs(
      "pos_label-pos_label" = "Not survived", "model_summary-cutoff-cutoff" = 0.3,
      "importances-importances-depth" = 3
    )
    html <- read_html(output$download_all)
    expect_match(html, "Feature importances", fixed = TRUE)
    expect_match(html, "Performance at cutoff 0.3", fixed = TRUE)
    expect_match(html, "<b>Positive class</b>\\s*Not survived", perl = TRUE)
    html <- read_html(output$download_importances)
    expect_match(html, "Feature importances", fixed = TRUE)
    expect_no_match(html, "Model performance", fixed = TRUE)
  })
})

test_that("the report covers every tab, with the selections of each", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  idx <- ex$get_index_list()[3]
  X_row <- ex$get_X_row(index = idx)
  X_row$Age <- 61
  cards <- build_report_whatif(ex, state = list(X_row = X_row, depth = 4))
  values <- cards[["Feature values"]]
  expect_equal(values$Value[values$Feature == "Age"], "61")
  expect_true(all(c("Prediction", "Contributions", "Contributions table") %in% names(cards)))
  cards <- build_report_trees(ex, state = list(index = idx, tree = 2))
  expect_equal(names(cards)[2:3], c("Decision path in tree 2", "Tree 2"))
  expect_s3_class(cards[[3]], "visNetwork")
  cards <- build_report_interactions(ex, state = list(
    summary_col = "Sex", col = "Sex",
    interact_col = "Age"
  ))
  expect_equal(names(cards), c(
    "Interactions of Sex", "Interaction of Sex with Age",
    "Interaction of Age with Sex"
  ))
  cards <- build_report_dependence(ex, state = list(col = c("Age", "Fare"), color_col = "None"))
  expect_equal(names(cards), c("SHAP summary", "SHAP dependence of Age", "SHAP dependence of Fare"))
  cards <- build_report_predictions(ex, state = list(index = ex$get_index_list()[1:2]))
  expect_length(cards, 8)
  cards <- build_report_importances(ex, state = list(depth = 3), no_permutations = TRUE)
  expect_false("Permutation importances" %in% names(cards))
  cards <- build_report_classifier_performance(ex,
    state = list(cutoff = 0.7),
    show_metrics = c("accuracy", "f1")
  )
  expect_equal(names(cards)[1], "Performance at cutoff 0.7")
  expect_equal(cards[[1]]$Metric, c("accuracy", "f1"))
  reg <- xgb_regression()
  cards <- build_report_regression_performance(reg, state = list(col = "Age", winsor = 5))
  expect_equal(names(cards)[4], "Against Age")
  expect_true(all(c("Predicted against observed", "Residuals") %in%
    names(build_report_overview(reg))))

  # each item becomes a card: figures, tables and text
  cards <- build_report_cards(list(
    Table = head(mtcars[, 1:2], n = 2), Text = "a note",
    Figure = plotly::plot_ly(x = 1:3, y = 1:3, type = "bar")
  ))
  expect_length(cards, 3)
  html <- as.character(htmltools::tagList(cards[1:2]))
  expect_match(html, "<h3>Table</h3>", fixed = TRUE)
  expect_match(html, "<p>a note</p>", fixed = TRUE)
  expect_s3_class(cards[[3]]$children[[2]], "htmlwidget")
  expect_length(build_report_cards(head(mtcars[, 1:2], n = 2)), 1)
})

test_that("logins keep the dashboard closed until a username and a password are given", {
  auth <- check_logins(list(c("ann", "pw-1"), c("bob", strrep("long", 30))))
  expect_equal(auth[1], paste("Basic", jsonlite::base64_enc(charToRaw("ann:pw-1"))))
  expect_no_match(auth[2], "\n", fixed = TRUE)
  expect_error(check_logins("ann"), "pair")
  expect_error(check_logins(list(c("ann", ""))), "pair")
  expect_error(check_logins(c("a:b", "pw")), "cannot contain")
  expect_null(check_logins(NULL))

  ui <- build_login_ui(shiny::p("the dashboard"), auth, secret = "s3cret", realm = 'Say "hi"')
  denied <- ui(list())
  expect_equal(denied$status, 401)
  expect_equal(denied$headers[["WWW-Authenticate"]], 'Basic realm="Say \'hi\'", charset="UTF-8"')
  page <- htmltools::renderTags(ui(list(HTTP_AUTHORIZATION = auth[2])))
  expect_match(as.character(page$head), "rexplainerdashboard_login=s3cret", fixed = TRUE)
  expect_match(as.character(page$html), "the dashboard", fixed = TRUE)
  expect_true(check_login(
    list(HTTP_COOKIE = "a=1; rexplainerdashboard_login=s3cret"), auth,
    "s3cret"
  ))
  expect_false(check_login(list(HTTP_COOKIE = "rexplainerdashboard_login=other"), auth, "s3cret"))
  expect_false(check_login(list(HTTP_COOKIE = "rexplainerdashboard_login=s3cret"), auth, NULL))
  expect_false(check_login(list(HTTP_AUTHORIZATION = "Basic eDp5"), auth, "s3cret"))

  set.seed(7)
  expected <- runif(1)
  set.seed(7)
  secret <- generate_login_secret()
  expect_equal(runif(1), expected)
  expect_match(secret, "^[A-Za-z0-9]{40}$")

  ex <- build_demo_explainer(type = "classifier")
  app <- run_app(ex, tabs = "importances", logins = c("ann", "pw-1"))
  expect_equal(get_ui_html(app), 401)
  page <- get_ui_html(app, list(HTTP_AUTHORIZATION = paste(
    "Basic",
    jsonlite::base64_enc(charToRaw("ann:pw-1"))
  )))
  expect_match(page, "rexplainerdashboard_login=", fixed = TRUE)
  # the mock session has no login: the server closes it
  suppressWarnings(shiny::testServer(app, {
    expect_true(session$isClosed())
  }))
})
