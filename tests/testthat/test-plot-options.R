# Options of the plots and their controls in the dashboard: F29-F39 of TODO.md.

##########################################################################################
# BUILT
##########################################################################################
built <- function(fig) {
  result <- plotly::plotly_build(fig)$x
  return(result)
}
##########################################################################################
# RENDER OUTPUTS
##########################################################################################
render_outputs <- function(output, ids) {
  for (id in ids) {
    expect_no_error(output[[id]])
  }
}

test_that("the calibration has bins of one width or of one count, and a line per class", {
  skip_if_not_installed("xgboost")
  ex <- xgb_multiclass()
  d <- ex$get_precision_df(quantiles = 4, pos_label = "Cherbourg", multiclass = TRUE)
  expect_equal(names(d)[6:8], paste0("precision_", 1:3))
  expect_equal(unname(rowSums(d[, paste0("precision_", 1:3)])), rep(1, nrow(d)))
  expect_equal(d$precision, d$precision_3)
  expect_lte(nrow(d), 4)
  expect_equal(sum(d$count), nrow(ex$X))
  x <- built(ex$plot_precision(quantiles = 4, pos_label = "Cherbourg", multiclass = TRUE))
  expect_equal(
    vapply(x$data, function(t) t$name, ""),
    c("Cherbourg (positive class)", "Queenstown", "Southampton", "perfectly calibrated")
  )
  expect_equal(x$data[[1]]$line$width, 4)
  expect_length(built(ex$plot_precision(bin_size = 0.25))$data, 2)
})

test_that("the confusion matrix shows percentages of all rows, or of each class", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  get_z <- function(normalize) {
    result <- built(ex$plot_confusion_matrix(cutoff = 0.4, normalize = normalize))$data[[1]]$z
    return(result)
  }
  expect_lt(abs(sum(get_z("all")) - 100), 0.3)
  expect_true(all(abs(colSums(get_z("observed")) - 100) < 0.3))
  expect_true(all(abs(rowSums(get_z("pred")) - 100) < 0.3))
  expect_error(ex$plot_confusion_matrix(normalize = "rows"), "should be one of")
})

test_that("the lift curve shows counts or percentages, with or without the perfect model", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  y <- ex$get_y_binary()
  x <- built(ex$plot_lift_curve(cutoff = 0.5, percentage = FALSE, add_wizard = FALSE))
  expect_length(x$data, 2)
  expect_equal(utils::tail(x$data[[1]]$x, 1), length(y))
  expect_equal(utils::tail(x$data[[1]]$y, 1), sum(y))
  expect_equal(x$layout$shapes[[1]]$x0, length(y) * ex$compute_percentile_from_cutoff(0.5))
  x <- built(ex$plot_lift_curve(cutoff = 0.5))
  expect_length(x$data, 3)
  expect_equal(utils::tail(x$data[[1]]$y, 1), 100)
})

test_that("predicted against observed takes log axes and leaves out values of 0 or less", {
  skip_if_not_installed("xgboost")
  ex <- xgb_regression()
  x <- built(ex$plot_predicted_vs_actual(log_x = TRUE, log_y = TRUE))
  expect_equal(c(x$layout$xaxis$type, x$layout$yaxis$type), c("log", "log"))
  expect_equal(length(x$data[[1]]$x), sum(ex$y > 0 & ex$preds > 0))
  expect_true(all(x$data[[1]]$x > 0))
  expect_equal(built(ex$plot_predicted_vs_actual())$layout$xaxis$type, "linear")
})

test_that("the partial dependence draws as many lines of single rows as asked", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  x <- built(ex$plot_pdp(col = "Age", sample = 50, n_grid_points = 6, n_ice = 7))
  n_grid <- length(x$data[[2]]$x)
  expect_equal(sum(!is.na(x$data[[1]]$x)), 7 * n_grid)
})

test_that("values against a feature: a winsorized axis and the chosen categories", {
  skip_if_not_installed("xgboost")
  ex <- xgb_regression()
  x <- built(ex$plot_y_vs_feature(col = "Deck", winsor = 5))
  expect_equal(unlist(x$layout$yaxis$range), unname(stats::quantile(ex$y, c(0.05, 0.95))))
  lv <- ex$get_ordered_cats("Deck", topx = 3, sort = "freq")
  x <- built(ex$plot_y_vs_feature(col = "Deck", topx = 3, sort = "freq", points = FALSE))
  expect_equal(unlist(x$layout$xaxis$categoryarray), lv)
  expect_true(all(as.character(x$data[[1]]$x) %in% lv))
  expect_false(x$data[[1]]$boxpoints)
  expect_error(ex$plot_y_vs_feature(col = "Deck", winsor = 50), "winsor")
})

