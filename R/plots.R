# Plotting functions for rexplainerdashboard
#
# Every function here is a pure `data -> plotly figure` transformation with no
# reference to an R6 explainer object, mirroring the Python library's
# `explainer_plots.py` design (kept deliberately decoupled so these are
# reusable/testable outside of Shiny). The explainers' `plot_*()` methods
# call them with the right data.

# colors of the validated reference palette of the dataviz guide: the categorical slots
# in their fixed order, the diverging blue/red pair for the sign of a SHAP value, one-hue
# blue ramps for magnitudes, gray for totals and reference lines, and the chart inks
.series <- c("#257de0", "#f47230", "#00b894", "#f2a600", "#ee7fac", "#008a17", "#6a4ce2", "#ec4647")
.main_color <- "#257de0"
.highlight_color <- "#f47230"
.shap_neg_color <- "#257de0"
.shap_pos_color <- "#ec4647"
.total_color <- "#666666"
.missing_color <- "#c2c2c2"
.ref_color <- "#c2c2c2"
.ref_dark <- "#9c9c9c"
.ice_color <- "#e2e2e2"
.ink <- "#191919"
.ink2 <- "#666666"
.grid_color <- "#e7e7e7"
.font_family <- "system-ui, -apple-system, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif"
.value_ramp <- c(
  "#84b9f3", "#6aabf1", "#519ced", "#338ced", "#257de0", "#2370cd", "#1b64be", "#1757ac",
  "#0f4a96", "#0e3d7e"
)
.count_ramp <- c("#f2f7fe", "#cce3fd", "#9dc8f7", "#6aabf1", "#338ced")

##########################################################################################
# GENERATE RAMP SCALE
##########################################################################################
#' @title Generate a color scale
#' @description Generates a plotly color scale from a ramp of colors, evenly spaced from 0 to 1.
#' @param colors colors from low to high
#' @return list of position and color pairs
#' @keywords internal
#' @examples
#' rexplainerdashboard:::generate_ramp_scale(colors = c("#f2f7fe", "#338ced"))
generate_ramp_scale <- function(colors) {
  result <- lapply(seq_along(colors), function(i) list((i - 1) / (length(colors) - 1), colors[i]))
  return(result)
}

##########################################################################################
# FOLD LEVELS
##########################################################################################
#' @title Fold the rare levels
#' @description Keeps the most frequent levels of a category and folds the rest into "other", with
#'   `NA` as "missing".
#' @details Dots of every color sit side by side in a scatter plot, and only the first three
#'   colors of the palette stay distinguishable in every pair.
#' @param x values of a category
#' @param n number of levels to keep
#' @return factor with at most `n` levels and "other" and "missing"
#' @keywords internal
#' @examples
#' rexplainerdashboard:::fold_levels(x = c("a", "a", "b", "c", "d", NA), n = 2)
fold_levels <- function(x, n = 3) {
  x <- as.character(x)
  x[is.na(x)] <- "missing"
  counts <- sort(table(x[x != "missing"]), decreasing = TRUE)
  keep <- names(counts)[seq_len(min(n, length(counts)))]
  x[!x %in% c(keep, "missing")] <- "other"
  result <- factor(x, levels = c(keep, intersect(c("other", "missing"), unique(x))))
  return(result)
}

##########################################################################################
# GET LEVEL COLORS
##########################################################################################
#' @title Get the colors of the levels
#' @description Gets the color of each level of [fold_levels()]: the palette in order, and gray for
#'   "other" and "missing".
#' @param groups factor from [fold_levels()]
#' @return character vector of colors, one per level
#' @keywords internal
#' @examples
#' groups <- rexplainerdashboard:::fold_levels(
#'   x = c("a", "a", "b", "c", "d", NA),
#'   n = 2
#' )
#' rexplainerdashboard:::get_level_colors(groups = groups)
get_level_colors <- function(groups) {
  result <- .series[seq_len(nlevels(groups))]
  result[levels(groups) %in% c("other", "missing")] <- .missing_color
  return(result)
}

##########################################################################################
# STYLE PLOT
##########################################################################################
#' @title Style a plot
#' @description Gives a plotly figure the common look of the package.
#' @details The look: the system font, a quiet solid hairline grid and axes, the legend above the
#'   plot, and room between bars.
#' @param fig a plotly figure
#' @return the styled figure
#' @importFrom plotly %>% layout
#' @keywords internal
#' @examples
#' fig <- plotly::plot_ly(x = 1:3, y = c(2, 1, 3), type = "bar")
#' fig <- rexplainerdashboard:::style_plot(fig = fig)
style_plot <- function(fig) {
  axis <- list(
    gridcolor = .grid_color, linecolor = .ref_color, zerolinecolor = .ref_color,
    tickfont = list(color = .ink2), automargin = TRUE
  )
  legend <- list(orientation = "h", x = 0, xanchor = "left", y = 1.02, yanchor = "bottom")
  result <- fig %>%
    plotly::layout(
      font = list(family = .font_family, size = 12, color = .ink), xaxis = axis, yaxis = axis,
      legend = legend, paper_bgcolor = "rgba(0,0,0,0)", plot_bgcolor = "rgba(0,0,0,0)",
      bargap = 0.35, hoverlabel = list(font = list(family = .font_family))
    )
  return(result)
}

##########################################################################################
# WRAP LABELS
##########################################################################################
#' @title Wrap long labels
#' @description Breaks the labels that are longer than `width` characters into lines, for the
#'   ticks of a plot.
#' @details A line ends after "_", a space, "." or "-" where it can, so a long feature name such as
#'   "No_of_siblings_plus_spouses_on_board" does not squeeze the bars on a phone. The lines are
#'   joined by "<br>", which plotly draws as a line break.
#' @param x character vector of labels
#' @param width most characters on a line
#' @return character vector of labels
#' @keywords internal
#' @examples
#' rexplainerdashboard:::wrap_labels(
#'   x = c("Age", "No_of_siblings_plus_spouses_on_board"),
#'   width = 20
#' )
wrap_labels <- function(x, width = 20) {
  x <- as.character(x)
  result <- x
  for (i in which(!is.na(x) & nchar(x) > width)) {
    pieces <- regmatches(x[i], gregexpr("[^_ .-]*[_ .-]*", x[i]))[[1]]
    pieces <- pieces[nzchar(pieces)]
    lines <- character(0)
    line <- ""
    for (piece in pieces) {
      if (nzchar(line) && nchar(line) + nchar(piece) > width) {
        lines <- c(lines, line)
        line <- ""
      }
      line <- paste0(line, piece)
    }
    lines <- c(lines, line)
    # a piece without a break that is longer than width is cut every width characters
    lines <- unlist(lapply(lines, function(l) {
      substring(
        l, seq(1, nchar(l), by = width),
        seq(width, nchar(l) + width - 1, by = width)
      )
    }))
    result[i] <- paste(trimws(lines, which = "right"), collapse = "<br>")
  }
  return(result)
}

