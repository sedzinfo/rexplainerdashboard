##########################################################################################
# REGRESSION EXPLAINER
##########################################################################################
#' @title Explain a regression model
#' @description Explains a fitted regression model: its predictions, its performance and its SHAP
#'   values.
#' @details Build one with [build_explainer()] (`type="regression"`) or [build_demo_explainer()].
#'   It inherits the fields and methods of [BaseExplainer].
#' @importFrom R6 R6Class
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' explainer$report_metrics()
RegressionExplainer <- R6::R6Class("RegressionExplainer",
  inherit = BaseExplainer,
  public = list(
    #' @description Picks a random row name, optionally within a range of observed or predicted
    #'   values or residuals, or with some feature values.
    #' @param y_min lowest observed value
    #' @param y_max highest observed value
    #' @param pred_min lowest predicted value
    #' @param pred_max highest predicted value
    #' @param residuals_min lowest residual (observed minus predicted)
    #' @param residuals_max highest residual
    #' @param abs_residuals_min lowest absolute residual
    #' @param abs_residuals_max highest absolute residual
    #' @param feature_filters named list: feature -> `list(min=,max=)` for a range, or the values
    #'   to keep; `NA` among them keeps the missing values
    #' @param ... not used
    #' @return row name
    #' @examples
    #' explainer <- build_demo_explainer(type = "regression")
    #' explainer$get_random_index(y_min = 50)
    #' explainer$get_random_index(
    #'   abs_residuals_min = 20,
    #'   feature_filters = list(PassengerClass = 1)
    #' )
    get_random_index = function(y_min = NULL, y_max = NULL, pred_min = NULL, pred_max = NULL,
                                residuals_min = NULL, residuals_max = NULL, abs_residuals_min = NULL,
                                abs_residuals_max = NULL, feature_filters = NULL, ...) {
      keep <- check_feature_filters(self$X_cats, feature_filters, self$na_fill)
      if (!is.null(self$y)) {
        if (!is.null(y_min) || !is.null(y_max)) {
          keep <- keep & check_in_range(self$y, y_min, y_max)
        }
        if (!is.null(residuals_min) || !is.null(residuals_max)) {
          keep <- keep & check_in_range(self$residuals, residuals_min, residuals_max)
        }
        if (!is.null(abs_residuals_min) || !is.null(abs_residuals_max)) {
          keep <- keep & check_in_range(self$abs_residuals, abs_residuals_min, abs_residuals_max)
        }
      }
      if (!is.null(pred_min) || !is.null(pred_max)) {
        keep <- keep & check_in_range(self$preds, pred_min, pred_max)
      }
      cand <- which(keep)
      if (length(cand) == 0) {
        stop("No observations match those filters", call. = FALSE)
      }
      result <- rownames(self$X)[cand[sample.int(length(cand), 1)]]
      return(result)
    },
    #' @description Gets the predicted and the observed value of one row.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param round number of decimals
    #' @return data frame with `target`, `Predicted` and `Observed`
    #' @examples
    #' explainer <- build_demo_explainer(type = "regression")
    #' explainer$get_prediction_result_df(index = explainer$get_index(idx = 3))
    get_prediction_result_df = function(index = NULL, X_row = NULL, round = 3) {
      true_y <- NA
      if (is.null(X_row) && !private$check_stored_index(index)) {
        # a row of set_X_row_func()
        X_row <- self$get_X_row(index = index)
        true_y <- self$get_y(index)
      }
      if (!is.null(X_row)) {
        pred <- private$predict_numeric(X_row)
      } else {
        idx <- self$get_idx(index)
        pred <- self$preds[idx]
        if (!is.null(self$y)) {
          true_y <- self$y[idx]
        }
      }
      result <- data.frame(
        target = self$target, Predicted = round(pred, round),
        Observed = round(true_y, round), stringsAsFactors = FALSE
      )
      return(result)
    },
    #' @description Computes the performance metrics of the predictions.
    #' @details A metric of your own in `show_metrics` is a `function(y,p)` of the observed and the
    #'   predicted values. With `cv` every metric is the mean over the held-out rows of the folds.
    #' @param show_metrics the metrics to compute, in order: names such as `c("rmse","r2")`, or a
    #'   list that may hold functions of your own and new names, such as
    #'   `list("rmse",R2="r2",max_error=function(y,p) max(abs(y-p)))`; `NULL` for all
    #' @return named list: mse, rmse, mae, mape and r2, or the metrics of `show_metrics`
    #' @examples
    #' explainer <- build_demo_explainer(type = "regression")
    #' explainer$compute_metrics()
    #' explainer$compute_metrics(
    #'   show_metrics = list("rmse", max_error = function(y, p) max(abs(y - p)))
    #' )
    compute_metrics = function(show_metrics = NULL) {
      private$check_y()
      sm <- normalize_show_metrics(show_metrics, c("mse", "rmse", "mae", "mape", "r2"))
      parts <- if (is.null(self$cv)) {
        list(list(y = self$y, p = self$preds))
      } else {
        lapply(private$get_cv_folds(), function(f) list(y = self$y[f$test], p = f$pred))
      }
      metrics <- lapply(parts, function(pt) {
        m <- compute_regression_metrics(pt$y, pt$p)
        if (is.null(sm)) {
          return(m)
        }
        lapply(sm, function(f) if (is.function(f)) f(pt$y, pt$p) else m[[f]])
      })
      result <- compute_mean_metrics(metrics)
      return(result)
    },
    #' @description Reports the metrics as a table with a description of each.
    #' @param round number of decimals
    #' @param show_metrics the metrics to show, see `compute_metrics()`; `NULL` for all
    #' @return data frame with `Metric`, `Value` and `Description`
    #' @examples
    #' explainer <- build_demo_explainer(type = "regression")
    #' explainer$report_metrics(round = 2)
    report_metrics = function(round = 3, show_metrics = NULL) {
      m <- self$compute_metrics(show_metrics)
      desc <- list(
        mse = "Mean Squared Error", rmse = "Root Mean Squared Error", mae = "Mean Absolute Error",
        mape = "Mean Absolute Percentage Error (rows with an observed 0 left out)",
        r2 = "R-squared: fraction of variance explained by the model"
      )
      result <- build_metrics_table(m, desc, normalize_show_metrics(show_metrics, names(desc)), round)
      return(result)
    },
    #' @description Plots the predicted against the observed values.
    #' @param log_x log scale for the observed values
    #' @param log_y log scale for the predicted values
    #' @return plotly figure
    #' @examples
    #' explainer <- build_demo_explainer(type = "regression")
    #' fig <- explainer$plot_predicted_vs_actual(log_x = TRUE, log_y = TRUE)
    #' if (interactive()) fig
    plot_predicted_vs_actual = function(log_x = FALSE, log_y = FALSE) {
      private$check_y()
      result <- plot_predicted_vs_actual(self$y, self$preds,
        target = self$target, units = self$units,
        log_x = log_x, log_y = log_y
      )
      return(result)
    },
    #' @description Plots the residuals against the predicted or the observed values.
    #' @param vs_actual against the observed instead of the predicted values
    #' @param residuals "difference", "ratio" or "log-ratio"
    #' @return plotly figure
    #' @examples
    #' explainer <- build_demo_explainer(type = "regression")
    #' fig <- explainer$plot_residuals(vs_actual = TRUE, residuals = "ratio")
    #' if (interactive()) fig
    plot_residuals = function(vs_actual = FALSE, residuals = c("difference", "ratio", "log-ratio")) {
      private$check_y()
      result <- plot_residuals(self$y, self$preds, vs_actual = vs_actual, residuals = match.arg(residuals))
      return(result)
    },
    #' @description Plots the observed, predicted or residual values against one feature.
    #' @param col feature name
    #' @param display "observed", "predicted", "difference", "ratio" or "log-ratio"
    #' @param points show every point on the box plots of a categorical `col`
    #' @param winsor percentage of the lowest and of the highest values left off the y axis, from 0
    #'   to 49
    #' @param topx categorical `col`: number of levels shown; `NULL` for all
    #' @param sort categorical `col`: order of the levels, "alphabet", "freq" or "shap"
    #' @return plotly figure
    #' @examples
    #' explainer <- build_demo_explainer(type = "regression")
    #' fig <- explainer$plot_y_vs_feature(
    #'   col = "PassengerClass",
    #'   display = "observed",
    #'   winsor = 2
    #' )
    #' if (interactive()) fig
    plot_y_vs_feature = function(col,
                                 display = c("observed", "predicted", "difference", "ratio", "log-ratio"),
                                 points = TRUE, winsor = 0, topx = NULL, sort = c("alphabet", "freq", "shap")) {
      display <- match.arg(display)
      sort <- match.arg(sort)
      if (!is.numeric(winsor) || length(winsor) != 1 || !check_in_range(winsor, 0, 49)) {
        stop("winsor must be a number from 0 to 49", call. = FALSE)
      }
      if (display != "predicted") {
        private$check_y()
      }
      y <- switch(display,
        "observed" = self$y,
        "predicted" = self$preds,
        compute_residuals(self$y, self$preds, display)
      )
      y_name <- switch(display,
        "observed" = self$target,
        "predicted" = paste("Predicted", self$target),
        paste0("Residual (", display, ")")
      )
      is_cat <- col %in% self$cat_cols
      cats_order <- if (is_cat) self$get_ordered_cats(col, topx = topx, sort = sort)
      result <- plot_y_vs_feature(self$X_cats[[col]], y,
        col_name = col, y_name = y_name, points = points,
        is_cat = is_cat, na_fill = self$na_fill, winsor = winsor,
        cats_order = cats_order
      )
      return(result)
    }
  ),
  active = list(
    #' @field residuals observed minus predicted values
    residuals = function() {
      private$check_y()
      result <- self$y - self$preds
      return(result)
    },
    #' @field abs_residuals absolute residuals
    abs_residuals = function() {
      result <- abs(self$residuals)
      return(result)
    }
  ),
  private = list(
    # Computes the score of permutation importance: permutation_metric, else R-squared.
    # p: predictions
    # rows: row numbers of y that p belongs to
    # pos_label: not used
    # return: one number
    compute_permutation_score = function(p, rows, pos_label) {
      y <- self$y[rows]
      if (!is.null(self$permutation_metric)) {
        return(as.numeric(self$permutation_metric(y, p))[1])
      }
      result <- 1 - sum((y - p)^2) / sum((y - mean(y))^2)
      return(result)
    }
  )
)

