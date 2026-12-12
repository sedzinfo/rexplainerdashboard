test_that("save_dashboard_html writes a static report", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  dir <- tempfile("report")
  dir.create(dir)
  on.exit(unlink(dir, recursive = TRUE))
  file <- file.path(dir, "report.html")
  save_dashboard_html(ex, file, title = "Titanic report", n_dependence = 2, selfcontained = FALSE)
  html <- paste(readLines(file, warn = FALSE), collapse = "\n")
  headings <- c(
    "Titanic report", "Feature importances", "Model performance",
    "SHAP summary and dependence", "Individual predictions", "What if",
    "Feature interactions", "Decision trees", "Feature descriptions", "Feature values",
    "Contributions table", "Decision path in tree 1"
  )
  for (heading in headings) {
    expect_match(html, heading, fixed = TRUE)
  }
  # the dependence of the two most important features, and phones get one column
  expect_equal(lengths(regmatches(html, gregexpr("SHAP dependence of", html, fixed = TRUE))), 2)
  expect_match(html, "minmax(min(560px, 100%), 1fr)", fixed = TRUE)
  expect_match(html, 'name="viewport"', fixed = TRUE)
  expect_true(dir.exists(file.path(dir, "report_files")))
  expect_equal(length(get_report_rows(ex)), 3)
  one <- file.path(dir, "one.html")
  save_dashboard_html(xgb_regression(), one, n_dependence = 1)
  expect_false(dir.exists(file.path(dir, "one_files")))
  expect_true(file.size(one) > 1e6) # the plotly library is inside the file
})

test_that("the self-contained page keeps every byte of the scripts", {
  dir <- tempfile("dep")
  dir.create(dir)
  on.exit(unlink(dir, recursive = TRUE))
  # plotly.js has the byte 0x1A in a string: on Windows a text connection stopped the line there,
  # and the report drew no plots
  js <- c(charToRaw('var signature="PNG'), as.raw(0x1a), charToRaw('";var after="kept";'))
  writeBin(js, file.path(dir, "test.js"))
  writeBin(c(as.raw(c(0xef, 0xbb, 0xbf)), charToRaw("h1 { color: red; }")), file.path(dir, "test.css"))
  dep <- htmltools::htmlDependency("test", "1.0",
    src = c(file = dir), script = "test.js",
    stylesheet = "test.css"
  )
  page <- htmltools::attachDependencies(htmltools::tags$h1("A page"), dep)
  file <- file.path(dir, "page.html")
  write_selfcontained_html(page, file)
  html <- readBin(file, "raw", file.size(file))
  expect_length(grepRaw(js, html, fixed = TRUE), 1)
  expect_length(grepRaw(charToRaw("<style>h1 { color: red; }</style>"), html, fixed = TRUE), 1)
})

test_that("save_dashboard_html takes tabs, options and tabs of your own", {
  ex <- build_demo_explainer(type = "classifier")
  file <- tempfile(fileext = ".html")
  on.exit(unlink(c(file, sub("[.]html$", "_files", file)), recursive = TRUE))
  report <- function(explainer, state, pos_label) {
    list("Rows" = data.frame(Rows = nrow(explainer$X)), Note = "a tab of my own")
  }
  tab <- build_tab(title = "Data", ui = function(id, explainer) NULL, report = report)
  save_dashboard_html(ex, file,
    tabs = list("importances", "model_summary", tab),
    selfcontained = FALSE, cutoff = 0.6, no_permutations = TRUE,
    show_metrics = c("recall", "accuracy")
  )
  html <- paste(readLines(file, warn = FALSE), collapse = "\n")
  expect_match(html, "Performance at cutoff 0.6", fixed = TRUE)
  expect_no_match(html, "Permutation importances", fixed = TRUE)
  expect_lt(regexpr(">recall<", html, fixed = TRUE), regexpr(">accuracy<", html, fixed = TRUE))
  expect_match(html, "a tab of my own", fixed = TRUE)
  expect_no_match(html, "What if", fixed = TRUE)
  expect_error(save_dashboard_html(ex, file, show_metric = "f1"), "Unknown option")
})