##########################################################################################
# GET SHAP AXIS TITLE
##########################################################################################
#' @title Get the SHAP axis title
#' @description Gets the axis title of SHAP values on the scale they are on.
#' @param model_output "raw", "logodds" or "probability"
#' @return character string
#' @keywords internal
#' @examples
#' rexplainerdashboard:::get_shap_axis_title(model_output = "logodds")
get_shap_axis_title <- function(model_output = "raw") {
  result <- switch(model_output %||% "raw",
    "logodds" = "SHAP value (log-odds)",
    "probability" = "SHAP value (probability)",
    "SHAP value"
  )
  return(result)
}

##########################################################################################
# COMPUTE COLOR POSITION
##########################################################################################
#' @title Compute color positions
#' @description Computes the position from 0 to 1 of each value on a color scale.
#' @details Numbers are clipped to their 5th and 95th percentiles, so a few extreme values do not
#'   wash out the rest; categories go by level. Missing values and the `na_fill` value get `NA`.
#' @param v feature values
#' @param na_fill value that stands for a missing value
#' @return numeric vector from 0 to 1, `NA` for missing values
#' @importFrom stats quantile
#' @keywords internal
#' @examples
#' rexplainerdashboard:::compute_color_position(
#'   v = c(1, 5, 10, -999),
#'   na_fill = -999
#' )
compute_color_position <- function(v, na_fill = NULL) {
  if (is.numeric(v)) {
    v <- as.numeric(v)
    if (!is.null(na_fill)) {
      v[!is.na(v) & v == na_fill] <- NA
    }
    if (all(is.na(v))) {
      return(v)
    }
    rng <- stats::quantile(v, c(0.05, 0.95), na.rm = TRUE, names = FALSE)
    if (rng[2] <= rng[1]) {
      rng <- range(v, na.rm = TRUE)
    }
    if (rng[2] <= rng[1]) {
      return(ifelse(is.na(v), NA_real_, 0.5))
    }
    return((pmin(pmax(v, rng[1]), rng[2]) - rng[1]) / (rng[2] - rng[1]))
  }
  f <- as.factor(v)
  if (nlevels(f) <= 1) {
    return(ifelse(is.na(f), NA_real_, 0.5))
  }
  result <- (as.numeric(f) - 1) / (nlevels(f) - 1)
  return(result)
}

##########################################################################################
# FORMAT VALUE TEXT
##########################################################################################
#' @title Format feature values
#' @description Formats feature values as text, with the `na_fill` value shown as "missing".
#' @param v feature values
#' @param na_fill value that stands for a missing value
#' @return character vector
#' @keywords internal
#' @examples
#' rexplainerdashboard:::format_value_text(v = c(22, -999), na_fill = -999)
format_value_text <- function(v, na_fill = NULL) {
  txt <- as.character(v)
  if (is.numeric(v) && !is.null(na_fill)) {
    txt[!is.na(v) & v == na_fill] <- "missing"
  }
  return(txt)
}

##########################################################################################
# PLOT IMPORTANCES
##########################################################################################
#' @title Plot feature importances
#' @description Plots feature importances as horizontal bars, the most important on top.
#' @param importance_df data frame with a `Feature` column and one numeric column (`MeanAbsShap`,
#'   `Importance`, ...)
#' @param descriptions named character vector of feature descriptions, shown on hover
#' @param units units of the values, shown on hover
#' @param source plotly source id, for click events in Shiny
#' @param title title of the plot
#' @return plotly figure
#' @importFrom plotly %>% event_register layout plot_ly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' importances <- explainer$get_importances_df(kind = "shap")
#' fig <- plot_importances(
#'   importance_df = importances, descriptions = unlist(feature_descriptions),
#'   title = "Mean absolute SHAP value"
#' )
#' if (interactive()) fig
plot_importances <- function(importance_df, descriptions = NULL, units = "", source = "A",
                             title = "Feature importances") {
  value_col <- setdiff(names(importance_df), "Feature")[1]
  df <- importance_df[order(importance_df[[value_col]]), , drop = FALSE]
  hover <- paste0(df$Feature, ": ", signif(df[[value_col]], 3), if (nzchar(units)) paste0(" ", units))
  if (!is.null(descriptions)) {
    d <- unname(descriptions[df$Feature])
    hover <- ifelse(is.na(d) | d == "", hover, paste0(hover, "<br>", d))
  }
  result <- plotly::plot_ly(
    x = df[[value_col]], y = factor(df$Feature, levels = df$Feature), type = "bar",
    orientation = "h", source = source, marker = list(color = .main_color), text = hover,
    hoverinfo = "text", textposition = "none", customdata = df$Feature
  ) %>%
    plotly::layout(
      title = title, xaxis = list(title = get_value_title(value_col)),
      yaxis = list(
        title = "", tickmode = "array", tickvals = df$Feature,
        ticktext = wrap_labels(df$Feature)
      )
    ) %>%
    plotly::event_register("plotly_click")
  return(style_plot(result))
}

##########################################################################################
# PLOT CONFUSION MATRIX
##########################################################################################
#' @title Plot a confusion matrix
#' @description Plots a confusion matrix as a heatmap of counts or percentages.
#' @details The colors follow the percentages of `normalize`: of all rows, of each observed class
#'   (each column adds up to 100) or of each predicted class (each row adds up to 100).
#' @param cm square matrix with the predicted classes in rows and the observed classes in columns,
#'   as from `ClassifierExplainer$compute_confusion_matrix()`
#' @param percentage show percentages instead of counts
#' @param labels names of the classes
#' @param normalize percentages of "all" rows, of each "observed" class or of each "pred"(icted)
#'   class
#' @return plotly figure
#' @importFrom plotly %>% layout plot_ly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' cm <- explainer$compute_confusion_matrix(cutoff = 0.5)
#' fig <- plot_confusion_matrix(
#'   cm = cm,
#'   percentage = TRUE,
#'   labels = rownames(cm),
#'   normalize = "observed"
#' )
#' if (interactive()) fig
plot_confusion_matrix <- function(cm, percentage = TRUE, labels = c("neg", "pos"),
                                  normalize = c("all", "observed", "pred")) {
  normalize <- match.arg(normalize)
  cm <- unclass(cm)
  total <- switch(normalize,
    "all" = sum(cm),
    "observed" = matrix(colSums(cm), nrow(cm), ncol(cm), byrow = TRUE),
    "pred" = matrix(rowSums(cm), nrow(cm), ncol(cm))
  )
  pct <- round(100 * cm / total, 1)
  pct[!is.finite(pct)] <- 0
  txt <- if (percentage) paste0(pct, "%") else as.character(cm)
  hover <- paste0(
    "Actual: ", rep(labels, each = nrow(cm)), "<br>Predicted: ", rep(labels, ncol(cm)),
    "<br>", cm, " (", pct, "%)"
  )
  result <- plotly::plot_ly(
    x = labels, y = labels, z = pct, type = "heatmap",
    colorscale = generate_ramp_scale(.count_ramp), showscale = FALSE, xgap = 2, ygap = 2,
    textfont = list(color = .ink), text = matrix(txt, nrow = nrow(cm)),
    texttemplate = "%{text}", hovertext = matrix(hover, nrow = nrow(cm)),
    hoverinfo = "text"
  ) %>%
    plotly::layout(
      title = "Confusion Matrix",
      xaxis = list(title = "Actual", side = "bottom", type = "category"),
      yaxis = list(title = "Predicted", autorange = "reversed", type = "category")
    )
  return(style_plot(result))
}