test_that("values against a feature leave out rows without a feature value, without a warning", {
  y <- c(1, 2, 3, 4)
  expect_no_warning(x <- built(plot_y_vs_feature(x = factor(c("a", NA, "b", "a")), y = y, is_cat = TRUE)))
  expect_length(x$data[[1]]$y, 3)
  expect_no_warning(x <- built(plot_y_vs_feature(x = c(1, NA, 3, -999), y = y, na_fill = -999)))
  expect_equal(as.vector(x$data[[1]]$y), c(1, 3))
})

test_that("dependence plots leave out outliers but keep the marked row, and order the categories", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  expect_equal(check_inliers(c(1:10, 100, -999), na_fill = -999), c(rep(TRUE, 10), FALSE, TRUE))
  expect_true(all(check_inliers(c(NA, 1, 2))))
  fare <- ex$X_cats$Fare
  hl <- rownames(ex$X_cats)[which.max(fare)]
  keep <- check_inliers(fare, ex$na_fill)
  expect_false(keep[which.max(fare)])
  x <- built(ex$plot_dependence(col = "Fare", remove_outliers = TRUE, highlight_index = hl))
  expect_equal(length(x$data[[1]]$x), sum(keep & fare != ex$na_fill) + 1)
  expect_equal(x$data[[length(x$data)]]$name, hl)
  lv <- ex$get_ordered_cats("Deck", topx = 3, sort = "freq")
  x <- built(ex$plot_dependence(col = "Deck", topx = 3, sort = "freq"))
  expect_equal(unlist(x$layout$xaxis$categoryarray), lv)
  expect_true(all(as.character(x$data[[1]]$x) %in% lv))
  x <- built(ex$plot_interaction_dependence(col = "Deck", interact_col = "Age", topx = 2, sort = "alphabet"))
  expect_equal(unlist(x$layout$xaxis$categoryarray), ex$get_ordered_cats("Deck", topx = 2))
  all_rows <- built(ex$plot_interaction_dependence(col = "Age", interact_col = "Fare"))
  inliers <- built(ex$plot_interaction_dependence(
    col = "Age", interact_col = "Fare",
    remove_outliers = TRUE
  ))
  count_points <- function(x) sum(vapply(x$data, function(t) length(t$x), 0L))
  expect_lt(count_points(inliers), count_points(all_rows))
})

test_that("contributions take vertical bars", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  x <- built(ex$plot_contributions(index = mid_index(ex), topx = 3, orientation = "vertical"))
  expect_equal(x$data[[1]]$orientation, "v")
  expect_equal(as.character(x$data[[1]]$x)[1], "average")
  expect_error(ex$plot_contributions(index = mid_index(ex), orientation = "up"), "should be one of")
})

test_that("the interaction summary is a dot per row with a marked row, or bars", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  hl <- mid_index(ex)
  x <- built(ex$plot_interactions(col = "Sex", topx = 4, detailed = TRUE, highlight_index = hl))
  expect_length(x$layout$yaxis$ticktext, 4)
  expect_true(hl %in% vapply(x$data, function(t) as.character(t$name %||% ""), ""))
  expect_equal(built(ex$plot_interactions(col = "Sex", topx = 4))$data[[1]]$type, "bar")
})

test_that("the percentile of a prediction is its rank among all rows", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  idx <- mid_index(ex)
  i <- match(idx, rownames(ex$X))
  expect_equal(ex$get_prediction_percentile(index = idx), ex$get_pred_percentiles()[i])
  expect_equal(
    ex$get_prediction_percentile(index = idx, pos_label = "Not survived"),
    ex$get_pred_percentiles("Not survived")[i]
  )
  what_if <- ex$get_prediction_percentile(X_row = ex$get_X_row(index = idx))
  expect_lte(abs(what_if - ex$get_pred_percentiles()[i]), 1 / nrow(ex$X) + 1e-12)
  reg <- xgb_regression()
  expect_equal(reg$get_prediction_percentile(index = rownames(reg$X)[which.max(reg$preds)]), 1)
  args <- list(explainer = ex, index = shiny::reactive(idx))
  shiny::testServer(mod_classifier_prediction_summary_server, args = args, {
    session$setInputs(percentile = TRUE)
    expect_match(as.character(output$hero$html), "percentile among all predictions")
    session$setInputs(percentile = FALSE)
    expect_no_match(as.character(output$hero$html), "percentile")
  })
})

