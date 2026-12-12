# Run each tab's server with shiny::testServer() and render its outputs:
# an error inside a render function fails the test.

##########################################################################################
# RENDER ALL
##########################################################################################
render_all <- function(output, ids) {
  for (id in ids) {
    expect_no_error(output[[id]])
  }
}

test_that("classifier tabs render", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  idx <- ex$get_index_list()[2]
  pl <- shiny::reactive("Not survived")

  shiny::testServer(mod_tab_predictions_server, args = list(explainer = ex, pos_label = pl), {
    session$setInputs(
      "index-index" = idx, "contrib_graph-depth" = 5, "contrib_graph-sort" = "abs",
      "pdp-col" = "Age", "pdp-sample" = 50, "pdp-gridpoints" = 5
    )
    render_all(
      output,
      c(
        "summary-table", "summary-hero", "contrib_graph-plot", "pdp-plot",
        "contrib_table-table"
      )
    )
  })
  shiny::testServer(mod_tab_whatif_server, args = list(explainer = ex, pos_label = pl), {
    inputs <- list(
      "index-index" = idx, "contrib_graph-depth" = 5, "pdp-col" = "Sex", "pdp-sample" = 50,
      "pdp-gridpoints" = 5
    )
    row <- ex$get_X_cats_row(index = idx)
    for (col in names(row)) {
      inputs[[paste0("features-", get_feature_input_id(col))]] <- as.character(row[[col]][1])
    }
    for (col in names(row)) {
      if (is.numeric(row[[col]])) {
        inputs[[paste0("features-", get_feature_input_id(col))]] <- row[[col]][1]
      }
    }
    do.call(session$setInputs, inputs)
    render_all(output, c("summary-table", "contrib_graph-plot", "pdp-plot", "contrib_table-table"))
  })
  shiny::testServer(mod_tab_classifier_performance_server, args = list(explainer = ex, pos_label = pl), {
    session$setInputs("cutoff-cutoff" = 0.3, "cm-percentage" = TRUE, "precision-bin_size" = 0.1)
    render_all(
      output,
      c(
        "summary-table", "cm-plot", "precision-plot", "classification-plot", "roc-plot",
        "pr-plot", "lift-plot", "cumprec-plot"
      )
    )
  })
  shiny::testServer(mod_tab_dependence_server, args = list(explainer = ex, pos_label = pl), {
    session$setInputs(
      "summary-summary_type" = "detailed", "summary-depth" = 5, "dependence-col" = "Age",
      "dependence-color_col" = "Sex"
    )
    render_all(output, c("summary-plot", "dependence-plot"))
  })
  shiny::testServer(mod_tab_interactions_server, args = list(explainer = ex, pos_label = pl), {
    session$setInputs(
      "summary-col" = "Sex", "summary-summary_type" = "detailed", "summary-depth" = 4,
      "dependence-col" = "Sex", "dependence-interact_col" = "PassengerClass"
    )
    render_all(output, c("summary-plot", "dependence-plot"))
  })
  shiny::testServer(mod_tab_trees_server, args = list(explainer = ex, pos_label = pl), {
    session$setInputs("index-index" = idx)
    render_all(output, c("trees-plot", "path_table-table", "path_graph-graph"))
  })
  shiny::testServer(mod_tab_importances_server, args = list(explainer = ex, pos_label = pl), {
    session$setInputs(
      "importances-kind" = "permutation", "importances-depth" = 5,
      "descriptions-sort" = "shap"
    )
    render_all(output, c("importances-plot", "descriptions-table"))
  })
})

test_that("regression tabs and the simple page render", {
  skip_if_not_installed("xgboost")
  ex <- xgb_regression()
  idx <- ex$get_index_list()[2]
  shiny::testServer(mod_tab_regression_performance_server, args = list(explainer = ex), {
    session$setInputs(
      "residuals-vs" = "actual", "residuals-kind" = "ratio", "vscol-col" = "Deck",
      "vscol-display" = "log-ratio"
    )
    render_all(output, c("summary-table", "pva-plot", "residuals-plot", "vscol-plot"))
  })
  shiny::testServer(mod_tab_overview_server, args = list(explainer = ex), {
    session$setInputs(
      "summary-depth" = 5, "dependence-col" = "Age", "residuals-kind" = "difference",
      "index-index" = idx, "contrib-depth" = 5
    )
    render_all(
      output,
      c(
        "pva-plot", "residuals-plot", "summary-plot", "dependence-plot", "prediction-table",
        "prediction-hero", "contrib-plot"
      )
    )
  })
})

test_that("Random with an empty label filter shows a notice instead of failing", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  shiny::testServer(mod_random_index_server, args = list(explainer = ex), {
    session$setInputs(index = ex$get_index_list()[1], filter_labels = character(0))
    expect_no_error(session$setInputs(random = 1))
    expect_equal(session$returned(), ex$get_index_list()[1])
  })
  expect_error(pick_random_index(ex, list(labels = character(0))), "No observations")
})

test_that("run_app builds apps with the right tabs", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  expect_s3_class(run_app(ex), "shiny.appobj")
  expect_s3_class(run_app(ex, simple = TRUE), "shiny.appobj")
  expect_equal(
    get_default_tabs(ex),
    c(
      "importances", "model_summary", "contributions", "whatif", "shap_dependence",
      "interactions", "decision_trees"
    )
  )
  expect_false("interactions" %in% get_default_tabs(lm_regression()))
  expect_error(run_app(ex, tabs = "nope"), "Unknown tab")
  app <- run_app(ex, tabs = c("importances", "contributions"))
  shiny::testServer(app, {
    session$setInputs(
      "pos_label-pos_label" = "Not survived", "importances-importances-kind" = "shap",
      "importances-importances-depth" = 4
    )
    expect_no_error(output[["importances-importances-plot"]])
  })
})