##########################################################################################
# GET CUTOFF POINT
##########################################################################################
#' @title Get the point of a cutoff
#' @description Finds the point of a probability cutoff on a curve whose thresholds decrease.
#' @details "Positive when p >= cutoff" is the point of the smallest threshold at or above the
#'   cutoff.
#' @param thresholds decreasing thresholds of the curve
#' @param cutoff probability cutoff
#' @return position of the point
#' @keywords internal
#' @examples
#' rexplainerdashboard:::get_cutoff_point(
#'   thresholds = c(Inf, 0.9, 0.6, 0.4, 0.1),
#'   cutoff = 0.5
#' )
get_cutoff_point <- function(thresholds, cutoff) {
  result <- max(which(thresholds >= cutoff))
  return(result)
}

##########################################################################################
# PLOT ROC AUC
##########################################################################################
#' @title Plot a ROC curve
#' @description Plots the ROC curve with its area under the curve and the point of a cutoff.
#' @param roc list with `fpr`, `tpr`, `thresholds` and `score`, from
#'   `ClassifierExplainer$compute_roc_auc_curve()`
#' @param cutoff probability cutoff to mark; `NULL` for none
#' @return plotly figure
#' @importFrom plotly %>% add_trace layout plot_ly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' fig <- plot_roc_auc(roc = explainer$compute_roc_auc_curve(), cutoff = 0.5)
#' if (interactive()) fig
plot_roc_auc <- function(roc, cutoff = NULL) {
  p <- plotly::plot_ly() %>%
    plotly::add_trace(
      x = roc$fpr, y = roc$tpr, type = "scatter", mode = "lines",
      name = sprintf("ROC (AUC=%.3f)", roc$score), line = list(color = .main_color)
    ) %>%
    plotly::add_trace(
      x = c(0, 1), y = c(0, 1), type = "scatter", mode = "lines",
      line = list(color = .ref_color, width = 1), name = "random", showlegend = FALSE
    )
  if (!is.null(cutoff)) {
    i <- get_cutoff_point(roc$thresholds, cutoff)
    p <- p %>%
      plotly::add_trace(
        x = roc$fpr[i], y = roc$tpr[i], type = "scatter", mode = "markers",
        marker = list(size = 10, color = .ink, line = list(color = "#ffffff", width = 2)),
        name = sprintf("cutoff=%.2f", cutoff)
      )
  }
  result <- p %>%
    plotly::layout(
      title = "ROC AUC Curve", xaxis = list(title = "False Positive Rate"),
      yaxis = list(title = "True Positive Rate")
    )
  return(style_plot(result))
}

##########################################################################################
# PLOT PR AUC
##########################################################################################
#' @title Plot a precision-recall curve
#' @description Plots the precision-recall curve with its average precision and the point of a
#'   cutoff.
#' @param pr list with `precision`, `recall`, `thresholds` and `score`, from
#'   `ClassifierExplainer$compute_pr_auc_curve()`
#' @param cutoff probability cutoff to mark; `NULL` for none
#' @return plotly figure
#' @importFrom plotly %>% add_trace layout plot_ly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' fig <- plot_pr_auc(pr = explainer$compute_pr_auc_curve(), cutoff = 0.5)
#' if (interactive()) fig
plot_pr_auc <- function(pr, cutoff = NULL) {
  p <- plotly::plot_ly() %>%
    plotly::add_trace(
      x = pr$recall, y = pr$precision, type = "scatter", mode = "lines",
      name = sprintf("PR (AUC=%.3f)", pr$score), line = list(color = .main_color)
    )
  if (!is.null(cutoff)) {
    i <- get_cutoff_point(pr$thresholds, cutoff)
    p <- p %>%
      plotly::add_trace(
        x = pr$recall[i], y = pr$precision[i], type = "scatter", mode = "markers",
        marker = list(size = 10, color = .ink, line = list(color = "#ffffff", width = 2)),
        name = sprintf("cutoff=%.2f", cutoff)
      )
  }
  result <- p %>%
    plotly::layout(
      title = "Precision-Recall Curve", xaxis = list(title = "Recall"),
      yaxis = list(title = "Precision", range = c(0, 1.05))
    )
  return(style_plot(result))
}

##########################################################################################
# PLOT PRECISION
##########################################################################################
#' @title Plot the calibration
#' @description Plots the observed share of positives against the predicted probability, per bin.
#' @details When `precision_df` has a column `precision_<k>` per class (the `multiclass` table),
#'   every class gets a line, the positive class a thick one: the share of each class among the
#'   rows of a bin.
#' @param precision_df data frame from `ClassifierExplainer$get_precision_df()`
#' @param cutoff probability cutoff, drawn as a vertical line; `NULL` for none
#' @param labels names of the classes, for the lines of the `multiclass` table
#' @param pos_label number of the positive class, for the lines of the `multiclass` table; `NULL`
#'   for the last
#' @return plotly figure
#' @importFrom plotly %>% add_trace layout plot_ly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' fig <- plot_precision(
#'   precision_df = explainer$get_precision_df(bin_size = 0.1),
#'   cutoff = 0.5
#' )
#' if (interactive()) fig
plot_precision <- function(precision_df, cutoff = NULL, labels = NULL, pos_label = NULL) {
  df <- precision_df
  hover <- paste0("bin ", round(df$p_min, 2), "-", round(df$p_max, 2), ": ", df$count, " rows")
  size <- pmin(22, 8 + df$count / max(df$count) * 14)
  class_cols <- grep("^precision_[0-9]+$", names(df), value = TRUE)
  p <- plotly::plot_ly()
  if (length(class_cols) == 0) {
    p <- p %>%
      plotly::add_trace(
        x = df$p_avg, y = df$precision, type = "scatter", mode = "lines+markers",
        marker = list(size = size, color = .main_color, line = list(color = "#ffffff", width = 2)),
        name = "observed precision", line = list(color = .main_color), text = hover,
        hoverinfo = "text+y"
      )
  } else {
    k <- length(class_cols)
    labels <- labels %||% paste("class", seq_len(k))
    pl <- pos_label %||% k
    # the positive class first and thick; every class keeps its own color of the palette
    for (i in c(pl, setdiff(seq_len(k), pl))) {
      color <- .series[(i - 1) %% length(.series) + 1]
      p <- p %>%
        plotly::add_trace(
          x = df$p_avg, y = df[[paste0("precision_", i)]], type = "scatter",
          mode = "lines+markers",
          name = if (i == pl) paste(labels[i], "(positive class)") else labels[i],
          line = list(color = color, width = if (i == pl) 4 else 2),
          marker = list(
            size = if (i == pl) size else 6, color = color,
            line = list(color = "#ffffff", width = 1)
          ),
          text = hover, hoverinfo = "text+y+name"
        )
    }
  }
  y_title <- if (length(class_cols) == 0) "Observed share positive" else "Observed share of each class"
  result <- p %>%
    plotly::add_trace(
      x = c(0, 1), y = c(0, 1), type = "scatter", mode = "lines",
      line = list(color = .ref_color, width = 1), name = "perfectly calibrated"
    ) %>%
    plotly::layout(
      title = "Precision plot", xaxis = list(title = "Predicted probability", range = c(0, 1)),
      yaxis = list(title = y_title, range = c(0, 1)),
      shapes = if (!is.null(cutoff)) list(generate_vline(cutoff)) else list()
    )
  return(style_plot(result))
}

