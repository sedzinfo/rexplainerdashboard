##########################################################################################
# BASE EXPLAINER
##########################################################################################
#' @title Explain a fitted model
#' @description Holds a fitted model, its data and its SHAP values, and the methods that explain
#'   them.
#' @details Build one with [build_explainer()] or [build_demo_explainer()]: they give a
#'   `ClassifierExplainer` or a `RegressionExplainer`, which both inherit these fields and methods.
#'
#'   Every method that depends on the class takes a `pos_label` argument: a label such as
#'   "Survived", a class number, or `NULL` for the explainer's own `pos_label`. Regression
#'   explainers ignore it. The class is passed as an argument, not set in `explainer$pos_label`,
#'   so that one explainer can serve several dashboard sessions at once.
#'
#'   The categorical features are the one-hot groups of `cats` and the factor, character and
#'   logical columns of `X` (`cat_cols`): they get box plots, bars of partial dependence and
#'   dropdowns in the what-if tab.
#' @field model the fitted model
#' @field X data frame of the encoded features the model takes
#' @field y observed outcome, or `NULL`
#' @field cats named list: categorical feature -> its one-hot columns of `X`
#' @field X_background reference data for SHAP; `NULL` for `X` (see [compute_shap()])
#' @field shap_method SHAP method, see [compute_shap()]
#' @field model_output scale of the SHAP values: "raw", "logodds" or "probability"
#' @field descriptions named list: feature -> description
#' @field index_name what one row is called, such as "Passenger"
#' @field target name of the outcome
#' @field units units of the outcome (regression)
#' @field na_fill value that stands for a missing value in `X`
#' @field predict_fn `function(model,X)` that gives the predictions, see [predict_model()]
#' @field is_tree_explainer `TRUE` for xgboost, lightgbm, ranger and randomForest models
#' @field tree_backend "xgboost", "lightgbm", "ranger", "randomForest" or `NA`
#' @field cache environment of the results computed once (merged SHAP values, tree tables)
#' @field interaction_rows SHAP interaction values are computed for at most this many evenly
#'   spaced rows
#' @field cats_notencoded named list: one-hot group -> the level of the rows that have none of its
#'   columns set; a group that is not in it gives such rows `NA`
#' @field shap_kwargs named list of extra arguments of the SHAP backend, see [compute_shap()]
#' @field permutation_metric `function(y,p)` that scores the predictions for the permutation
#'   importances, higher is better; `NULL` for the ROC AUC (classifiers) or R-squared (regression)
#' @field cv number of cross-validation folds of the metrics and permutation importances; `NULL`
#'   for none
#' @field fit_fn `function(X,y)` that fits the model again on the rows of one fold (with `cv`)
#' @importFrom plotly %>% layout
#' @importFrom R6 R6Class
#' @importFrom shapviz get_baseline get_shap_interactions get_shap_values mshapviz shapviz
#' @importFrom stats quantile setNames
#' @importFrom utils head modifyList object.size
#' @export
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' explainer
#' inherits(explainer, "BaseExplainer")
BaseExplainer <- R6::R6Class("BaseExplainer",
  public = list(
    model = NULL,
    X = NULL,
    y = NULL,
    cats = NULL,
    X_background = NULL,
    shap_method = NULL,
    model_output = "raw",
    descriptions = NULL,
    index_name = "index",
    target = "target",
    units = "",
    na_fill = -999,
    predict_fn = NULL,
    is_tree_explainer = FALSE,
    tree_backend = NA_character_,
    cache = NULL,
    interaction_rows = 2000,
    cats_notencoded = NULL,
    shap_kwargs = NULL,
    permutation_metric = NULL,
    cv = NULL,
    fit_fn = NULL,
    #' @description Creates an explainer; [build_explainer()] is the usual way.
    #' @param model a fitted model
    #' @param X data frame of the encoded features the model takes
    #' @param y observed outcome, optional
    #' @param cats one-hot groups: a named list such as `list(Sex=c("Sex_female","Sex_male"))`, or
    #'   prefixes such as `c("Sex","Deck")` (every column that starts with `Sex_` joins `Sex`)
    #' @param X_background reference data for SHAP; `NULL` for `X`
    #' @param shap SHAP method; "guess" picks one from the class of the model
    #' @param descriptions named list: feature -> description
    #' @param index_name what one row is called, such as "Passenger"
    #' @param target name of the outcome
    #' @param units units of the outcome (regression)
    #' @param na_fill value that stands for a missing value in `X`
    #' @param predict_fn `function(model,X)` that gives the predictions; `NULL` for
    #'   [predict_model()]
    #' @param cats_notencoded named list: one-hot group -> the level shown for the rows that have
    #'   none of its columns set, such as `list(Deck="Unknown")`; other groups show `NA`
    #' @param shap_kwargs named list of extra arguments of the SHAP backend, see [compute_shap()]
    #' @param permutation_metric `function(y,p)` that scores the predictions for the permutation
    #'   importances, higher is better: `y` is 0/1 for the class (classifiers) or the observed
    #'   values, `p` the probabilities or predictions; `NULL` for the ROC AUC or R-squared
    #' @param cv number of cross-validation folds: the metrics and permutation importances are then
    #'   averaged over models fitted again by `fit_fn`; pass the training data as `X` and `y`
    #' @param fit_fn `function(X,y)` that returns the model fitted on `X` and `y`, needed with `cv`
    #' @return a new explainer
    #' @examples
    #' d <- get_titanic_fare()
    #' cols <- c("Age", "PassengerClass")
    #' model <- stats::lm(y ~ ., data = cbind(d$X_train[, cols], y = d$y_train))
    #' explainer <- RegressionExplainer$new(
    #'   model = model, X = d$X_test[1:50, cols], y = d$y_test[1:50],
    #'   target = "Fare", units = "$"
    #' )
    initialize = function(model, X, y = NULL, cats = NULL, X_background = NULL, shap = "guess", descriptions = NULL,
                          index_name = "index", target = "target", units = "", na_fill = -999, predict_fn = NULL,
                          cats_notencoded = NULL, shap_kwargs = NULL, permutation_metric = NULL, cv = NULL,
                          fit_fn = NULL) {
      X <- as.data.frame(X)
      if (!is.null(y) && length(y) != nrow(X)) {
        stop("y has ", length(y), " values but X has ", nrow(X), " rows", call. = FALSE)
      }
      if (!is.null(permutation_metric) && !is.function(permutation_metric)) {
        stop("permutation_metric must be a function(y,p)", call. = FALSE)
      }
      if (!is.null(cv)) {
        if (length(cv) != 1 || is.na(cv) || cv < 2 || cv > nrow(X)) {
          stop("cv must be a number of folds from 2 to the number of rows", call. = FALSE)
        }
        if (is.null(y)) {
          stop("cv needs the observed outcome y", call. = FALSE)
        }
        if (!is.function(fit_fn)) {
          stop("cv needs fit_fn=function(X,y), which fits the model on the rows of a fold",
            call. = FALSE
          )
        }
      }
      self$model <- model
      self$X <- X
      self$y <- y
      self$cats <- normalize_cats(cats, X)
      self$cats_notencoded <- normalize_cats_notencoded(cats_notencoded, self$cats)
      self$shap_kwargs <- as.list(shap_kwargs)
      self$permutation_metric <- permutation_metric
      self$cv <- if (is.null(cv)) NULL else as.integer(cv)
      self$fit_fn <- fit_fn
      self$X_background <- if (is.null(X_background)) NULL else as.data.frame(X_background)
      self$shap_method <- if (identical(shap, "guess")) guess_shap_method(model) else shap
      self$model_output <- get_shap_output_scale(
        self$shap_method,
        inherits(self, "ClassifierExplainer")
      )
      self$descriptions <- as.list(descriptions %||% list())
      self$index_name <- index_name
      self$target <- target
      self$units <- units
      self$na_fill <- na_fill
      self$predict_fn <- predict_fn %||% predict_model
      self$tree_backend <- get_tree_backend(model)
      self$is_tree_explainer <- !is.na(self$tree_backend)
      {
        self$cache <- new.env(parent = emptyenv())
        return(invisible(self))
      }
    },
    #' @description Runs the slow computations now: predictions, SHAP values and permutation
    #'   importances.
    #' @details Run it before a dashboard starts, so that the first views are quick.
    #' @return the explainer, invisibly
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$calculate_properties()
    calculate_properties = function() {
      invisible(self$preds)
      invisible(self$shap)
      if (!is.null(self$y)) {
        invisible(self$compute_permutation_importances())
      }
      return(invisible(self))
    },
    #' @description Gets the row number of a row name.
    #' @param index a row name of `X`
    #' @return row number
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_idx(index = "Palsson, Master. Gosta Leonard")
    get_idx = function(index) {
      idx <- match(as.character(index), rownames(self$X))
      if (is.na(idx)) {
        stop("index not found: ", index, call. = FALSE)
      }
      return(idx)
    },
    #' @description Gets the row name of a row number.
    #' @param idx row number
    #' @return row name
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_index(idx = 3)
    get_index = function(idx) {
      result <- rownames(self$X)[idx]
      return(result)
    },
    #' @description Checks whether `index` names a row: a row of `X`, a row of the list of
    #'   `set_index_list_func()`, or a row that the function of `set_index_exists_func()` accepts.
    #' @param index row names
    #' @return `TRUE` or `FALSE` for each row name
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$check_index(index = "Palsson, Master. Gosta Leonard")
    check_index = function(index) {
      index <- as.character(index)
      result <- index %in% rownames(self$X)
      if (!is.null(private$.index_list_func)) {
        result <- result | index %in% self$get_index_list()
      }
      if (!is.null(private$.index_exists_func)) {
        for (i in which(!result & !is.na(index))) {
          result[i] <- isTRUE(as.logical(private$.index_exists_func(index[i])))
        }
      }
      return(result)
    },
    #' @description Gets the row names that the dashboard offers: the row names of `X`, or the list
    #'   of the function set by `set_index_list_func()`.
    #' @details The list of the function is read once and kept; `reset_index_list()` reads it again.
    #' @return character vector of row names
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' head(explainer$get_index_list())
    get_index_list = function() {
      if (is.null(private$.index_list_func)) {
        return(rownames(self$X))
      }
      if (is.null(private$.index_list)) {
        private$.index_list <- as.character(private$.index_list_func())
      }
      result <- private$.index_list
      return(result)
    },
    #' @description Reads the list of row names of `set_index_list_func()` again.
    #' @return the explainer, invisibly
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$set_index_list_func(
    #'   func = function() c(rownames(explainer$X), "new passenger")
    #' )
    #' explainer$reset_index_list()
    reset_index_list = function() {
      private$.index_list <- NULL
      return(invisible(self))
    },
    #' @description Sets a function that lists the row names the dashboard offers, such as the keys
    #'   of a database table.
    #' @details Rows that are not in `X` need `set_X_row_func()` too. The list is read once, on
    #'   first use; `reset_index_list()` reads it again.
    #' @param func `function()` that returns the row names
    #' @return the explainer, invisibly
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$set_index_list_func(
    #'   func = function() c(rownames(explainer$X), "new passenger")
    #' )
    #' tail(explainer$get_index_list(), 2)
    set_index_list_func = function(func) {
      if (!is.function(func)) {
        stop("func must be a function() that returns row names", call. = FALSE)
      }
      private$.index_list_func <- func
      private$.index_list <- NULL
      return(invisible(self))
    },
    #' @description Sets a function that checks whether a row name that `X` does not have exists in
    #'   another source.
    #' @details The dashboard then lets you type any row name in its row selectors, and
    #'   `check_index()` asks this function about the names it does not know.
    #' @param func `function(index)` that returns `TRUE` or `FALSE`
    #' @return the explainer, invisibly
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$set_index_exists_func(
    #'   func = function(index) startsWith(index, "new")
    #' )
    #' explainer$check_index(index = "new passenger")
    set_index_exists_func = function(func) {
      if (!is.function(func)) {
        stop("func must be a function(index) that returns TRUE or FALSE", call. = FALSE)
      }
      private$.index_exists_func <- func
      return(invisible(self))
    },
    #' @description Sets a function that gets a row of encoded features that `X` does not have, for
    #'   instance from a database.
    #' @details The row must be known to `check_index()`: set `set_index_list_func()` or
    #'   `set_index_exists_func()` too. Its SHAP values are computed when they are asked for, as for
    #'   a what-if row.
    #' @param func `function(index)` that returns a data frame with one row and the columns of `X`
    #' @return the explainer, invisibly
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$set_index_exists_func(
    #'   func = function(index) identical(index, "new passenger")
    #' )
    #' explainer$set_X_row_func(
    #'   func = function(index) explainer$X[1, , drop = FALSE]
    #' )
    #' explainer$get_X_row(index = "new passenger")
    set_X_row_func = function(func) {
      if (!is.function(func)) {
        stop("func must be a function(index) that returns a row of X", call. = FALSE)
      }
      private$.X_row_func <- func
      return(invisible(self))
    },
    #' @description Sets a function that gets the observed outcome of a row that `X` does not have.
    #' @param func `function(index)` that returns one observed value
    #' @return the explainer, invisibly
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$set_index_exists_func(
    #'   func = function(index) identical(index, "new passenger")
    #' )
    #' explainer$set_y_func(func = function(index) 1)
    #' explainer$get_y(index = "new passenger")
    set_y_func = function(func) {
      if (!is.function(func)) {
        stop("func must be a function(index) that returns one observed value", call. = FALSE)
      }
      private$.y_func <- func
      return(invisible(self))
    },
    #' @description Gets one row of `X`, the encoded features.
    #' @details A row name that `X` does not have comes from the function of `set_X_row_func()`.
    #' @param index a row name; not used when `X_row` is given
    #' @param X_row data frame with one row, returned as it is
    #' @return data frame with one row
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_X_row(index = explainer$get_index(idx = 3))
    get_X_row = function(index = NULL, X_row = NULL) {
      if (!is.null(X_row)) {
        return(X_row)
      }
      if (private$check_stored_index(index)) {
        return(self$X[self$get_idx(index), , drop = FALSE])
      }
      result <- private$get_external_row(index)
      return(result)
    },
    #' @description Gets one row of `X_cats`, with the one-hot groups merged.
    #' @param index a row name; not used when `X_row` is given
    #' @param X_row data frame with one row of encoded features
    #' @return data frame with one row
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_X_cats_row(index = explainer$get_index(idx = 3))
    get_X_cats_row = function(index = NULL, X_row = NULL) {
      if (is.null(X_row) && private$check_stored_index(index)) {
        return(self$X_cats[self$get_idx(index), , drop = FALSE])
      }
      row <- if (is.null(X_row)) private$get_external_row(index) else X_row
      result <- merge_categoricals(row, self$cats, self$cats_notencoded)
      return(result)
    },
    #' @description Gets the observed outcome of one row.
    #' @details A row name that `X` does not have gets its value from the function of
    #'   `set_y_func()`, or `NA` without one.
    #' @param index a row name
    #' @return the observed value, or `NA` without `y`
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_y(index = explainer$get_index(idx = 3))
    get_y = function(index) {
      if (private$check_stored_index(index)) {
        if (is.null(self$y)) {
          return(NA)
        }
        return(self$y[self$get_idx(index)])
      }
      if (!isTRUE(self$check_index(index))) {
        stop("index not found: ", index, call. = FALSE)
      }
      if (is.null(private$.y_func)) {
        return(NA)
      }
      result <- unlist(private$.y_func(index), use.names = FALSE)
      if (length(result) != 1) {
        stop("The function of set_y_func() must return one value", call. = FALSE)
      }
      return(result)
    },
    #' @description Gets the prediction of one row: the probability of `pos_label` for a
    #'   classifier, the predicted value for regression.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param pos_label class (classifiers)
    #' @return number
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_prediction(
    #'   index = explainer$get_index(idx = 3),
    #'   pos_label = "Survived"
    #' )
    get_prediction = function(index = NULL, X_row = NULL, pos_label = NULL) {
      if (is.null(X_row)) {
        if (private$check_stored_index(index)) {
          return(unname(private$get_stored_preds(pos_label)[self$get_idx(index)]))
        }
        X_row <- self$get_X_row(index = index)
      }
      result <- unname(private$predict_numeric(X_row, pos_label)[1])
      return(result)
    },
    #' @description Gets the percentile rank of every prediction: its rank among all predictions,
    #'   the lowest first, divided by the number of rows.
    #' @details Tied predictions share the lowest of their ranks, as in the Python library.
    #' @param pos_label class (classifiers)
    #' @return numeric vector from 0 to 1, one value per row
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' head(explainer$get_pred_percentiles())
    get_pred_percentiles = function(pos_label = NULL) {
      p <- private$get_stored_preds(pos_label)
      result <- rank(p, ties.method = "min", na.last = "keep") / length(p)
      return(result)
    },
    #' @description Gets the percentile rank of the prediction of one row among the predictions of
    #'   all rows of `X`.
    #' @details For a row of `X` it is the value of `get_pred_percentiles()`. A row that is not in
    #'   `X` (what-if, or loaded by `set_X_row_func()`) is ranked the same way among the rows of
    #'   `X`, at most 1.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param pos_label class (classifiers)
    #' @return number from 0 to 1
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_prediction_percentile(index = explainer$get_index(idx = 3))
    get_prediction_percentile = function(index = NULL, X_row = NULL, pos_label = NULL) {
      p <- self$get_prediction(index = index, X_row = X_row, pos_label = pos_label)
      all <- private$get_stored_preds(pos_label)
      result <- min(1, (sum(all < p, na.rm = TRUE) + 1) / length(all))
      return(result)
    },
    #' @description Gets one column of `X_cats`.
    #' @param col feature name
    #' @return vector of feature values
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' table(explainer$get_col(col = "Sex"))
    get_col = function(col) {
      result <- self$X_cats[[col]]
      return(result)
    },
    #' @description Gets the description of a feature.
    #' @param col feature name
    #' @return character string; "" when there is none
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_description(col = "Age")
    get_description = function(col) {
      d <- self$descriptions[[col]]
      result <- if (is.null(d)) "" else d
      return(result)
    },
    #' @description Gets the descriptions of several features.
    #' @param cols feature names
    #' @return named character vector
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_description_list(cols = c("Age", "Sex"))
    get_description_list = function(cols) {
      result <- vapply(cols, self$get_description, character(1))
      return(result)
    },
    #' @description Gets a table of the features and their descriptions.
    #' @param sort "alphabet", or "shap" for the most important first
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `Description`
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_descriptions_df(sort = "shap")
    get_descriptions_df = function(sort = c("alphabet", "shap"), pos_label = NULL) {
      sort <- match.arg(sort)
      cols <- names(self$X_cats)
      cols <- if (identical(sort, "shap")) self$get_columns_ranked_by_shap(pos_label) else sort(cols)
      result <- data.frame(
        Feature = cols, Description = self$get_description_list(cols), row.names = NULL,
        stringsAsFactors = FALSE
      )
      return(result)
    },
    #' @description Gets the levels of a categorical feature in a chosen order.
    #' @param col feature name
    #' @param topx keep the first `topx` levels; `NULL` for all
    #' @param sort "alphabet", "freq" (the most frequent first) or "shap" (the largest mean absolute
    #'   SHAP value first)
    #' @param pos_label class (classifiers)
    #' @return character vector of levels
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_ordered_cats(col = "Sex", sort = "freq")
    get_ordered_cats = function(col, topx = NULL, sort = c("alphabet", "freq", "shap"), pos_label = NULL) {
      sort <- match.arg(sort)
      x <- self$X_cats[[col]]
      if (identical(sort, "alphabet")) {
        lvls <- sort(unique(as.character(x[!is.na(x)])))
      } else if (identical(sort, "freq")) {
        # a level no row has is left out: a model may not know a level that was never seen
        counts <- table(x)
        lvls <- names(sort(counts[counts > 0], decreasing = TRUE))
      } else {
        sv <- self$get_shap_values_df_cats(pos_label)[[col]]
        lvls <- names(sort(tapply(abs(sv), x, mean), decreasing = TRUE))
      }
      if (!is.null(topx)) {
        lvls <- utils::head(lvls, topx)
      }
      return(lvls)
    },
    #' @description Picks a random row name, optionally among the rows with some feature values.
    #' @param feature_filters named list: feature -> `list(min=,max=)` for a range (either end may
    #'   be left out), or the values to keep; `NA` among them keeps the missing values
    #' @param ... filters of the subclasses
    #' @return row name
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_random_index(
    #'   feature_filters = list(Sex = "female", Age = list(min = 30))
    #' )
    get_random_index = function(feature_filters = NULL, ...) {
      cand <- which(check_feature_filters(self$X_cats, feature_filters, self$na_fill))
      if (length(cand) == 0) {
        stop("No observations match those filters", call. = FALSE)
      }
      result <- rownames(self$X)[cand[sample.int(length(cand), 1)]]
      return(result)
    },
    #' @description Gets the numbers of up to `sample_size` evenly spaced rows, the same rows on
    #'   every call.
    #' @param sample_size number of rows; `NULL` for all rows
    #' @return row numbers
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_idx_sample(sample_size = 5)
    get_idx_sample = function(sample_size = NULL) {
      n <- nrow(self$X)
      if (is.null(sample_size) || sample_size >= n) {
        return(seq_len(n))
      }
      result <- unique(round(seq(1, n, length.out = sample_size)))
      return(result)
    },
    #' @description Computes permutation importances: the drop in score when a feature is shuffled.
    #' @details The score is `permutation_metric`, else the ROC AUC for classifiers and R-squared
    #'   for regression, averaged over `n_repeats` shuffles. A one-hot group is shuffled as one
    #'   feature. With `cv` the drops are computed on the held-out rows of each fold, with the model
    #'   fitted on the other rows, and averaged over the folds. The results are cached per class,
    #'   `n_repeats` and `seed`.
    #' @param n_repeats number of shuffles per feature
    #' @param seed seed of the shuffles; the random stream of the caller is put back afterwards
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `Importance`, the most important first
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$compute_permutation_importances(n_repeats = 3, seed = 1)
    compute_permutation_importances = function(n_repeats = 5, seed = 1, pos_label = NULL) {
      key <- paste("perm", private$get_class_key(pos_label), n_repeats, seed %||% "none")
      if (is.null(self$cache[[key]])) {
        imp <- run_with_seed(seed, private$run_permutation_importances(n_repeats, pos_label))
        assign(key, imp, envir = self$cache)
      }
      result <- self$cache[[key]]
      return(result)
    },
    #' @description Gets the permutation importances, optionally only the top ones.
    #' @param topx keep the `topx` most important features; `NULL` for all
    #' @param cutoff keep the features with an importance of at least `cutoff`; `NULL` for all
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `Importance`
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_permutation_importances_df(topx = 3)
    get_permutation_importances_df = function(topx = NULL, cutoff = NULL, pos_label = NULL) {
      df <- self$compute_permutation_importances(pos_label = pos_label)
      if (!is.null(cutoff)) {
        df <- df[df$Importance >= cutoff, , drop = FALSE]
      }
      if (!is.null(topx)) {
        df <- utils::head(df, topx)
      }
      return(df)
    },
    #' @description Gets the SHAP or the permutation importances.
    #' @param kind "shap" (mean absolute SHAP value) or "permutation"
    #' @param topx keep the `topx` most important features; `NULL` for all
    #' @param cutoff keep the features with an importance of at least `cutoff`; `NULL` for all
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `MeanAbsShap` or `Importance`, the most important first
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_importances_df(kind = "shap", topx = 3)
    get_importances_df = function(kind = c("shap", "permutation"), topx = NULL, cutoff = NULL, pos_label = NULL) {
      kind <- match.arg(kind)
      if (identical(kind, "shap")) {
        return(self$get_mean_abs_shap_df(topx, cutoff, pos_label))
      }
      result <- self$get_permutation_importances_df(topx, cutoff, pos_label)
      return(result)
    },
    #' @description Gets the SHAP values of the encoded columns.
    #' @param pos_label class (classifiers)
    #' @return data frame with a row per row and a column per column of `X`
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' head(explainer$get_shap_values_df())
    get_shap_values_df = function(pos_label = NULL) {
      result <- as.data.frame(private$get_shap_parts(self$shap, pos_label)$S)
      return(result)
    },
    #' @description Gets the SHAP base value: the average prediction on the SHAP scale.
    #' @param pos_label class (classifiers)
    #' @return number
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_shap_base_value(pos_label = "Survived")
    get_shap_base_value = function(pos_label = NULL) {
      result <- private$get_shap_parts(self$shap, pos_label)$baseline
      return(result)
    },
    #' @description Gets the SHAP values with each one-hot group added up into one column.
    #' @param pos_label class (classifiers)
    #' @return data frame with a column per feature of `X_cats`
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' head(explainer$get_shap_values_df_cats())
    get_shap_values_df_cats = function(pos_label = NULL) {
      key <- paste("shap_cats", private$get_class_key(pos_label))
      if (is.null(self$cache[[key]])) {
        assign(key, merge_shap_columns(self$get_shap_values_df(pos_label), self$cats),
          envir = self$cache
        )
      }
      result <- self$cache[[key]]
      return(result)
    },
    #' @description Computes the mean absolute SHAP value of each feature.
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `MeanAbsShap`, in the order of `X_cats`
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$compute_mean_abs_shap_df()
    compute_mean_abs_shap_df = function(pos_label = NULL) {
      sv <- self$get_shap_values_df_cats(pos_label)
      result <- data.frame(
        Feature = names(sv), MeanAbsShap = unname(colMeans(abs(as.matrix(sv)))),
        row.names = NULL, stringsAsFactors = FALSE
      )
      return(result)
    },
    #' @description Gets the mean absolute SHAP values, the largest first.
    #' @param topx keep the `topx` most important features; `NULL` for all
    #' @param cutoff keep the features with a mean absolute SHAP value of at least `cutoff`; `NULL`
    #'   for all
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `MeanAbsShap`
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_mean_abs_shap_df(topx = 3)
    get_mean_abs_shap_df = function(topx = NULL, cutoff = NULL, pos_label = NULL) {
      df <- self$compute_mean_abs_shap_df(pos_label)
      df <- df[order(-df$MeanAbsShap), , drop = FALSE]
      if (!is.null(cutoff)) {
        df <- df[df$MeanAbsShap >= cutoff, , drop = FALSE]
      }
      if (!is.null(topx)) {
        df <- utils::head(df, topx)
      }
      rownames(df) <- NULL
      return(df)
    },
    #' @description Gets the feature names, the most important first.
    #' @param pos_label class (classifiers)
    #' @return character vector of feature names
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_columns_ranked_by_shap()
    get_columns_ranked_by_shap = function(pos_label = NULL) {
      result <- self$get_mean_abs_shap_df(pos_label = pos_label)$Feature
      return(result)
    },
    #' @description Gets the SHAP values of one stored row, or of a what-if row.
    #' @details A what-if row is explained against the background data of the explainer, and so is
    #'   a row of `set_X_row_func()`.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param pos_label class (classifiers)
    #' @return list with `S` (a matrix with one row of SHAP values), `baseline` and `X` (the row
    #'   with the one-hot groups merged)
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' row <- explainer$get_shap_row(index = explainer$get_index(idx = 3))
    #' row$S
    get_shap_row = function(index = NULL, X_row = NULL, pos_label = NULL) {
      if (is.null(X_row) && !private$check_stored_index(index)) {
        X_row <- self$get_X_row(index = index)
      }
      if (!is.null(X_row)) {
        # the what-if tab asks for the same row more than once: keep the last one
        key <- paste(c(names(X_row), vapply(X_row, function(v) as.character(v[1]), "")), collapse = "\r")
        if (!identical(self$cache[["whatif_key"]], key)) {
          sv <- compute_shap(self$model, X_row,
            X_background = self$background, method = self$shap_method,
            pred_wrapper = self$predict_fn, unified = private$get_unified_forest(),
            shap_kwargs = self$shap_kwargs
          )
          assign("whatif_sv", sv, envir = self$cache)
          assign("whatif_key", key, envir = self$cache)
        }
        parts <- private$get_shap_parts(self$cache[["whatif_sv"]], pos_label)
        return(list(
          S = parts$S, baseline = parts$baseline,
          X = merge_categoricals(X_row, self$cats, self$cats_notencoded)
        ))
      }
      idx <- self$get_idx(index)
      parts <- private$get_shap_parts(self$shap, pos_label)
      result <- list(
        S = parts$S[idx, , drop = FALSE], baseline = parts$baseline,
        X = self$X_cats[idx, , drop = FALSE]
      )
      return(result)
    },
    #' @description Ranks the other features by how much of the spread in the SHAP values of `col`
    #'   goes with their values.
    #' @details The score is the absolute correlation, or eta squared for a categorical feature: a
    #'   cheap stand-in for SHAP interaction values, used to pick the color of the dependence plot.
    #' @param col feature name
    #' @param topx keep the first `topx` features; `NULL` for all
    #' @param pos_label class (classifiers)
    #' @return character vector of feature names
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_top_shap_interactions(col = "Age", topx = 2)
    get_top_shap_interactions = function(col, topx = NULL, pos_label = NULL) {
      sv <- self$get_shap_values_df_cats(pos_label)[[col]]
      others <- setdiff(names(self$X_cats), col)
      score <- stats::setNames(numeric(length(others)), others)
      for (oc in others) {
        score[oc] <- compute_association_score(self$X_cats[[oc]], sv, self$na_fill)
      }
      ord <- others[order(-score)]
      if (!is.null(topx)) {
        ord <- utils::head(ord, topx)
      }
      return(ord)
    },
    #' @description Gets the contribution (SHAP value) of each feature to one prediction.
    #' @details The attributes hold `base_value`, `rest` (the sum of the contributions left out by
    #'   `topx` and `cutoff`), `n_rest`, `prediction` (on the SHAP scale) and `model_output`.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param topx keep the `topx` largest contributions, after sorting; `NULL` for all
    #' @param cutoff keep the contributions of at least `cutoff` in absolute value; `NULL` for all
    #' @param sort "abs", "high-to-low", "low-to-high" or "importance" (the overall mean absolute
    #'   SHAP value)
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature`, `Value` and `Contribution`
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_contrib_df(index = explainer$get_index(idx = 3), topx = 3)
    get_contrib_df = function(index = NULL, X_row = NULL, topx = NULL, cutoff = NULL,
                              sort = c("abs", "high-to-low", "low-to-high", "importance"), pos_label = NULL) {
      sort <- match.arg(sort)
      row <- self$get_shap_row(index = index, X_row = X_row, pos_label = pos_label)
      merged <- merge_shap_columns(row$S, self$cats)
      feats <- names(merged)
      values <- character(length(feats))
      for (i in seq_along(feats)) {
        values[i] <- format_value(row$X[[feats[i]]][1], self$na_fill)
      }
      df <- data.frame(
        Feature = feats, Value = values, Contribution = unlist(merged[1, ], use.names = FALSE),
        row.names = NULL, stringsAsFactors = FALSE
      )
      df <- switch(sort,
        "abs" = df[order(-abs(df$Contribution)), , drop = FALSE],
        "high-to-low" = df[order(-df$Contribution), , drop = FALSE],
        "low-to-high" = df[order(df$Contribution), , drop = FALSE],
        "importance" = df[match(self$get_columns_ranked_by_shap(pos_label), df$Feature), ,
          drop = FALSE
        ]
      )
      total <- sum(df$Contribution)
      n_all <- nrow(df)
      if (!is.null(cutoff)) {
        df <- df[abs(df$Contribution) >= cutoff, , drop = FALSE]
      }
      if (!is.null(topx)) {
        df <- utils::head(df, topx)
      }
      rownames(df) <- NULL
      attr(df, "base_value") <- row$baseline
      attr(df, "rest") <- total - sum(df$Contribution)
      attr(df, "n_rest") <- n_all - nrow(df)
      attr(df, "prediction") <- row$baseline + total
      attr(df, "model_output") <- self$model_output
      return(df)
    },
    #' @description Gets the contributions as a readable table: the average prediction, a row per
    #'   feature, the features left out, and the prediction.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param topx keep the `topx` largest contributions; `NULL` for all
    #' @param round number of decimals
    #' @param pos_label class (classifiers)
    #' @return data frame with `Reason` and `Effect`
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$get_contrib_summary_df(index = explainer$get_index(idx = 3))
    get_contrib_summary_df = function(index = NULL, X_row = NULL, topx = NULL, round = 3, pos_label = NULL) {
      df <- self$get_contrib_df(index = index, X_row = X_row, topx = topx, pos_label = pos_label)
      reason <- c("Average of population", paste0(df$Feature, " = ", df$Value))
      effect <- c(attr(df, "base_value"), df$Contribution)
      if (attr(df, "n_rest") > 0) {
        reason <- c(reason, paste0("Other features combined (", attr(df, "n_rest"), ")"))
        effect <- c(effect, attr(df, "rest"))
      }
      shown <- formatC(effect, format = "f", digits = round, flag = "+")
      shown[1] <- formatC(effect[1], format = "f", digits = round)
      result <- data.frame(
        Reason = c(reason, "Final prediction"),
        Effect = c(shown, formatC(attr(df, "prediction"), format = "f", digits = round)),
        stringsAsFactors = FALSE
      )
      return(result)
    },
    #' @description Computes the partial dependence of the prediction on `col`: the average of the
    #'   ICE lines, optionally with the line of one row.
    #' @param col feature name
    #' @param index a row name to draw on top
    #' @param X_row data frame with one row of encoded features to draw on top (what-if)
    #' @param sample number of evenly spaced rows for the ICE lines
    #' @param n_grid_points number of grid values (levels of a categorical feature)
    #' @param sort order of the levels of a categorical feature: "freq" or "alphabet"
    #' @param pos_label class (classifiers)
    #' @param drop_na leave the rows whose value of `col` is `na_fill` out of the ICE lines, and
    #'   `na_fill` out of the grid (numeric features)
    #' @return list with `grid`, `ice` (a matrix of rows by grid values), `pdp`, `highlight` and
    #'   `is_cat`
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' pdp <- explainer$compute_pdp_df(col = "Age", n_grid_points = 5)
    #' pdp$pdp
    compute_pdp_df = function(col, index = NULL, X_row = NULL, sample = 500, n_grid_points = 10,
                              sort = c("freq", "alphabet"), pos_label = NULL, drop_na = TRUE) {
      sort <- match.arg(sort)
      is_cat <- col %in% self$cat_cols
      rows <- seq_len(nrow(self$X))
      if (is_cat) {
        grid <- self$get_ordered_cats(col, topx = n_grid_points, sort = sort)
      } else {
        v <- self$X_cats[[col]]
        if (drop_na && is.numeric(v)) {
          # na_fill marks a missing value: not a grid point, and not a row to vary
          rows <- which(!is.na(v) & v != self$na_fill)
          v <- v[rows]
        }
        v <- v[!is.na(v)]
        grid <- unique(stats::quantile(v, probs = seq(0, 1, length.out = n_grid_points), names = FALSE, type = 1))
      }
      if (!is.null(sample) && sample < length(rows)) {
        rows <- rows[unique(round(seq(1, length(rows), length.out = sample)))]
      }
      Xs <- self$X[rows, , drop = FALSE]
      # one predict() call for all grid values: each grid value gets a copy of Xs
      n <- nrow(Xs)
      Xg <- Xs[rep(seq_len(n), length(grid)), , drop = FALSE]
      Xg <- set_feature_value(Xg, col, grid[rep(seq_along(grid), each = n)], self$cats)
      ice <- matrix(private$predict_numeric(Xg, pos_label), nrow = n, ncol = length(grid))
      colnames(ice) <- as.character(grid)
      highlight <- NULL
      if (!is.null(index) || !is.null(X_row)) {
        row <- self$get_X_row(index = index, X_row = X_row)
        Xh <- set_feature_value(row[rep(1, length(grid)), , drop = FALSE], col, grid, self$cats)
        highlight <- private$predict_numeric(Xh, pos_label)
      }
      result <- list(grid = grid, ice = ice, pdp = colMeans(ice), highlight = highlight, is_cat = is_cat)
      return(result)
    },
    #' @description Checks whether SHAP interaction values can be computed for the model.
    #' @details They can for xgboost models, and for binary or regression ranger and randomForest
    #'   models; and they are there for any model after `set_shap_interaction_values()`.
    #' @return `TRUE` or `FALSE`
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$check_interactions_available()
    check_interactions_available = function() {
      if (isTRUE(private$.interactions_set)) {
        return(TRUE)
      }
      if (!self$shap_method %in% c("xgboost", "ranger", "randomForest")) {
        return(FALSE)
      }
      result <- self$shap_method == "xgboost" || length(self$labels) <= 2
      return(result)
    },
    #' @description Computes the SHAP interaction values with the one-hot groups merged.
    #' @details They are computed on first use, which can be slow, for at most `interaction_rows`
    #'   evenly spaced rows of `X`.
    #' @param pos_label class (classifiers)
    #' @return array of rows by features by features
    #' @examples
    #' if (requireNamespace("xgboost", quietly = TRUE)) {
    #'   explainer <- build_demo_explainer(
    #'     type = "classifier",
    #'     model = "xgboost"
    #'   )
    #'   A <- explainer$compute_shap_interactions_cats()
    #'   dim(A)
    #' }
    compute_shap_interactions_cats = function(pos_label = NULL) {
      if (!self$check_interactions_available()) {
        stop("SHAP interaction values need an xgboost, ranger or randomForest model", call. = FALSE)
      }
      key <- paste("inter_cats", private$get_class_key(pos_label))
      if (is.null(self$cache[[key]])) {
        if (is.null(self$cache[["inter_raw"]])) {
          rows <- sample_plot_rows(rownames(self$X), self$interaction_rows)
          sv <- compute_shap(self$model, self$X[rows, , drop = FALSE],
            X_background = self$background,
            method = self$shap_method, pred_wrapper = self$predict_fn, interactions = TRUE,
            shap_kwargs = self$shap_kwargs
          )
          assign("inter_raw", sv, envir = self$cache)
        }
        A <- private$get_interaction_parts(self$cache[["inter_raw"]], pos_label)
        assign(key, merge_interaction_columns(A, self$cats), envir = self$cache)
      }
      result <- self$cache[[key]]
      return(result)
    },
    #' @description Gets the mean absolute SHAP interaction value of `col` with each feature, the
    #'   largest first.
    #' @details The value of `col` with itself is its main effect.
    #' @param col feature name
    #' @param topx keep the first `topx` features; `NULL` for all
    #' @param pos_label class (classifiers)
    #' @return data frame with `Feature` and `MeanAbsInteraction`
    #' @examples
    #' if (requireNamespace("xgboost", quietly = TRUE)) {
    #'   explainer <- build_demo_explainer(
    #'     type = "classifier",
    #'     model = "xgboost"
    #'   )
    #'   explainer$get_interactions_df(col = "Sex")
    #' }
    get_interactions_df = function(col, topx = NULL, pos_label = NULL) {
      A <- self$compute_shap_interactions_cats(pos_label)
      df <- data.frame(
        Feature = dimnames(A)[[3]], MeanAbsInteraction = unname(colMeans(abs(A[, col, ]))),
        stringsAsFactors = FALSE
      )
      df <- df[order(-df$MeanAbsInteraction), , drop = FALSE]
      if (!is.null(topx)) {
        df <- utils::head(df, topx)
      }
      rownames(df) <- NULL
      return(df)
    },
    #' @description Plots the feature importances as bars.
    #' @param kind "shap" or "permutation"
    #' @param topx number of features
    #' @param pos_label class (classifiers)
    #' @param source plotly source id, for click events in Shiny
    #' @return plotly figure
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' fig <- explainer$plot_importances(kind = "permutation", topx = 5)
    #' if (interactive()) fig
    plot_importances = function(kind = c("shap", "permutation"), topx = 10, pos_label = NULL, source = "A") {
      kind <- match.arg(kind)
      df <- self$get_importances_df(kind = kind, topx = topx, pos_label = pos_label)
      title <- if (kind == "shap") "Mean absolute SHAP value" else "Permutation importance"
      result <- plot_importances(df, descriptions = unlist(self$descriptions), title = title, source = source)
      return(result)
    },
    #' @description Plots the SHAP summary: the mean absolute SHAP values as bars, or every row as a
    #'   dot.
    #' @param topx number of features
    #' @param detailed a dot per row instead of bars
    #' @param pos_label class (classifiers)
    #' @param max_points at most this many evenly spaced rows as dots
    #' @param highlight_index row name to mark; it is always among the dots
    #' @param source plotly source id, for click events in Shiny
    #' @return plotly figure
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' fig <- explainer$plot_shap_summary(topx = 5, detailed = TRUE)
    #' if (interactive()) fig
    plot_shap_summary = function(topx = 10, detailed = TRUE, pos_label = NULL, max_points = 2000,
                                 highlight_index = NULL, source = "A") {
      if (!detailed) {
        return(self$plot_importances("shap", topx = topx, pos_label = pos_label, source = source))
      }
      pos <- match(
        sample_plot_rows(rownames(self$X_cats), max_points, highlight_index),
        rownames(self$X_cats)
      )
      result <- plot_shap_summary(self$X_cats[pos, , drop = FALSE],
        self$get_shap_values_df_cats(pos_label)[pos, , drop = FALSE],
        topx = topx,
        na_fill = self$na_fill, model_output = self$model_output,
        highlight_index = highlight_index, source = source
      )
      return(result)
    },
    #' @description Plots the SHAP values of one feature against its values.
    #' @param col feature name
    #' @param color_col feature that colors the dots; `NULL` for none
    #' @param highlight_index row name to mark; it is always among the dots
    #' @param pos_label class (classifiers)
    #' @param max_points at most this many evenly spaced rows as dots
    #' @param topx categorical `col`: number of levels shown; `NULL` for all
    #' @param sort categorical `col`: order of the levels, "alphabet", "freq" or "shap"
    #' @param remove_outliers leave out the rows whose numeric `col` or `color_col` lies more than
    #'   1.5 times the interquartile range beyond the quartiles
    #' @return plotly figure
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' fig <- explainer$plot_dependence(
    #'   col = "Fare",
    #'   color_col = "Sex",
    #'   remove_outliers = TRUE
    #' )
    #' if (interactive()) fig
    plot_dependence = function(col, color_col = NULL, highlight_index = NULL, pos_label = NULL,
                               max_points = 5000, topx = NULL, sort = c("alphabet", "freq", "shap"),
                               remove_outliers = FALSE) {
      sort <- match.arg(sort)
      is_cat <- col %in% self$cat_cols
      rows <- private$get_plot_rows(
        rownames(self$X_cats), c(col, color_col), max_points,
        highlight_index, remove_outliers
      )
      pos <- match(rows, rownames(self$X_cats))
      Xc <- self$X_cats[pos, , drop = FALSE]
      cats_order <- if (is_cat) self$get_ordered_cats(col, topx = topx, sort = sort, pos_label = pos_label)
      result <- plot_dependence(Xc[[col]], self$get_shap_values_df_cats(pos_label)[[col]][pos],
        feature_name = col, color_values = if (!is.null(color_col)) Xc[[color_col]],
        color_name = color_col, is_cat = is_cat, highlight_index = highlight_index,
        index = rownames(Xc), na_fill = self$na_fill,
        model_output = self$model_output, cats_order = cats_order
      )
      return(result)
    },
    #' @description Plots the contributions to one prediction as a waterfall.
    #' @param index a row name
    #' @param X_row data frame with one row of encoded features (what-if)
    #' @param topx number of features shown; the rest form one bar
    #' @param sort order of the features, see `get_contrib_df()`
    #' @param pos_label class (classifiers)
    #' @param orientation "horizontal" or "vertical" bars
    #' @return plotly figure
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' fig <- explainer$plot_contributions(
    #'   index = explainer$get_index(idx = 3),
    #'   topx = 4
    #' )
    #' if (interactive()) fig
    plot_contributions = function(index = NULL, X_row = NULL, topx = 10, sort = "abs", pos_label = NULL,
                                  orientation = c("horizontal", "vertical")) {
      cdf <- self$get_contrib_df(index = index, X_row = X_row, topx = topx, sort = sort, pos_label = pos_label)
      result <- plot_contributions(cdf,
        target = private$get_target_label(pos_label),
        orientation = match.arg(orientation)
      )
      return(result)
    },
    #' @description Plots the partial dependence of the prediction on one feature.
    #' @param col feature name
    #' @param index a row name to draw on top
    #' @param X_row data frame with one row of encoded features to draw on top (what-if)
    #' @param sample number of rows for the ICE lines
    #' @param n_grid_points number of grid values
    #' @param pos_label class (classifiers)
    #' @param sort order of the levels of a categorical feature: "freq" or "alphabet"
    #' @param drop_na leave `na_fill` out of the grid and its rows out of the ICE lines
    #' @param n_ice number of ICE lines drawn
    #' @return plotly figure
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' fig <- explainer$plot_pdp(
    #'   col = "Age",
    #'   index = explainer$get_index(idx = 3)
    #' )
    #' if (interactive()) fig
    plot_pdp = function(col, index = NULL, X_row = NULL, sample = 300, n_grid_points = 10, pos_label = NULL,
                        sort = c("freq", "alphabet"), drop_na = TRUE, n_ice = 100) {
      pdp <- self$compute_pdp_df(col,
        index = index, X_row = X_row, sample = sample,
        n_grid_points = n_grid_points, sort = match.arg(sort),
        pos_label = pos_label, drop_na = drop_na
      )
      result <- plot_pdp(pdp,
        feature_name = col, y_title = private$get_target_label(pos_label),
        n_ice = n_ice
      )
      return(result)
    },
    #' @description Plots the SHAP interactions of `col` with the other features: the mean absolute
    #'   values as bars, or every row as a dot.
    #' @param col feature name
    #' @param topx number of features
    #' @param pos_label class (classifiers)
    #' @param detailed a dot per row instead of bars, as in the SHAP summary
    #' @param max_points at most this many evenly spaced rows as dots
    #' @param highlight_index row name to mark; it is always among the dots
    #' @param source plotly source id, for click events in Shiny
    #' @return plotly figure
    #' @examples
    #' if (requireNamespace("xgboost", quietly = TRUE)) {
    #'   explainer <- build_demo_explainer(
    #'     type = "classifier",
    #'     model = "xgboost"
    #'   )
    #'   fig <- explainer$plot_interactions(col = "Sex", detailed = TRUE)
    #' }
    plot_interactions = function(col, topx = 10, pos_label = NULL, detailed = FALSE, max_points = 2000,
                                 highlight_index = NULL, source = "A") {
      df <- self$get_interactions_df(col, topx = topx, pos_label = pos_label)
      if (!detailed) {
        result <- plot_importances(df,
          descriptions = unlist(self$descriptions), source = source,
          title = paste("Mean absolute SHAP interaction with", col)
        )
        return(result)
      }
      A <- self$compute_shap_interactions_cats(pos_label)
      rows <- sample_plot_rows(dimnames(A)[[1]], max_points, highlight_index)
      shown <- df$Feature
      inter <- as.data.frame(matrix(A[rows, col, shown],
        nrow = length(rows),
        dimnames = list(rows, shown)
      ))
      result <- plot_shap_summary(self$X_cats[rows, shown, drop = FALSE], inter,
        highlight_index = highlight_index, source = source,
        na_fill = self$na_fill, model_output = self$model_output
      ) %>%
        plotly::layout(title = paste("SHAP interaction values of", col))
      return(result)
    },
    #' @description Plots the SHAP interaction value of `col` and `interact_col` against the value
    #'   of `col`, colored by `interact_col`.
    #' @param col feature name
    #' @param interact_col the other feature
    #' @param highlight_index row name to mark; it is always among the dots
    #' @param pos_label class (classifiers)
    #' @param topx categorical `col`: number of levels shown; `NULL` for all
    #' @param sort categorical `col`: order of the levels, "alphabet", "freq" or "shap"
    #' @param remove_outliers leave out the rows whose numeric `col` or `interact_col` lies more
    #'   than 1.5 times the interquartile range beyond the quartiles
    #' @param max_points at most this many evenly spaced rows as dots; `NULL` for all
    #' @return plotly figure
    #' @examples
    #' if (requireNamespace("xgboost", quietly = TRUE)) {
    #'   explainer <- build_demo_explainer(
    #'     type = "classifier",
    #'     model = "xgboost"
    #'   )
    #'   fig <- explainer$plot_interaction_dependence(
    #'     col = "Age",
    #'     interact_col = "Sex"
    #'   )
    #' }
    plot_interaction_dependence = function(col, interact_col, highlight_index = NULL, pos_label = NULL,
                                           topx = NULL, sort = c("alphabet", "freq", "shap"),
                                           remove_outliers = FALSE, max_points = NULL) {
      sort <- match.arg(sort)
      is_cat <- col %in% self$cat_cols
      A <- self$compute_shap_interactions_cats(pos_label)
      rows <- private$get_plot_rows(
        dimnames(A)[[1]], c(col, interact_col), max_points,
        highlight_index, remove_outliers
      )
      Xc <- self$X_cats[rows, , drop = FALSE]
      cats_order <- if (is_cat) self$get_ordered_cats(col, topx = topx, sort = sort, pos_label = pos_label)
      result <- plot_dependence(Xc[[col]], A[rows, col, interact_col],
        feature_name = col,
        color_values = Xc[[interact_col]], color_name = interact_col,
        is_cat = is_cat, highlight_index = highlight_index,
        index = rownames(Xc), na_fill = self$na_fill,
        model_output = self$model_output,
        y_title = paste("SHAP interaction", col, "x", interact_col),
        cats_order = cats_order
      )
      return(result)
    },
    #' @description Sets SHAP values computed elsewhere, so the explainer does not compute them.
    #' @details Use it for large models and data, whose SHAP values you computed once on faster
    #'   hardware. The values must be on the scale of `model_output`. A classifier takes a list
    #'   with a matrix per class and a base value per class; a binary classifier also takes one
    #'   matrix and one base value, of the second class.
    #' @param base_value the average prediction on the SHAP scale: one number, or one per class
    #' @param shap_values matrix with a row per row and a column per column of `X`, or a list of
    #'   them, one per class
    #' @return the explainer, invisibly
    #' @examples
    #' explainer <- build_demo_explainer(type = "regression")
    #' S <- shapviz::get_shap_values(explainer$shap)
    #' explainer$set_shap_values(
    #'   base_value = explainer$get_shap_base_value(),
    #'   shap_values = S
    #' )
    set_shap_values = function(base_value, shap_values) {
      private$.shap <- private$build_shap(base_value, shap_values)
      private$clear_cache("^shap_cats ")
      return(invisible(self))
    },
    #' @description Sets SHAP interaction values computed elsewhere.
    #' @details The Interactions tab then works for any model. A classifier takes a list with an
    #'   array per class; a binary classifier also takes one array, of the second class.
    #' @param shap_interaction_values array of rows by columns by columns of `X`, or a list of them,
    #'   one per class
    #' @return the explainer, invisibly
    #' @examples
    #' explainer <- build_demo_explainer(type = "regression")
    #' n <- nrow(explainer$X)
    #' p <- ncol(explainer$X)
    #' A <- array(0, dim = c(n, p, p))
    #' explainer$set_shap_interaction_values(shap_interaction_values = A)
    #' explainer$check_interactions_available()
    set_shap_interaction_values = function(shap_interaction_values) {
      assign("inter_raw", private$build_shap_interactions(shap_interaction_values), envir = self$cache)
      private$clear_cache("^inter_cats ")
      private$.interactions_set <- TRUE
      return(invisible(self))
    },
    #' @description Computes how much memory each part of the explainer takes.
    #' @details It covers the fields, the stored results and the cache.
    #' @param cutoff leave out the parts of at most `cutoff` bytes
    #' @return data frame with `property`, `type`, `bytes` and `size`, the largest first
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' invisible(explainer$preds)
    #' explainer$compute_memory_usage(cutoff = 1000)
    compute_memory_usage = function(cutoff = 0) {
      items <- list()
      for (nm in ls(self, all.names = TRUE)) {
        # active fields would compute their value; the cache is listed item by item below
        if (startsWith(nm, ".__") || bindingIsActive(nm, self) || is.function(self[[nm]]) ||
          identical(nm, "cache")) {
          next
        }
        items[[nm]] <- self[[nm]]
      }
      for (nm in ls(private, all.names = TRUE)) {
        if (!is.function(private[[nm]])) {
          items[[paste0("private$", nm)]] <- private[[nm]]
        }
      }
      for (nm in ls(self$cache, all.names = TRUE)) {
        items[[paste0("cache$", nm)]] <- self$cache[[nm]]
      }
      bytes <- vapply(items, function(x) as.numeric(utils::object.size(x)), numeric(1))
      size <- vapply(items, function(x) format(utils::object.size(x), units = "auto", standard = "IEC"), "")
      type <- vapply(items, function(x) class(x)[1], "")
      df <- data.frame(
        property = names(items), type = unname(type), bytes = unname(bytes), size = unname(size),
        stringsAsFactors = FALSE
      )
      df <- df[df$bytes > cutoff, , drop = FALSE]
      df <- df[order(-df$bytes), , drop = FALSE]
      rownames(df) <- NULL
      return(df)
    },
    #' @description Saves the explainer to a file with `saveRDS()`; `readRDS()` reads it back.
    #' @param path file name
    #' @return `NULL`, invisibly
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' file <- tempfile(fileext = ".rds")
    #' explainer$dump(path = file)
    #' copy <- readRDS(file)
    dump = function(path) {
      saveRDS(self, path)
      return(invisible(NULL))
    },
    #' @description Prints a one-line summary of the explainer.
    #' @param ... not used
    #' @return the explainer, invisibly
    #' @examples
    #' explainer <- build_demo_explainer(type = "classifier")
    #' explainer$print()
    print = function(...) {
      cat("<", class(self)[1], "> n = ", nrow(self$X), ", features = ", ncol(self$X_cats), ", SHAP: ",
        self$shap_method, " (", self$model_output, ")\n",
        sep = ""
      )
      return(invisible(self))
    }
  ),
  active = list(
    #' @field X_cats `X` with the one-hot groups merged into factor columns
    X_cats = function() {
      if (is.null(private$.X_cats)) {
        private$.X_cats <- merge_categoricals(self$X, self$cats, self$cats_notencoded)
      }
      result <- private$.X_cats
      return(result)
    },
    #' @field cat_cols names of the categorical features: the one-hot groups, and the factor,
    #'   character and logical columns of `X`
    cat_cols = function() {
      result <- names(self$X_cats)[!vapply(self$X_cats, is.numeric, logical(1))]
      return(result)
    },
    #' @field n_features number of (merged) features
    n_features = function() {
      result <- ncol(self$X_cats)
      return(result)
    },
    #' @field preds predictions for `X` (classifiers: probability of `pos_label`)
    preds = function() {
      if (is.null(private$.preds)) {
        private$.preds <- private$predict_numeric(self$X)
      }
      result <- private$.preds
      return(result)
    },
    #' @field shap the SHAP values of `X` as a shapviz (or mshapviz) object
    shap = function() {
      if (is.null(private$.shap)) {
        private$.shap <- compute_shap(self$model, self$X,
          X_background = self$background,
          method = self$shap_method, pred_wrapper = self$predict_fn,
          unified = private$get_unified_forest(),
          shap_kwargs = self$shap_kwargs
        )
      }
      result <- private$.shap
      return(result)
    },
    #' @field background reference data for SHAP: `X_background`, else `X`
    #'   (kernel SHAP: 50 evenly spaced rows of `X`)
    background = function() {
      if (!is.null(self$X_background)) {
        return(self$X_background)
      }
      result <- if (identical(self$shap_method, "kernel")) spread_rows(self$X, 50) else self$X
      return(result)
    }
  ),
  private = list(
    .X_cats = NULL,
    .preds = NULL,
    .shap = NULL,
    .X_row_func = NULL,
    .y_func = NULL,
    .index_list_func = NULL,
    .index_exists_func = NULL,
    .index_list = NULL,
    .interactions_set = FALSE,
    # Predicts numbers for `X`: the output of `predict_fn` as a vector.
    # X: data frame of encoded features
    # pos_label: class; not used here, the classifier uses it
    # model: the fitted model; NULL for the model of the explainer
    # return: numeric vector with one value per row
    predict_numeric = function(X, pos_label = NULL, model = NULL) {
      result <- as.numeric(self$predict_fn(model %||% self$model, X))
      return(result)
    },
    # Gets the stored predictions of all rows: the predictions, or for a classifier the
    # probabilities of pos_label.
    # pos_label: class (classifiers)
    # return: numeric vector with one value per row of X
    get_stored_preds = function(pos_label = NULL) {
      result <- self$preds
      return(result)
    },
    # Checks whether `index` is one row name of X.
    # index: a row name
    # return: TRUE or FALSE
    check_stored_index = function(index) {
      result <- length(index) == 1 && !is.na(match(as.character(index), rownames(self$X)))
      return(result)
    },
    # Gets a row that X does not have from the function of set_X_row_func(), with the columns of X
    # in their order.
    # index: a row name known to check_index()
    # return: data frame with one row
    get_external_row = function(index) {
      if (length(index) != 1 || is.null(private$.X_row_func) || !isTRUE(self$check_index(index))) {
        stop("index not found: ", paste(index, collapse = ", "), call. = FALSE)
      }
      row <- as.data.frame(private$.X_row_func(index))
      missing_cols <- setdiff(names(self$X), names(row))
      if (nrow(row) != 1 || length(missing_cols) > 0) {
        stop("The function of set_X_row_func() must return one row with the columns of X",
          if (length(missing_cols) > 0) paste0("; missing: ", paste(missing_cols, collapse = ", ")),
          call. = FALSE
        )
      }
      row <- row[, names(self$X), drop = FALSE]
      rownames(row) <- as.character(index)
      return(row)
    },
    # Builds a shapviz object from SHAP values computed elsewhere.
    # base_value: one number, the average prediction on the SHAP scale
    # S: matrix or data frame with a row per row and a column per column of X
    # return: shapviz object
    build_shap = function(base_value, S) {
      S <- as.matrix(S)
      if (!is.numeric(S) || nrow(S) != nrow(self$X) || ncol(S) != ncol(self$X)) {
        stop("SHAP values must be a numeric matrix of ", nrow(self$X), " rows and ", ncol(self$X),
          " columns, one per column of X",
          call. = FALSE
        )
      }
      if (is.null(colnames(S))) {
        colnames(S) <- names(self$X)
      }
      if (!setequal(colnames(S), names(self$X))) {
        stop("The columns of the SHAP values must be the columns of X", call. = FALSE)
      }
      if (!is.numeric(base_value) || length(base_value) != 1) {
        stop("base_value must be one number", call. = FALSE)
      }
      result <- shapviz::shapviz(S[, names(self$X), drop = FALSE], X = self$X, baseline = base_value)
      return(result)
    },
    # Builds a shapviz object that holds SHAP interaction values computed elsewhere.
    # A: array of rows by columns by columns of X
    # return: shapviz object with interactions
    build_shap_interactions = function(A) {
      p <- ncol(self$X)
      if (!is.array(A) || !is.numeric(A) || !identical(as.integer(dim(A)), c(nrow(self$X), p, p))) {
        stop("SHAP interaction values must be a numeric array of ", nrow(self$X), " x ", p, " x ", p,
          call. = FALSE
        )
      }
      dimnames(A) <- list(rownames(self$X), names(self$X), names(self$X))
      # the SHAP values of a row are the sums of its interaction values
      result <- shapviz::shapviz(apply(A, c(1, 2), sum), X = self$X, baseline = 0, S_inter = A)
      return(result)
    },
    # Removes the results of the cache whose names match a pattern.
    # pattern: regular expression
    # return: NULL, invisibly
    clear_cache = function(pattern) {
      rm(list = grep(pattern, ls(self$cache, all.names = TRUE), value = TRUE), envir = self$cache)
      return(invisible(NULL))
    },
    # Picks the rows of a dependence plot. With remove_outliers it leaves out, feature by feature,
    # the rows whose numeric feature is an outlier among the rows still left, as Python does. Then
    # it keeps at most max_points rows, and adds the highlighted row back in any case.
    # rows: row names to start from
    # cols: features whose outliers are left out; categorical ones are skipped
    # max_points: largest number of rows; NULL for all
    # highlight_index: row name to keep
    # remove_outliers: leave out the outliers
    # return: character vector of row names
    get_plot_rows = function(rows, cols, max_points, highlight_index, remove_outliers) {
      all_rows <- rows
      if (remove_outliers) {
        for (col in cols) {
          x <- self$X_cats[rows, col]
          if (!col %in% names(self$cats) && is.numeric(x)) {
            rows <- rows[check_inliers(x, self$na_fill)]
          }
        }
      }
      result <- union(
        sample_plot_rows(rows, max_points, highlight_index),
        intersect(highlight_index, all_rows)
      )
      return(result)
    },
    # Gets the cross-validation folds: the held-out rows of each fold, the model fitted by fit_fn on
    # the other rows and its predictions for the held-out rows. They are made once and kept.
    # return: list with one list(test, model, pred) per fold
    get_cv_folds = function() {
      if (is.null(self$cache[["cv_folds"]])) {
        private$check_y()
        is_clf <- inherits(self, "ClassifierExplainer")
        folds <- run_with_seed(1, {
          fold <- generate_cv_folds(self$y, self$cv, stratify = is_clf)
          lapply(seq_len(self$cv), function(k) {
            test <- which(fold == k)
            train <- which(fold != k)
            model <- self$fit_fn(self$X[train, , drop = FALSE], self$y[train])
            Xt <- self$X[test, , drop = FALSE]
            pred <- if (is_clf) {
              private$predict_proba_matrix(Xt, model)
            } else {
              private$predict_numeric(Xt, NULL, model)
            }
            list(test = test, model = model, pred = pred)
          })
        })
        assign("cv_folds", folds, envir = self$cache)
      }
      result <- self$cache[["cv_folds"]]
      return(result)
    },
    # Gets the treeshap version of a ranger or randomForest model, built once and kept in the cache.
    # return: the unified model, or NULL for other models
    get_unified_forest = function() {
      if (!self$shap_method %in% c("ranger", "randomForest")) {
        return(NULL)
      }
      if (is.null(self$cache[["unified"]])) {
        assign("unified", unify_forest(self$model, self$background, self$shap_method), envir = self$cache)
      }
      result <- self$cache[["unified"]]
      return(result)
    },
    # Gets the cache key of the results that depend on the class: one key for regression.
    # pos_label: class (classifiers)
    # return: character string
    get_class_key = function(pos_label) {
      result <- "all"
      return(result)
    },
    # Gets the name of the outcome for the titles of the plots.
    # pos_label: class (classifiers)
    # return: character string
    get_target_label = function(pos_label) {
      result <- self$target
      return(result)
    },
    # Gets the SHAP values and the base value of a shapviz object; the classifier picks or mirrors
    # the values of the requested class.
    # sv: shapviz object
    # pos_label: class (classifiers)
    # return: list(S, baseline)
    get_shap_parts = function(sv, pos_label = NULL) {
      result <- list(S = shapviz::get_shap_values(sv), baseline = unname(shapviz::get_baseline(sv)))
      return(result)
    },
    # Gets the SHAP interaction values of a shapviz object.
    # sv: shapviz object with interactions
    # pos_label: class (classifiers)
    # return: array of rows by columns by columns
    get_interaction_parts = function(sv, pos_label = NULL) {
      result <- shapviz::get_shap_interactions(sv)
      return(result)
    },
    # Stops with an error when the explainer has no observed outcome.
    # return: NULL, invisibly
    check_y = function() {
      if (is.null(self$y)) {
        stop("This needs the observed outcome: build the explainer with y", call. = FALSE)
      }
      return(invisible(NULL))
    },
    # Computes the score of the predictions for permutation importance; each subclass has its own.
    # p: predictions
    # rows: row numbers of y that p belongs to
    # pos_label: class (classifiers)
    # return: one number
    compute_permutation_score = function(p, rows, pos_label) {
      stop("compute_permutation_score() comes from a subclass")
    },
    # Computes the drop in score when each feature, or one-hot group, is shuffled among some rows.
    # model: the fitted model
    # rows: row numbers of X and y
    # n_repeats: number of shuffles per feature
    # pos_label: class (classifiers)
    # return: named numeric vector, one drop per feature
    compute_permutation_drops = function(model, rows, n_repeats, pos_label) {
      Xr <- self$X[rows, , drop = FALSE]
      base_score <- private$compute_permutation_score(
        private$predict_numeric(Xr, pos_label, model),
        rows, pos_label
      )
      feats <- names(self$X_cats)
      imp <- stats::setNames(numeric(length(feats)), feats)
      for (f in feats) {
        cols <- if (f %in% names(self$cats)) self$cats[[f]] else f
        drops <- numeric(n_repeats)
        for (i in seq_len(n_repeats)) {
          Xp <- Xr
          Xp[cols] <- Xr[sample.int(nrow(Xr)), cols, drop = FALSE]
          score <- private$compute_permutation_score(
            private$predict_numeric(Xp, pos_label, model),
            rows, pos_label
          )
          drops[i] <- base_score - score
        }
        imp[f] <- mean(drops)
      }
      return(imp)
    },
    # Computes the permutation importances: the drop in score when each feature, or one-hot group,
    # is shuffled; with cv, the average over the held-out rows of the folds.
    # n_repeats: number of shuffles per feature
    # pos_label: class (classifiers)
    # return: data frame with Feature and Importance, the most important first
    run_permutation_importances = function(n_repeats, pos_label) {
      private$check_y()
      if (is.null(self$cv)) {
        imp <- private$compute_permutation_drops(self$model, seq_len(nrow(self$X)), n_repeats, pos_label)
      } else {
        drops <- lapply(private$get_cv_folds(), function(f) {
          private$compute_permutation_drops(f$model, f$test, n_repeats, pos_label)
        })
        imp <- Reduce(`+`, drops) / length(drops)
      }
      feats <- names(imp)
      df <- data.frame(Feature = feats, Importance = unname(imp), stringsAsFactors = FALSE)
      df <- df[order(-df$Importance), , drop = FALSE]
      rownames(df) <- NULL
      return(df)
    }
  )
)

##########################################################################################
# SAMPLE PLOT ROWS
##########################################################################################
#' @title Sample the rows to plot
#' @description Picks the row names to draw: all of them, or `max_points` evenly spaced ones and
#'   the highlighted row.
#' @details A clicked point must stay in the plot, so the rows in `keep` are always drawn.
#' @param rows row names
#' @param max_points largest number of rows; `NULL` for all
#' @param keep row names to draw in any case
#' @return character vector of row names
#' @keywords internal
#' @examples
#' rows <- paste0("row", 1:10)
#' rexplainerdashboard:::sample_plot_rows(
#'   rows = rows,
#'   max_points = 3,
#'   keep = "row2"
#' )
sample_plot_rows <- function(rows, max_points = NULL, keep = NULL) {
  if (is.null(max_points) || length(rows) <= max_points) {
    return(rows)
  }
  picked <- rows[unique(round(seq(1, length(rows), length.out = max_points)))]
  result <- union(picked, intersect(keep, rows))
  return(result)
}

##########################################################################################
# CHECK INLIERS
##########################################################################################
#' @title Check which values are not outliers
#' @description Checks which values lie within 1.5 times the interquartile range of the quartiles.
#' @details The quartiles leave out the missing values and the `na_fill` value. Those values are
#'   kept (`TRUE`): the plots show them as missing.
#' @param x numeric vector
#' @param na_fill value that stands for a missing value
#' @return logical vector, `TRUE` for the values to keep
#' @importFrom stats quantile
#' @keywords internal
#' @examples
#' rexplainerdashboard:::check_inliers(x = c(1:10, 100, -999), na_fill = -999)
check_inliers <- function(x, na_fill = NULL) {
  v <- as.numeric(x)
  if (!is.null(na_fill)) {
    v[!is.na(v) & v == na_fill] <- NA
  }
  if (all(is.na(v))) {
    return(rep(TRUE, length(v)))
  }
  q <- stats::quantile(v, c(0.25, 0.75), na.rm = TRUE, names = FALSE)
  iqr <- q[2] - q[1]
  result <- is.na(v) | (v >= q[1] - 1.5 * iqr & v <= q[2] + 1.5 * iqr)
  return(result)
}

##########################################################################################
# SET FEATURE VALUE
##########################################################################################
#' @title Set the value of a feature
#' @description Sets feature `col` of every row of `X` to `values`, one value per row.
#' @details For a one-hot group the column of the level becomes 1 and the other columns of the
#'   group 0. Any other column keeps its type: a factor keeps its levels, so the model sees the
#'   coding it was fitted on, and a logical or character column stays so.
#' @param X data frame of encoded features
#' @param col feature name, or the name of a one-hot group
#' @param values new values, or levels of the group
#' @param cats named list of one-hot groups
#' @return `X` with the new values
#' @keywords internal
#' @examples
#' X <- get_titanic_survival()$X_test[1:2, c("Age", "Sex_female", "Sex_male")]
#' rexplainerdashboard:::set_feature_value(
#'   X = X, col = "Sex", values = c("male", "female"),
#'   cats = list(Sex = c("Sex_female", "Sex_male"))
#' )
#' X <- data.frame(Sex = factor(c("female", "male")), Alone = c(TRUE, FALSE))
#' str(rexplainerdashboard:::set_feature_value(
#'   X = X,
#'   col = "Sex",
#'   values = "male",
#'   cats = list()
#' ))
set_feature_value <- function(X, col, values, cats) {
  if (!col %in% names(cats)) {
    old <- X[[col]]
    values <- rep_len(values, nrow(X))
    if (is.factor(old)) {
      values <- factor(as.character(values), levels = levels(old), ordered = is.ordered(old))
    } else if (is.logical(old)) {
      values <- as.logical(values)
    } else if (is.character(old)) {
      values <- as.character(values)
    }
    X[[col]] <- values
    return(X)
  }
  lc <- get_cat_level_cols(cats, col)
  X[unname(lc)] <- 0
  values <- rep_len(as.character(values), nrow(X))
  for (lvl in intersect(unique(values), names(lc))) {
    X[values == lvl, lc[[lvl]]] <- 1
  }
  return(X)
}

##########################################################################################
# COMPUTE ASSOCIATION SCORE
##########################################################################################
#' @title Compute an association score
#' @description Computes how much of the spread of the SHAP values `sv` goes with the values of
#'   another feature `v`.
#' @details The score is the absolute correlation for numbers and eta squared for categories: a
#'   cheap stand-in for SHAP interaction values.
#' @param v values of the other feature
#' @param sv SHAP values of one feature
#' @param na_fill value that stands for a missing value in `v`
#' @return number from 0 to 1
#' @importFrom stats cor sd
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' sv <- explainer$get_shap_values_df_cats()$Age
#' rexplainerdashboard:::compute_association_score(
#'   v = explainer$X_cats$Sex,
#'   sv = sv
#' )
compute_association_score <- function(v, sv, na_fill = NULL) {
  ok <- !is.na(v) & !is.na(sv)
  if (is.numeric(v) && !is.null(na_fill)) {
    ok <- ok & v != na_fill
  }
  if (sum(ok) < 3 || stats::sd(sv[ok]) == 0) {
    return(0)
  }
  if (is.numeric(v)) {
    if (stats::sd(v[ok]) == 0) {
      return(0)
    }
    return(abs(stats::cor(v[ok], sv[ok])))
  }
  g <- as.character(v[ok])
  s <- sv[ok]
  group_mean <- tapply(s, g, mean)
  group_n <- tapply(s, g, length)
  result <- sum(group_n * (group_mean - mean(s))^2) / sum((s - mean(s))^2)
  return(result)
}

##########################################################################################
# MERGE INTERACTION COLUMNS
##########################################################################################
#' @title Merge the interaction values of each group
#' @description Adds up the SHAP interaction values of each one-hot group into one feature, in both
#'   directions.
#' @param A array of SHAP interaction values: rows by columns by columns
#' @param cats named list of one-hot groups
#' @return array of rows by features by features
#' @keywords internal
#' @examples
#' cols <- c("Age", "Sex_female", "Sex_male")
#' A <- array(1, dim = c(2, 3, 3), dimnames = list(NULL, cols, cols))
#' M <- rexplainerdashboard:::merge_interaction_columns(
#'   A = A,
#'   cats = list(Sex = c("Sex_female", "Sex_male"))
#' )
#' M[1, , ]
merge_interaction_columns <- function(A, cats) {
  cols <- dimnames(A)[[2]]
  feats <- names(merge_shap_columns(matrix(0, 1, length(cols), dimnames = list(NULL, cols)), cats))
  M <- matrix(0, length(cols), length(feats), dimnames = list(cols, feats))
  for (f in feats) {
    members <- if (f %in% names(cats)) intersect(cats[[f]], cols) else f
    M[members, f] <- 1
  }
  n <- dim(A)[1]
  p <- length(cols)
  q <- length(feats)
  # out[i, a, b] = sum over j, k of M[j, a] * A[i, j, k] * M[k, b], as two matrix products
  B <- array(matrix(A, n * p, p) %*% M, c(n, p, q))
  C <- array(matrix(aperm(B, c(1, 3, 2)), n * q, p) %*% M, c(n, q, q))
  out <- aperm(C, c(1, 3, 2))
  dimnames(out) <- list(dimnames(A)[[1]], feats, feats)
  return(out)
}

##########################################################################################
# CHECK IN RANGE
##########################################################################################
#' @title Check values against a range
#' @description Checks which values lie between a lowest and a highest value, both included.
#' @param x numeric vector
#' @param lo lowest value; `NULL` for no lower end
#' @param hi highest value; `NULL` for no upper end
#' @return logical vector; `FALSE` for missing values
#' @keywords internal
#' @examples
#' rexplainerdashboard:::check_in_range(x = c(1, 5, NA, 9), lo = 2, hi = 9)
check_in_range <- function(x, lo = NULL, hi = NULL) {
  result <- !is.na(x)
  if (!is.null(lo)) {
    result <- result & x >= lo
  }
  if (!is.null(hi)) {
    result <- result & x <= hi
  }
  return(result)
}

##########################################################################################
# CHECK FEATURE FILTERS
##########################################################################################
#' @title Check rows against feature filters
#' @description Checks which rows have the feature values that the filters ask for.
#' @details A filter `list(min=,max=)` keeps a range of a numeric feature, both ends included and
#'   either end optional. Any other filter is the set of values to keep; `NA` among them keeps the
#'   missing values (`NA` or `na_fill`).
#' @param X_cats data frame of features, with the one-hot groups merged
#' @param feature_filters named list: feature -> filter; `NULL` for none
#' @param na_fill value that stands for a missing value
#' @return logical vector, one value per row
#' @keywords internal
#' @examples
#' X <- data.frame(
#'   Age = c(20, 35, -999, 50),
#'   Sex = factor(c("male", "female", "female", "male"))
#' )
#' rexplainerdashboard:::check_feature_filters(
#'   X_cats = X,
#'   feature_filters = list(Age = list(min = 30), Sex = "male"),
#'   na_fill = -999
#' )
check_feature_filters <- function(X_cats, feature_filters = NULL, na_fill = NULL) {
  keep <- rep(TRUE, nrow(X_cats))
  if (length(feature_filters) == 0) {
    return(keep)
  }
  if (!is.list(feature_filters) || is.null(names(feature_filters)) ||
    any(!nzchar(names(feature_filters)))) {
    stop("feature_filters must be a named list: feature -> filter", call. = FALSE)
  }
  for (col in names(feature_filters)) {
    if (!col %in% names(X_cats)) {
      stop("feature_filters: unknown feature ", col, call. = FALSE)
    }
    f <- feature_filters[[col]]
    v <- X_cats[[col]]
    missing_v <- is.na(v)
    if (is.numeric(v) && !is.null(na_fill)) {
      missing_v <- missing_v | (!is.na(v) & v == na_fill)
    }
    if (is.list(f)) {
      if (!is.numeric(v)) {
        stop("feature_filters: a range needs a numeric feature, and ", col, " is not", call. = FALSE)
      }
      ok <- !missing_v & check_in_range(v, f$min, f$max)
    } else {
      ok <- !missing_v & as.character(v) %in% as.character(f[!is.na(f)])
      if (anyNA(f)) {
        ok <- ok | missing_v
      }
    }
    keep <- keep & ok
  }
  return(keep)
}

##########################################################################################
# GENERATE CV FOLDS
##########################################################################################
#' @title Generate cross-validation folds
#' @description Generates a fold number for every row, with folds as equal in size as they can be.
#' @details With `stratify=TRUE` each class is spread evenly over the folds. The folds come from
#'   the random stream: set a seed first to get the same folds again.
#' @param y observed outcome
#' @param k number of folds
#' @param stratify spread each class of `y` evenly over the folds
#' @return integer vector of fold numbers, one per row
#' @importFrom stats runif
#' @keywords internal
#' @examples
#' set.seed(1)
#' rexplainerdashboard:::generate_cv_folds(
#'   y = c(0, 0, 0, 0, 1, 1, 1, 1),
#'   k = 2,
#'   stratify = TRUE
#' )
generate_cv_folds <- function(y, k, stratify = FALSE) {
  n <- length(y)
  ord <- if (stratify) order(as.character(y), stats::runif(n)) else sample.int(n)
  fold <- integer(n)
  fold[ord] <- rep_len(seq_len(k), n)
  return(fold)
}

##########################################################################################
# NORMALIZE SHOW METRICS
##########################################################################################
#' @title Normalize the metrics to show
#' @description Turns the `show_metrics` argument into a named list of metric names and functions.
#' @details A name picks a metric of the explainer, and a name in the list renames it, as in
#'   `list(AUC="roc_auc")`. A function is a metric of your own, named by its name in the list or
#'   "custom_1", "custom_2" and so on.
#' @param show_metrics `NULL`, a character vector, or a list of metric names and functions
#' @param available names of the metrics of the explainer
#' @return named list: name shown -> metric name or function; `NULL` for all metrics
#' @keywords internal
#' @examples
#' rexplainerdashboard:::normalize_show_metrics(
#'   show_metrics = list("f1",
#'     AUC = "roc_auc",
#'     function(y, p) mean(y == p)
#'   ),
#'   available = c("accuracy", "f1", "roc_auc")
#' )
normalize_show_metrics <- function(show_metrics, available) {
  if (length(show_metrics) == 0) {
    return(NULL)
  }
  sm <- if (is.function(show_metrics)) list(show_metrics) else as.list(show_metrics)
  nms <- names(sm) %||% rep("", length(sm))
  nms[is.na(nms)] <- ""
  out <- list()
  n_custom <- 0
  for (i in seq_along(sm)) {
    m <- sm[[i]]
    if (is.function(m)) {
      n_custom <- n_custom + 1
      out[[if (nzchar(nms[i])) nms[i] else paste0("custom_", n_custom)]] <- m
      next
    }
    m <- as.character(m)
    if (length(m) != 1 || !m %in% available) {
      stop("Unknown metric: ", paste(m, collapse = ", "), ". Choose from ",
        paste(available, collapse = ", "), ", or pass a function",
        call. = FALSE
      )
    }
    out[[if (nzchar(nms[i])) nms[i] else m]] <- m
  }
  return(out)
}

##########################################################################################
# COMPUTE MEAN METRICS
##########################################################################################
#' @title Average the metrics of the folds
#' @description Computes the mean of each metric over the cross-validation folds.
#' @details A fold where a metric could not be computed (`NA`) is left out of its mean.
#' @param metrics list with one named list of metrics per fold
#' @return named list of means
#' @keywords internal
#' @examples
#' rexplainerdashboard:::compute_mean_metrics(
#'   metrics = list(list(r2 = 0.5, mae = 2), list(r2 = 0.7, mae = NA))
#' )
compute_mean_metrics <- function(metrics) {
  if (length(metrics) == 1) {
    return(metrics[[1]])
  }
  result <- list()
  for (nm in names(metrics[[1]])) {
    v <- vapply(metrics, function(m) as.numeric(m[[nm]])[1], numeric(1))
    result[[nm]] <- if (all(is.na(v))) NA_real_ else mean(v, na.rm = TRUE)
  }
  return(result)
}