test_that("no_permutations offers only the SHAP importances", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  expect_match(as.character(mod_importances_ui("imp", ex)), "permutation")
  expect_no_match(as.character(mod_importances_ui("imp", ex, no_permutations = TRUE)), "permutation")
})

test_that("the new controls of the tabs render", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  pl <- shiny::reactive("Survived")
  shiny::testServer(mod_tab_classifier_performance_server, args = list(explainer = ex, pos_label = pl), {
    session$setInputs(
      "cutoff-cutoff" = 0.4, "cm-percentage" = TRUE, "cm-normalize" = "observed",
      "precision-binning" = "quantiles", "precision-bin_size" = 0.1,
      "precision-quantiles" = 5, "lift-percentage" = FALSE, "lift-wizard" = FALSE
    )
    render_outputs(output, c("cm-plot", "precision-plot", "lift-plot"))
  })
  shiny::testServer(mod_tab_dependence_server, args = list(explainer = ex, pos_label = pl), {
    session$setInputs(
      "summary-summary_type" = "detailed", "summary-depth" = 5,
      "summary-index" = mid_index(ex), "dependence-col" = "Deck",
      "dependence-color_col" = "None", "dependence-cats_topx" = 3,
      "dependence-cats_sort" = "shap", "dependence-remove_outliers" = TRUE,
      "dependence-index" = mid_index(ex)
    )
    render_outputs(output, c("summary-plot", "dependence-plot"))
  })
  shiny::testServer(mod_tab_interactions_server, args = list(explainer = ex, pos_label = pl), {
    session$setInputs(
      "summary-col" = "Sex", "summary-summary_type" = "detailed", "summary-depth" = 4,
      "summary-index" = mid_index(ex), "dependence-col" = "Deck",
      "dependence-interact_col" = "Age", "dependence-remove_outliers" = TRUE,
      "dependence-cats_topx" = 2, "dependence-index" = mid_index(ex)
    )
    render_outputs(output, c("summary-plot", "dependence-plot", "dependence-plot_reverse"))
  })
  shiny::testServer(mod_tab_predictions_server, args = list(explainer = ex, pos_label = pl), {
    session$setInputs(
      "index-index" = mid_index(ex), "contrib_graph-depth" = 4,
      "contrib_graph-orientation" = "vertical", "pdp-col" = "Deck", "pdp-sample" = 50,
      "pdp-gridpoints" = 5, "pdp-n_ice" = 10, "pdp-drop_na" = FALSE,
      "pdp-cats_sort" = "alphabet"
    )
    render_outputs(output, c("contrib_graph-plot", "pdp-plot", "summary-hero"))
  })
  reg <- xgb_regression()
  shiny::testServer(mod_tab_regression_performance_server, args = list(explainer = reg), {
    session$setInputs(
      "pva-log_x" = TRUE, "pva-log_y" = TRUE, "vscol-col" = "Deck",
      "vscol-display" = "observed", "vscol-winsor" = 3, "vscol-cats_topx" = 4,
      "vscol-cats_sort" = "freq", "vscol-points" = FALSE
    )
    render_outputs(output, c("pva-plot", "vscol-plot"))
  })
})

test_that("the panel of category options shows for categorical features only", {
  skip_if_not_installed("xgboost")
  ex <- xgb_classifier()
  panel <- build_cats_panel(shiny::NS("dep"), ex, c("col", "interact_col"), "x")
  condition <- panel$attribs[["data-display-if"]]
  expect_match(condition, "indexOf(input.col)>=0||", fixed = TRUE)
  expect_match(condition, '"Deck"', fixed = TRUE)
  expect_equal(read_topx(NA), NULL)
  expect_equal(read_topx(3.7), 3L)
  expect_equal(read_mark_row(""), NULL)
  expect_equal(read_mark_row("a"), "a")
})