##########################################################################################
# GENERATE VLINE
##########################################################################################
#' @title Generate a vertical line
#' @description Generates a vertical line for the `shapes` of a plotly layout.
#' @param x position of the line
#' @return list that describes the line
#' @keywords internal
#' @examples
#' line <- rexplainerdashboard:::generate_vline(x = 2)
#' fig <- plotly::plot_ly(
#'   x = 1:3,
#'   y = c(2, 1, 3),
#'   type = "scatter",
#'   mode = "lines"
#' )
#' fig <- plotly::layout(p = fig, shapes = list(line))
generate_vline <- function(x) {
  result <- list(type = "line", x0 = x, x1 = x, y0 = 0, y1 = 1, yref = "paper", line = list(color = .ink2, width = 1))
  return(result)
}

##########################################################################################
# PLOT LIFT CURVE
##########################################################################################
#' @title Plot a lift curve
#' @description Plots the share of the positives found when the rows with the highest predictions
#'   are taken first.
#' @details The curve is drawn against a random order and, with `add_wizard=TRUE`, a perfect model.
#' @param lift_df data frame from `ClassifierExplainer$get_liftcurve_df()`
#' @param percentile share of rows above the cutoff, drawn as a vertical line; `NULL` for none
#' @param add_wizard also draw the perfect model
#' @param percentage percentages of the rows and of the positives instead of counts
#' @return plotly figure
#' @importFrom plotly %>% add_trace layout plot_ly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' fig <- plot_lift_curve(
#'   lift_df = explainer$get_liftcurve_df(),
#'   percentile = 0.3
#' )
#' if (interactive()) fig
plot_lift_curve <- function(lift_df, percentile = NULL, add_wizard = TRUE, percentage = TRUE) {
  n <- nrow(lift_df)
  n_pos <- sum(lift_df$y)
  if (percentage) {
    x <- 100 * c(0, lift_df$percentage)
    y <- 100 * c(0, lift_df$cumulative_percentage_pos)
    x_end <- 100
    y_end <- 100
    x_title <- "% of rows, highest predicted first"
    y_title <- "% of positives found"
  } else {
    x <- c(0, seq_len(n))
    y <- c(0, cumsum(lift_df$y))
    x_end <- n
    y_end <- n_pos
    x_title <- "Number of rows, highest predicted first"
    y_title <- "Number of positives found"
  }
  p <- plotly::plot_ly() %>%
    plotly::add_trace(
      x = x, y = y, type = "scatter", mode = "lines", name = "model",
      line = list(color = .main_color)
    ) %>%
    plotly::add_trace(
      x = c(0, x_end), y = c(0, y_end), type = "scatter", mode = "lines",
      line = list(color = .ref_color, width = 1), name = "random"
    )
  if (add_wizard) {
    # the perfect model finds all positives first
    p <- p %>%
      plotly::add_trace(
        x = c(0, x_end * n_pos / n, x_end), y = c(0, y_end, y_end), type = "scatter", mode = "lines",
        line = list(color = .ref_dark, width = 1), name = "perfect model"
      )
  }
  cutoff_line <- if (!is.null(percentile)) list(generate_vline(x_end * percentile)) else list()
  result <- p %>%
    plotly::layout(
      title = "Lift Curve", xaxis = list(title = x_title), yaxis = list(title = y_title),
      shapes = cutoff_line
    )
  return(style_plot(result))
}

##########################################################################################
# PLOT CUMULATIVE PRECISION
##########################################################################################
#' @title Plot the cumulative precision
#' @description Plots the share of positives among the rows with the highest predictions.
#' @param lift_df data frame from `ClassifierExplainer$get_liftcurve_df()`
#' @param percentile share of rows above the cutoff, drawn as a vertical line; `NULL` for none
#' @return plotly figure
#' @importFrom plotly %>% layout plot_ly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' fig <- plot_cumulative_precision(
#'   lift_df = explainer$get_liftcurve_df(),
#'   percentile = 0.3
#' )
#' if (interactive()) fig
plot_cumulative_precision <- function(lift_df, percentile = NULL) {
  result <- plotly::plot_ly(lift_df,
    x = ~percentage, y = ~pos_rate, type = "scatter", mode = "lines",
    line = list(color = .main_color), name = "cumulative precision"
  ) %>%
    plotly::layout(
      title = "Cumulative Precision",
      xaxis = list(title = "share of rows (highest scored first)"),
      yaxis = list(title = "Cumulative precision", range = c(0, 1)),
      shapes = if (!is.null(percentile)) list(generate_vline(percentile)) else list()
    )
  return(style_plot(result))
}

##########################################################################################
# PLOT CLASSIFICATION
##########################################################################################
#' @title Plot the classes at a cutoff
#' @description Plots the observed classes below and above the cutoff as stacked bars.
#' @param classification_df data frame from `ClassifierExplainer$get_classification_df()`
#' @param percentage percentages within each group instead of counts
#' @return plotly figure
#' @importFrom plotly %>% add_bars layout plot_ly
#' @importFrom stats ave
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' classes <- explainer$get_classification_df(cutoff = 0.5)
#' fig <- plot_classification(classification_df = classes, percentage = TRUE)
#' if (interactive()) fig
plot_classification <- function(classification_df, percentage = FALSE) {
  df <- classification_df
  if (percentage) {
    df$count <- stats::ave(df$count, df$group, FUN = function(x) if (sum(x) > 0) 100 * x / sum(x) else x)
  }
  df$label <- factor(df$label, levels = unique(df$label))
  df$group <- factor(df$group, levels = unique(df$group))
  # the width of the bars goes to the trace: width in plot_ly() is the width of the figure
  result <- plotly::plot_ly(df, x = ~group, y = ~count, color = ~label, colors = .series[1:2]) %>%
    plotly::add_bars(width = 0.3, marker = list(line = list(color = "#ffffff", width = 2))) %>%
    plotly::layout(
      title = "Classification plot", barmode = "stack", xaxis = list(title = ""),
      yaxis = list(title = if (percentage) "%" else "count")
    )
  return(style_plot(result))
}