##########################################################################################
# COMPUTE REGRESSION METRICS
##########################################################################################
#' @title Compute the metrics of a regression model
#' @description Computes the MSE, RMSE, MAE, MAPE and R-squared of predicted values.
#' @details The MAPE leaves out the rows with an observed 0.
#' @param y observed values
#' @param p predicted values
#' @return named list: mse, rmse, mae, mape and r2
#' @keywords internal
#' @examples
#' rexplainerdashboard:::compute_regression_metrics(
#'   y = c(1, 2, 3, 4),
#'   p = c(1.5, 2, 2.5, 4.5)
#' )
compute_regression_metrics <- function(y, p) {
  res <- y - p
  result <- list(
    mse = mean(res^2), rmse = sqrt(mean(res^2)), mae = mean(abs(res)),
    mape = mean(abs(res / y)[is.finite(res / y)]), r2 = 1 - sum(res^2) / sum((y - mean(y))^2)
  )
  return(result)
}

##########################################################################################
# BUILD METRICS TABLE
##########################################################################################
#' @title Build the table of metrics
#' @description Builds the table of the metrics with a description of each.
#' @param metrics named list of metric values
#' @param descriptions named list: metric -> description
#' @param show_metrics metrics shown, from `normalize_show_metrics()`; `NULL` for all
#' @param round number of decimals
#' @return data frame with `Metric`, `Value` and `Description`
#' @keywords internal
#' @examples
#' rexplainerdashboard:::build_metrics_table(
#'   metrics = list(rmse = 1.234, own = 0.5),
#'   descriptions = list(rmse = "Root Mean Squared Error"),
#'   show_metrics = list(rmse = "rmse", own = function(y, p) 0.5),
#'   round = 2
#' )
build_metrics_table <- function(metrics, descriptions, show_metrics = NULL, round = 3) {
  base <- if (is.null(show_metrics)) {
    names(metrics)
  } else {
    vapply(show_metrics, function(f) if (is.function(f)) "" else f, "")
  }
  description <- vapply(base, function(b) {
    if (nzchar(b) && !is.null(descriptions[[b]])) descriptions[[b]] else "Metric of your own"
  }, "")
  values <- vapply(metrics, function(v) as.numeric(v)[1], numeric(1))
  result <- data.frame(
    Metric = names(metrics), Value = round(unname(values), round),
    Description = unname(description), row.names = NULL, stringsAsFactors = FALSE
  )
  return(result)
}
