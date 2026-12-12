# Models fitted on factor, character and logical columns instead of one-hot columns: item 7 of
# TODO.md ("Factor columns").

##########################################################################################
# RENDER FACTOR OUTPUTS
##########################################################################################
render_factor_outputs <- function(output, ids) {
  for (id in ids) {
    expect_no_error(output[[id]])
  }
}

test_that("factor, character and logical columns are categorical features", {
  ex <- factor_classifier()
  expect_setequal(ex$cat_cols, c("Sex", "Embarked", "Alone"))
  expect_true("Sex" %in% build_demo_explainer(type = "classifier")$cat_cols)
  expect_false("Age" %in% ex$cat_cols)
})

test_that("the partial dependence of a categorical column varies its levels", {
  ex <- factor_classifier()
  for (col in c("Sex", "Embarked", "Alone")) {
    pdp <- ex$compute_pdp_df(col = col, index = rownames(ex$X)[1])
    expect_true(pdp$is_cat)
    expect_setequal(as.character(pdp$grid), unique(as.character(ex$X[[col]])))
    expect_length(pdp$highlight, length(pdp$grid))
    expect_false(anyNA(pdp$pdp))
    expect_no_error(plotly::plotly_build(ex$plot_pdp(col = col)))
  }
})

test_that("the partial dependence of a factor is the mean prediction with the level set", {
  ex <- factor_classifier()
  pdp <- ex$compute_pdp_df(col = "Sex", sample = NULL)
  X <- ex$X
  X$Sex <- factor("male", levels = levels(ex$X$Sex))
  expected <- mean(stats::predict(ex$model, newdata = X, type = "response"))
  expect_equal(unname(pdp$pdp["male"]), expected, tolerance = 1e-8)
})

test_that("the dependence plots of categorical columns are box plots", {
  ex <- factor_classifier()
  for (col in c("Sex", "Embarked", "Alone")) {
    fig <- plotly::plotly_build(ex$plot_dependence(col = col))
    expect_equal(fig$x$data[[1]]$type, "box")
  }
  fig <- plotly::plotly_build(ex$plot_dependence(col = "Age", color_col = "Embarked"))
  expect_equal(fig$x$data[[1]]$type, "scatter")
  reg <- factor_regression()
  fig <- plotly::plotly_build(reg$plot_y_vs_feature(col = "Embarked"))
  expect_equal(fig$x$data[[1]]$type, "box")
})

test_that("set_feature_value keeps the type of the column", {
  X <- data.frame(
    Sex = factor(c("female", "male")),
    Class = factor(c("1st", "2nd"), levels = c("1st", "2nd", "3rd"), ordered = TRUE),
    Alone = c(TRUE, FALSE), Port = c("C", "S"), stringsAsFactors = FALSE
  )
  out <- set_feature_value(X = X, col = "Sex", values = "male", cats = list())
  expect_identical(levels(out$Sex), c("female", "male"))
  expect_identical(as.character(out$Sex), c("male", "male"))
  out <- set_feature_value(X = X, col = "Class", values = "3rd", cats = list())
  expect_true(is.ordered(out$Class))
  expect_identical(levels(out$Class), c("1st", "2nd", "3rd"))
  out <- set_feature_value(X = X, col = "Alone", values = c("FALSE", "TRUE"), cats = list())
  expect_identical(out$Alone, c(FALSE, TRUE))
  out <- set_feature_value(X = X, col = "Port", values = "Q", cats = list())
  expect_identical(out$Port, c("Q", "Q"))
})

test_that("a what-if row keeps the levels of a factor and the type of a logical column", {
  ex <- factor_classifier()
  idx <- rownames(ex$X)[1]
  row <- ex$get_X_cats_row(index = idx)
  row$Sex <- "male"
  row$Alone <- "TRUE"
  row$Embarked <- "NA"
  out <- expand_cats_row(row_cats = row, explainer = ex)
  expect_identical(levels(out$Sex), levels(ex$X$Sex))
  expect_identical(as.character(out$Sex), "male")
  expect_identical(out$Alone, TRUE)
  expect_true(is.na(out$Embarked))
  same <- expand_cats_row(row_cats = ex$get_X_cats_row(index = idx), explainer = ex)
  expect_equal(ex$get_prediction(X_row = same), ex$get_prediction(index = idx))
})

test_that("a level that no row has is not offered", {
  d <- factor_data()
  X <- d$X
  X$Sex <- factor(as.character(X$Sex), levels = c("female", "male", "unknown"))
  model <- stats::glm(y ~ ., data = cbind(X, y = d$y), family = stats::binomial)
  ex <- build_explainer(model, X[1:80, ], d$y[1:80], type = "classifier")
  expect_false("unknown" %in% ex$get_ordered_cats(col = "Sex", sort = "freq"))
  expect_no_error(ex$compute_pdp_df(col = "Sex"))
  widget <- as.character(build_feature_input_widget(input_id = "feat_Sex", col = "Sex", v = ex$X_cats$Sex))
  expect_no_match(widget, "unknown", fixed = TRUE)
})

test_that("the dashboard tabs work with factor columns", {
  ex <- factor_classifier()
  idx <- rownames(ex$X)[2]
  expect_match(
    as.character(build_cats_panel(
      ns = shiny::NS("dependence"), explainer = ex,
      inputs = "col", shiny::p("levels")
    )),
    "Embarked",
    fixed = TRUE
  )
  shiny::testServer(mod_tab_predictions_server, args = list(explainer = ex), {
    session$setInputs(
      "index-index" = idx, "contrib_graph-depth" = 5, "pdp-col" = "Sex",
      "pdp-sample" = 50, "pdp-gridpoints" = 5
    )
    render_factor_outputs(output, c(
      "summary-table", "contrib_graph-plot", "pdp-plot",
      "contrib_table-table"
    ))
  })
  shiny::testServer(mod_tab_whatif_server, args = list(explainer = ex), {
    inputs <- list(
      "index-index" = idx, "contrib_graph-depth" = 5, "pdp-col" = "Embarked",
      "pdp-sample" = 50, "pdp-gridpoints" = 5
    )
    row <- ex$get_X_cats_row(index = idx)
    for (col in names(row)) {
      inputs[[paste0("features-", get_feature_input_id(col))]] <- row[[col]][1]
    }
    inputs[["features-feat_Alone"]] <- "TRUE"
    do.call(session$setInputs, inputs)
    render_factor_outputs(output, c(
      "summary-table", "contrib_graph-plot", "pdp-plot",
      "contrib_table-table"
    ))
  })
  shiny::testServer(mod_tab_dependence_server, args = list(explainer = ex), {
    session$setInputs(
      "summary-summary_type" = "detailed", "summary-depth" = 5,
      "dependence-col" = "Embarked", "dependence-color_col" = "Sex",
      "dependence-cats_topx" = 2, "dependence-cats_sort" = "freq"
    )
    render_factor_outputs(output, c("summary-plot", "dependence-plot"))
  })
})