##########################################################################################
# PLOT PREDICTED VS ACTUAL
##########################################################################################
#' @title Plot predicted against observed values
#' @description Plots the predicted against the observed values of a regression model.
#' @details On a log axis the values of 0 or less are left out.
#' @param y observed values
#' @param preds predicted values
#' @param target name of the outcome
#' @param units units of the outcome
#' @param log_x log scale for the observed values
#' @param log_y log scale for the predicted values
#' @return plotly figure
#' @importFrom plotly %>% add_trace layout plot_ly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' fig <- plot_predicted_vs_actual(
#'   y = explainer$y, preds = explainer$preds, target = "Fare", units = "$",
#'   log_x = TRUE, log_y = TRUE
#' )
#' if (interactive()) fig
plot_predicted_vs_actual <- function(y, preds, target = "", units = "", log_x = FALSE, log_y = FALSE) {
  ok <- !is.na(y) & !is.na(preds)
  if (log_x) {
    ok <- ok & y > 0
  }
  if (log_y) {
    ok <- ok & preds > 0
  }
  y <- y[ok]
  preds <- preds[ok]
  rng <- range(c(y, preds))
  if (log_x || log_y) {
    rng <- range(c(y, preds)[c(y, preds) > 0])
  }
  result <- plotly::plot_ly(
    x = y, y = preds, type = "scatter", mode = "markers",
    marker = list(
      color = .main_color, opacity = 0.6, size = 8,
      line = list(color = "#ffffff", width = 1)
    )
  ) %>%
    plotly::add_trace(
      x = rng, y = rng, type = "scatter", mode = "lines", line = list(color = .ref_color, width = 1),
      inherit = FALSE
    ) %>%
    plotly::layout(
      title = "Predicted vs Actual", showlegend = FALSE,
      xaxis = list(
        title = trimws(paste("Actual", target, units)),
        type = if (log_x) "log" else "linear"
      ),
      yaxis = list(
        title = trimws(paste("Predicted", target, units)),
        type = if (log_y) "log" else "linear"
      )
    )
  return(style_plot(result))
}

##########################################################################################
# COMPUTE RESIDUALS
##########################################################################################
#' @title Compute residuals
#' @description Computes residuals of one kind: `y - preds`, `preds / y` or `log(preds / y)`.
#' @details The log-ratio is `NA` where the ratio is not positive, without a warning.
#' @param y observed values
#' @param preds predicted values
#' @param kind "difference", "ratio" or "log-ratio"
#' @return numeric vector of residuals
#' @keywords internal
#' @examples
#' rexplainerdashboard:::compute_residuals(
#'   y = c(10, 20, 0),
#'   preds = c(12, 15, 3),
#'   kind = "log-ratio"
#' )
compute_residuals <- function(y, preds, kind = c("difference", "ratio", "log-ratio")) {
  kind <- match.arg(kind)
  if (kind == "difference") {
    return(y - preds)
  }
  ratio <- preds / y
  if (kind == "ratio") {
    return(ratio)
  }
  out <- rep(NA_real_, length(ratio))
  ok <- is.finite(ratio) & ratio > 0
  out[ok] <- log(ratio[ok])
  return(out)
}

##########################################################################################
# PLOT RESIDUALS
##########################################################################################
#' @title Plot residuals
#' @description Plots the residuals against the predicted or the observed values.
#' @details Rows without a ratio (an observed value of 0) are left out.
#' @param y observed values
#' @param preds predicted values
#' @param vs_actual against the observed instead of the predicted values
#' @param residuals "difference", "ratio" or "log-ratio"
#' @return plotly figure
#' @importFrom plotly %>% add_trace layout plot_ly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' fig <- plot_residuals(
#'   y = explainer$y,
#'   preds = explainer$preds,
#'   vs_actual = FALSE,
#'   residuals = "difference"
#' )
#' if (interactive()) fig
plot_residuals <- function(y, preds, vs_actual = FALSE, residuals = c("difference", "ratio", "log-ratio")) {
  residuals <- match.arg(residuals)
  res <- compute_residuals(y, preds, residuals)
  x <- if (vs_actual) y else preds
  ok <- is.finite(res) & is.finite(x)
  ref <- if (residuals == "ratio") 1 else 0
  result <- plotly::plot_ly(
    x = x[ok], y = res[ok], type = "scatter", mode = "markers",
    marker = list(
      color = .main_color, opacity = 0.6, size = 8,
      line = list(color = "#ffffff", width = 1)
    )
  ) %>%
    plotly::add_trace(
      x = range(x[ok]), y = c(ref, ref), type = "scatter", mode = "lines",
      line = list(color = .ref_color, width = 1), inherit = FALSE
    ) %>%
    plotly::layout(
      title = "Residuals", showlegend = FALSE,
      xaxis = list(title = if (vs_actual) "Actual" else "Predicted"),
      yaxis = list(title = paste0("Residual (", residuals, ")"))
    )
  return(style_plot(result))
}

##########################################################################################
# PLOT Y VS FEATURE
##########################################################################################
#' @title Plot values against a feature
#' @description Plots observed, predicted or residual values against the values of one feature.
#' @details A categorical feature gets a box plot per level, a numeric one a scatter plot; missing
#'   values and the `na_fill` value are left out. With `winsor` the y axis shows the values
#'   between the `winsor` and the `100 - winsor` percentile, so a few extreme values do not
#'   squeeze the rest.
#' @param x feature values
#' @param y values to plot
#' @param col_name feature name
#' @param y_name name of `y`
#' @param points show every point on the box plots of a categorical `x`
#' @param is_cat `x` is categorical: a box plot per level
#' @param na_fill value that stands for a missing feature value
#' @param winsor percentage of the lowest and of the highest values of `y` left off the y axis,
#'   from 0 to 49
#' @param cats_order levels of a categorical `x` to show, in order; `NULL` for all
#' @return plotly figure
#' @importFrom plotly %>% layout plot_ly
#' @importFrom stats quantile
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "regression")
#' fig <- plot_y_vs_feature(
#'   x = explainer$X_cats$Sex,
#'   y = explainer$y,
#'   col_name = "Sex",
#'   y_name = "Fare",
#'   is_cat = TRUE,
#'   winsor = 2
#' )
#' if (interactive()) fig
plot_y_vs_feature <- function(x, y, col_name = "", y_name = "y", points = TRUE, is_cat = FALSE, na_fill = NULL,
                              winsor = 0, cats_order = NULL) {
  # plotly leaves out rows with a missing x anyway, with a warning
  ok <- is.finite(y) & !is.na(x)
  if (!is_cat && is.numeric(x) && !is.null(na_fill)) {
    ok <- ok & x != na_fill
  }
  if (is_cat && !is.null(cats_order)) {
    ok <- ok & as.character(x) %in% cats_order
  }
  x <- x[ok]
  y <- y[ok]
  if (is_cat && !is.null(cats_order)) {
    x <- factor(as.character(x), levels = cats_order)
  }
  p <- if (is_cat) {
    plotly::plot_ly(
      x = x, y = y, type = "box", boxpoints = if (points) "all" else FALSE,
      marker = list(color = .main_color)
    )
  } else {
    plotly::plot_ly(
      x = x, y = y, type = "scatter", mode = "markers",
      marker = list(
        color = .main_color, opacity = 0.6, size = 8,
        line = list(color = "#ffffff", width = 1)
      )
    )
  }
  y_axis <- list(title = y_name)
  if (winsor > 0 && length(y) > 0) {
    y_axis$range <- stats::quantile(y, c(winsor, 100 - winsor) / 100, names = FALSE)
  }
  result <- p %>%
    plotly::layout(title = paste(y_name, "vs", col_name), xaxis = list(title = col_name), yaxis = y_axis)
  return(style_plot(result))
}

##########################################################################################
# PLOT SHAP SUMMARY
##########################################################################################
#' @title Plot a SHAP summary
#' @description Plots the SHAP value of every row and feature as a dot, colored by the feature
#'   value.
#' @details Features are sorted by their mean absolute SHAP value, the most important on top. The
#'   `customdata` of each dot holds "feature::index", so a click handler in Shiny knows the feature
#'   and the row without reading the hover text.
#' @param X_cats data frame of feature values, one-hot groups merged
#' @param shap_df data frame of SHAP values with the columns of `X_cats`
#' @param topx number of features, most important first; `NULL` for all
#' @param highlight_index row name to mark in every feature
#' @param source plotly source id, for click events in Shiny
#' @param na_fill value that stands for a missing feature value (gray dots)
#' @param model_output scale of the SHAP values, for the axis title
#' @return plotly figure
#' @importFrom plotly %>% add_trace event_register layout plot_ly
#' @importFrom utils tail
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' fig <- plot_shap_summary(
#'   X_cats = explainer$X_cats, shap_df = explainer$get_shap_values_df_cats(),
#'   topx = 5, model_output = explainer$model_output
#' )
#' if (interactive()) fig
plot_shap_summary <- function(X_cats, shap_df, topx = NULL, highlight_index = NULL, source = "A", na_fill = NULL,
                              model_output = "raw") {
  feats <- names(shap_df)
  ord <- feats[order(colMeans(abs(as.matrix(shap_df))))]
  if (!is.null(topx)) {
    ord <- utils::tail(ord, topx)
  }
  n <- nrow(shap_df)
  jit <- spread_jitter(n)
  parts <- vector("list", length(ord))
  for (i in seq_along(ord)) {
    v <- X_cats[[ord[i]]]
    parts[[i]] <- data.frame(
      feature = ord[i], y = i + jit, shap = shap_df[[ord[i]]],
      color = compute_color_position(v, na_fill), index = rownames(X_cats),
      value = format_value_text(v, na_fill), stringsAsFactors = FALSE
    )
  }
  df <- do.call(rbind, parts)
  # customdata packs "feature::index" so a plotly_click handler can recover
  # both which feature's row was clicked and which observation, without
  # needing to parse rendered hover text (unlike the Python original).
  df$customdata <- paste(df$feature, df$index, sep = "::")
  df$text <- paste0(df$index, "<br>", df$feature, ": ", df$value)
  known <- df[!is.na(df$color), , drop = FALSE]
  unknown <- df[is.na(df$color), , drop = FALSE]
  p <- plotly::plot_ly(source = source) %>%
    plotly::add_trace(
      x = known$shap, y = known$y, type = "scatter", mode = "markers", name = "value",
      marker = list(
        color = known$color, colorscale = generate_ramp_scale(.value_ramp),
        cmin = 0, cmax = 1, size = 8, opacity = 0.8,
        line = list(color = "#ffffff", width = 0.5), showscale = TRUE,
        colorbar = list(
          title = "feature\nvalue", tickvals = c(0, 1),
          ticktext = c("low", "high")
        )
      ),
      text = known$text, customdata = known$customdata,
      hovertemplate = "%{text}<br>SHAP: %{x:.3f}<extra></extra>"
    )
  if (nrow(unknown) > 0) {
    p <- p %>%
      plotly::add_trace(
        x = unknown$shap, y = unknown$y, type = "scatter", mode = "markers", name = "missing",
        marker = list(color = .missing_color, size = 8, opacity = 0.8), text = unknown$text,
        customdata = unknown$customdata,
        hovertemplate = "%{text}<br>SHAP: %{x:.3f}<extra></extra>"
      )
  }
  if (!is.null(highlight_index)) {
    hl <- df[df$index == highlight_index, , drop = FALSE]
    p <- p %>%
      plotly::add_trace(
        x = hl$shap, y = hl$y, type = "scatter", mode = "markers", name = highlight_index,
        marker = list(
          size = 14, color = .highlight_color, symbol = "diamond-open",
          line = list(width = 2)
        ), hoverinfo = "skip"
      )
  }
  result <- p %>%
    plotly::layout(
      title = "SHAP summary plot", showlegend = FALSE,
      yaxis = list(tickvals = seq_along(ord), ticktext = wrap_labels(ord), title = ""),
      xaxis = list(title = get_shap_axis_title(model_output))
    ) %>%
    plotly::event_register("plotly_click")
  return(style_plot(result))
}

##########################################################################################
# PLOT DEPENDENCE
##########################################################################################
#' @title Plot SHAP dependence
#' @description Plots the SHAP values of one feature against its values.
#' @details A second feature can color the dots. Rows where a numeric feature has the `na_fill`
#'   value are left out. For a categorical feature, `cats_order` picks the levels shown and their
#'   order.
#' @param x feature values
#' @param shap_values SHAP values of the feature
#' @param feature_name feature name
#' @param color_values values of a second feature that colors the dots
#' @param color_name name of that feature
#' @param is_cat `x` is categorical: a box plot per level, without colors
#' @param highlight_index row name to mark
#' @param index row names, one per value of `x`
#' @param na_fill value that stands for a missing feature value
#' @param model_output scale of the SHAP values, for the axis title
#' @param y_title title of the y axis; `NULL` for one from `model_output`
#' @param cats_order levels of a categorical `x` to show, in order; `NULL` for all
#' @return plotly figure
#' @importFrom plotly %>% add_trace layout plot_ly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' shap <- explainer$get_shap_values_df_cats()
#' fig <- plot_dependence(
#'   x = explainer$X_cats$Age, shap_values = shap$Age, feature_name = "Age",
#'   color_values = explainer$X_cats$Sex, color_name = "Sex",
#'   index = rownames(explainer$X_cats)
#' )
#' if (interactive()) fig
plot_dependence <- function(x, shap_values, feature_name = "", color_values = NULL, color_name = NULL,
                            is_cat = FALSE, highlight_index = NULL, index = NULL, na_fill = NULL,
                            model_output = "raw", y_title = NULL, cats_order = NULL) {
  index <- index %||% as.character(seq_along(x))
  keep <- !is.na(shap_values) & !is.na(x)
  if (!is_cat && is.numeric(x) && !is.null(na_fill)) {
    keep <- keep & x != na_fill
  }
  if (is_cat && !is.null(cats_order)) {
    keep <- keep & as.character(x) %in% cats_order
  }
  x <- x[keep]
  if (is_cat && !is.null(cats_order)) {
    x <- factor(as.character(x), levels = cats_order)
  }
  shap_values <- shap_values[keep]
  index <- index[keep]
  hover <- paste0(index, "<br>", feature_name, ": ", format_value_text(x, na_fill))
  if (!is.null(color_values)) {
    color_values <- color_values[keep]
    hover <- paste0(hover, "<br>", color_name, ": ", format_value_text(color_values, na_fill))
  }
  if (is_cat) {
    p <- plotly::plot_ly(
      x = x, y = shap_values, type = "box", boxpoints = "all", jitter = 0.4, pointpos = 0,
      marker = list(color = .main_color, size = 6), text = hover, hoverinfo = "text+y"
    )
  } else if (is.null(color_values)) {
    p <- plotly::plot_ly(
      x = x, y = shap_values, type = "scatter", mode = "markers", text = hover,
      hoverinfo = "text+y",
      marker = list(
        size = 8, opacity = 0.7, color = .main_color,
        line = list(color = "#ffffff", width = 1)
      ), customdata = index
    )
  } else if (is.numeric(color_values)) {
    pos <- compute_color_position(color_values, na_fill)
    known <- !is.na(pos)
    p <- plotly::plot_ly() %>%
      plotly::add_trace(
        x = x[known], y = shap_values[known], type = "scatter", mode = "markers",
        text = hover[known], hoverinfo = "text+y", customdata = index[known],
        name = color_name,
        marker = list(
          size = 8, opacity = 0.8, color = pos[known], cmin = 0, cmax = 1,
          colorscale = generate_ramp_scale(.value_ramp), showscale = TRUE,
          colorbar = list(
            title = color_name, tickvals = c(0, 1),
            ticktext = c("low", "high")
          )
        )
      )
    if (any(!known)) {
      p <- p %>%
        plotly::add_trace(
          x = x[!known], y = shap_values[!known], type = "scatter", mode = "markers",
          text = hover[!known], hoverinfo = "text+y", customdata = index[!known],
          name = paste(color_name, "missing"),
          marker = list(size = 8, opacity = 0.8, color = .missing_color)
        )
    }
  } else {
    groups <- fold_levels(color_values)
    p <- plotly::plot_ly(
      x = x, y = shap_values, type = "scatter", mode = "markers", color = groups,
      colors = get_level_colors(groups), text = hover, hoverinfo = "text+y",
      customdata = index, marker = list(size = 8, opacity = 0.8)
    )
  }
  if (!is.null(highlight_index)) {
    i <- match(highlight_index, index)
    if (!is.na(i)) {
      p <- p %>%
        plotly::add_trace(
          x = x[i], y = shap_values[i], type = "scatter", mode = "markers",
          name = highlight_index,
          marker = list(
            size = 14, color = .highlight_color, symbol = "diamond-open",
            line = list(width = 2)
          ), inherit = FALSE
        )
    }
  }
  result <- p %>%
    plotly::layout(
      title = paste("Dependence plot for", feature_name),
      showlegend = !is.null(color_values) && !is_cat, xaxis = list(title = feature_name),
      yaxis = list(title = y_title %||% get_shap_axis_title(model_output))
    )
  return(style_plot(result))
}

##########################################################################################
# PLOT CONTRIBUTIONS
##########################################################################################
#' @title Plot the contributions to a prediction
#' @description Plots how each feature moves one prediction away from the average, as a waterfall.
#' @details The bars run from the average prediction (the base value) through the contribution of
#'   each feature, in the order of `contrib_df`, to the prediction. The features left out of
#'   `contrib_df` (its `rest` attribute) form one more bar, so the bars always end at the
#'   prediction.
#' @param contrib_df data frame from `$get_contrib_df()`, with its attributes
#' @param target name of the outcome, for the title
#' @param higher_is_better positive contributions in red (`TRUE`) or in blue (`FALSE`)
#' @param round number of decimals of the labels
#' @param orientation "horizontal" bars from top to bottom, or "vertical" bars from left to right
#' @return plotly figure
#' @importFrom plotly %>% add_trace layout plot_ly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' contrib <- explainer$get_contrib_df(
#'   index = explainer$get_index(idx = 1),
#'   topx = 4
#' )
#' fig <- plot_contributions(
#'   contrib_df = contrib,
#'   target = "Survival",
#'   orientation = "vertical"
#' )
#' if (interactive()) fig
plot_contributions <- function(contrib_df, target = "", higher_is_better = TRUE, round = 3,
                               orientation = c("horizontal", "vertical")) {
  orientation <- match.arg(orientation)
  base <- attr(contrib_df, "base_value") %||% 0
  n_rest <- attr(contrib_df, "n_rest") %||% 0
  contrib <- contrib_df$Contribution
  labels <- paste0(contrib_df$Feature, " = ", contrib_df$Value)
  if (n_rest > 0) {
    contrib <- c(contrib, attr(contrib_df, "rest"))
    labels <- c(labels, paste0("other features (", n_rest, ")"))
  }
  pred <- attr(contrib_df, "prediction") %||% (base + sum(contrib))
  start <- if (length(contrib) > 0) base + c(0, cumsum(contrib)[-length(contrib)]) else numeric(0)
  up <- if (higher_is_better) .shap_pos_color else .shap_neg_color
  down <- if (higher_is_better) .shap_neg_color else .shap_pos_color
  y <- c("average", labels, "prediction")
  shown <- c(
    formatC(base, format = "f", digits = round), formatC(contrib, format = "f", digits = round, flag = "+"),
    formatC(pred, format = "f", digits = round)
  )
  # only the two totals carry a label: every contribution is in the hover text and the table
  label <- c(shown[1], rep("", length(contrib)), shown[length(shown)])
  colors <- c(.total_color, ifelse(contrib >= 0, up, down), .total_color)
  value_axis <- list(title = get_shap_axis_title(attr(contrib_df, "model_output")))
  label_axis <- list(title = "", tickmode = "array", tickvals = y, ticktext = wrap_labels(y))
  if (orientation == "horizontal") {
    p <- plotly::plot_ly() %>%
      plotly::add_trace(
        y = factor(y, levels = rev(y)), x = c(base, contrib, pred), base = c(0, start, 0),
        type = "bar", orientation = "h", marker = list(color = colors), text = label,
        textposition = "outside", cliponaxis = FALSE,
        hovertext = paste0(y, ": ", shown), hoverinfo = "text"
      ) %>%
      plotly::layout(yaxis = label_axis, xaxis = value_axis)
  } else {
    p <- plotly::plot_ly() %>%
      plotly::add_trace(
        x = factor(y, levels = y), y = c(base, contrib, pred), base = c(0, start, 0),
        type = "bar", orientation = "v", marker = list(color = colors), text = label,
        textposition = "outside", cliponaxis = FALSE,
        hovertext = paste0(y, ": ", shown), hoverinfo = "text"
      ) %>%
      plotly::layout(xaxis = label_axis, yaxis = value_axis)
  }
  result <- p %>%
    plotly::layout(title = paste("Contributions to prediction", target), showlegend = FALSE)
  return(style_plot(result))
}

##########################################################################################
# PLOT PDP
##########################################################################################
#' @title Plot partial dependence
#' @description Plots how the prediction changes with one feature, on average and for single rows.
#' @details A numeric feature gets the ICE lines of single rows in gray and their average; a
#'   categorical feature gets bars of the average. A selected row is drawn in orange.
#' @param pdp list from `$compute_pdp_df()`
#' @param feature_name feature name
#' @param y_title title of the y axis
#' @param n_ice number of ICE lines to draw
#' @return plotly figure
#' @importFrom plotly %>% add_trace layout plot_ly
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' pdp <- explainer$compute_pdp_df(
#'   col = "Age",
#'   index = explainer$get_index(idx = 1),
#'   n_grid_points = 8
#' )
#' fig <- plot_pdp(
#'   pdp = pdp,
#'   feature_name = "Age",
#'   y_title = "Survival = Survived"
#' )
#' if (interactive()) fig
plot_pdp <- function(pdp, feature_name = "", y_title = "Predicted", n_ice = 100) {
  if (isTRUE(pdp$is_cat)) {
    lv <- factor(names(pdp$pdp), levels = names(pdp$pdp))
    p <- plotly::plot_ly() %>%
      plotly::add_trace(
        x = lv, y = as.numeric(pdp$pdp), type = "bar", marker = list(color = .main_color),
        name = "average"
      )
    if (!is.null(pdp$highlight)) {
      p <- p %>%
        plotly::add_trace(
          x = lv, y = pdp$highlight, type = "scatter", mode = "markers", name = "selected row",
          marker = list(color = .highlight_color, size = 12, symbol = "diamond")
        )
    }
  } else {
    grid <- pdp$grid
    ice <- pdp$ice[seq_len(min(nrow(pdp$ice), n_ice)), , drop = FALSE]
    # all ICE lines as one trace, separated by NA gaps: much faster to draw
    ice_x <- rep(c(grid, NA), nrow(ice))
    ice_y <- as.numeric(t(cbind(ice, NA)))
    p <- plotly::plot_ly() %>%
      plotly::add_trace(
        x = ice_x, y = ice_y, type = "scatter", mode = "lines", name = "rows",
        line = list(color = .ice_color, width = 1), hoverinfo = "skip"
      ) %>%
      plotly::add_trace(
        x = grid, y = pdp$pdp, type = "scatter", mode = "lines+markers",
        line = list(color = .main_color, width = 2),
        marker = list(size = 8, line = list(color = "#ffffff", width = 2)), name = "average"
      )
    if (!is.null(pdp$highlight)) {
      p <- p %>%
        plotly::add_trace(
          x = grid, y = pdp$highlight, type = "scatter", mode = "lines+markers",
          line = list(color = .highlight_color, width = 2),
          marker = list(
            size = 8, color = .highlight_color,
            line = list(color = "#ffffff", width = 2)
          ), name = "selected row"
        )
    }
  }
  result <- p %>%
    plotly::layout(
      title = paste("Partial dependence plot for", feature_name),
      xaxis = list(title = feature_name), yaxis = list(title = y_title)
    )
  return(style_plot(result))
}

##########################################################################################
# PLOT TREE PREDICTIONS
##########################################################################################
#' @title Plot the predictions of the trees
#' @description Plots the prediction of each tree for one row as bars.
#' @param tree_df data frame from [get_tree_predictions()]
#' @param final_prediction prediction of the whole model, drawn as a line
#' @param highlight_tree tree to color orange
#' @param y observed value, drawn as a line
#' @param source plotly source id, for click events in Shiny
#' @return plotly figure
#' @importFrom plotly %>% add_trace event_register layout plot_ly
#' @export
#' @examplesIf requireNamespace("ranger", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "ranger")
#' tree_df <- get_tree_predictions(
#'   explainer = explainer,
#'   index = explainer$get_index(idx = 1)
#' )
#' fig <- plot_tree_predictions(
#'   tree_df = tree_df, final_prediction = explainer$get_pred_probas()[1],
#'   highlight_tree = 3
#' )
#' if (interactive()) fig
plot_tree_predictions <- function(tree_df, final_prediction = NULL, highlight_tree = NULL, y = NULL,
                                  source = "A") {
  colors <- rep(.main_color, nrow(tree_df))
  if (!is.null(highlight_tree)) {
    colors[tree_df$tree == highlight_tree] <- .highlight_color
  }
  p <- plotly::plot_ly(source = source) %>%
    plotly::add_trace(
      x = tree_df$tree, y = tree_df$prediction, type = "bar", marker = list(color = colors),
      text = paste0("tree ", tree_df$tree, ": ", round(tree_df$prediction, 3)),
      hoverinfo = "text", textposition = "none", customdata = tree_df$tree, name = "trees"
    )
  if (!is.null(final_prediction)) {
    p <- p %>%
      plotly::add_trace(
        x = range(tree_df$tree), y = c(final_prediction, final_prediction), mode = "lines",
        type = "scatter", line = list(color = .ink, width = 1), name = "final prediction"
      )
  }
  if (!is.null(y)) {
    p <- p %>%
      plotly::add_trace(
        x = range(tree_df$tree), y = c(y, y), mode = "lines", type = "scatter",
        line = list(color = .ref_dark, width = 1), name = "observed"
      )
  }
  result <- p %>%
    plotly::layout(
      title = "Predictions of individual trees", xaxis = list(title = "Tree"),
      yaxis = list(title = "Prediction")
    ) %>%
    plotly::event_register("plotly_click")
  return(style_plot(result))
}

##########################################################################################
# GET VALUE TITLE
##########################################################################################
#' @title Get the axis title of importances
#' @description Gets the axis title of an importance column.
#' @param value_col name of the column
#' @return character string
#' @keywords internal
#' @examples
#' rexplainerdashboard:::get_value_title(value_col = "MeanAbsShap")
get_value_title <- function(value_col) {
  titles <- c(
    MeanAbsShap = "mean |SHAP value|", Importance = "drop in score when shuffled",
    MeanAbsInteraction = "mean |SHAP interaction value|"
  )
  result <- if (value_col %in% names(titles)) titles[[value_col]] else value_col
  return(result)
}
