##########################################################################################
# %||%
##########################################################################################
#' @title Use a default for NULL
#' @description Returns `a`, or `b` when `a` is `NULL`.
#' @details Base R has this operator only from R 4.4 on; this package supports R 4.1 and later.
#' @param a a value or `NULL`
#' @param b the value to use when `a` is `NULL`
#' @return `a`, or `b` when `a` is `NULL`
#' @name null-default
#' @keywords internal
#' @examples
#' rexplainerdashboard:::`%||%`(a = NULL, b = "default")
#' rexplainerdashboard:::`%||%`(a = "given", b = "default")
`%||%` <- function(a, b) {
  result <- if (is.null(a)) b else a
  return(result)
}

##########################################################################################
# NORMALIZE CATS
##########################################################################################
#' @title Normalize the categorical groups
#' @description Turns the `cats` argument into a named list of the one-hot columns of each group.
#' @details It takes the forms the Python library takes: `NULL`, prefixes such as
#'   `c("Sex","Deck")` (every column that starts with `Sex_` joins the group `Sex`), or a list of
#'   named groups such as `list(Gender=c("Sex_female","Sex_male"))`, unnamed prefixes allowed too.
#'   Columns that are not in `X` are left out, and a group without columns gives a warning.
#' @param cats `NULL`, a character vector of prefixes, or a list of groups
#' @param X data frame of encoded features
#' @return named list: group -> its one-hot columns in `X`
#' @keywords internal
#' @examples
#' X <- get_titanic_survival()$X_test
#' rexplainerdashboard:::normalize_cats(cats = c("Sex", "Deck"), X = X)
normalize_cats <- function(cats, X) {
  if (is.null(cats) || length(cats) == 0) {
    return(list())
  }
  cats <- as.list(cats)
  nms <- names(cats) %||% rep("", length(cats))
  out <- list()
  for (i in seq_along(cats)) {
    if (nzchar(nms[i])) {
      group <- nms[i]
      cols <- as.character(cats[[i]])
    } else {
      group <- as.character(cats[[i]])[1]
      cols <- names(X)[startsWith(names(X), paste0(group, "_"))]
    }
    cols <- cols[cols %in% names(X)]
    if (length(cols) == 0) {
      warning("cats: no column of X belongs to group '", group, "'", call. = FALSE)
      next
    }
    out[[group]] <- cols
  }
  return(out)
}

##########################################################################################
# GET CAT LEVEL COLS
##########################################################################################
#' @title Get the column of each level
#' @description Maps each level of a categorical group to its one-hot column.
#' @details The level is the column name without the prefix `<group>_` (`Sex_male` gives
#'   `male`); a column without that prefix keeps its full name. `merge_categoricals()`, the PDP
#'   grid and the what-if editor all map levels to columns with this function.
#' @param cats named list of one-hot groups
#' @param group name of one group
#' @return named character vector: level -> column
#' @importFrom stats setNames
#' @keywords internal
#' @examples
#' rexplainerdashboard:::get_cat_level_cols(cats = titanic_cats, group = "Sex")
get_cat_level_cols <- function(cats, group) {
  cols <- cats[[group]]
  prefix <- paste0(group, "_")
  lvls <- ifelse(startsWith(cols, prefix), substring(cols, nchar(prefix) + 1), cols)
  result <- stats::setNames(cols, lvls)
  return(result)
}

##########################################################################################
# MERGE CATEGORICALS
##########################################################################################
#' @title Merge one-hot columns into factors
#' @description Merges the one-hot columns of each group into one factor column.
#' @details A row with none of the columns of a group set gets the level of the group in
#'   `notencoded`, or `NA`.
#' @param X data frame of encoded features
#' @param cats named list of one-hot groups
#' @param notencoded named list: group -> level of the rows with none of its columns set
#' @return `X` with one factor column per group instead of its one-hot columns
#' @keywords internal
#' @examples
#' X <- get_titanic_survival()$X_test[1:3, ]
#' rexplainerdashboard:::merge_categoricals(X = X, cats = titanic_cats)
merge_categoricals <- function(X, cats, notencoded = NULL) {
  if (length(cats) == 0) {
    return(X)
  }
  X_cats <- X
  for (group in names(cats)) {
    lc <- get_cat_level_cols(cats, group)
    lc <- lc[lc %in% names(X)]
    if (length(lc) == 0) {
      next
    }
    hot <- as.matrix(X[, lc, drop = FALSE]) == 1
    hot[is.na(hot)] <- FALSE
    first <- max.col(hot, ties.method = "first")
    first[rowSums(hot) == 0] <- NA_integer_
    values <- names(lc)[first]
    lvls <- names(lc)
    label <- notencoded[[group]]
    if (!is.null(label) && anyNA(first)) {
      values[is.na(first)] <- label
      lvls <- union(lvls, label)
    }
    X_cats[[group]] <- factor(values, levels = lvls)
    X_cats[lc] <- NULL
  }
  return(X_cats)
}

##########################################################################################
# NORMALIZE CATS NOTENCODED
##########################################################################################
#' @title Normalize the levels of rows without a level
#' @description Turns the `cats_notencoded` argument into a named list of one label per group.
#' @details The rows that have none of the one-hot columns of a group set show this label instead
#'   of `NA`, and the what-if inputs offer it.
#' @param cats_notencoded `NULL`, or a named list or vector: group -> label
#' @param cats named list of one-hot groups
#' @return named list: group -> label
#' @keywords internal
#' @examples
#' rexplainerdashboard:::normalize_cats_notencoded(
#'   cats_notencoded = list(Deck = "Unknown"),
#'   cats = titanic_cats
#' )
normalize_cats_notencoded <- function(cats_notencoded, cats) {
  if (length(cats_notencoded) == 0) {
    return(list())
  }
  x <- as.list(cats_notencoded)
  if (is.null(names(x)) || any(!nzchar(names(x)))) {
    stop("cats_notencoded must be named: one-hot group -> label", call. = FALSE)
  }
  unknown <- setdiff(names(x), names(cats))
  if (length(unknown) > 0) {
    stop("cats_notencoded: these groups are not in cats: ", paste(unknown, collapse = ", "), call. = FALSE)
  }
  result <- lapply(x, function(v) as.character(v)[1])
  return(result)
}

##########################################################################################
# MERGE SHAP COLUMNS
##########################################################################################
#' @title Add up the SHAP values of each group
#' @description Adds up the SHAP columns of each one-hot group into one column.
#' @details SHAP values are additive, so the value of a group is the sum of its columns.
#' @param S matrix or data frame of SHAP values of the encoded columns
#' @param cats named list of one-hot groups
#' @return data frame with one column per feature
#' @keywords internal
#' @examples
#' S <- data.frame(
#'   Age = c(0.1, -0.2),
#'   Sex_female = c(0.3, -0.1),
#'   Sex_male = c(0.2, -0.1)
#' )
#' rexplainerdashboard:::merge_shap_columns(
#'   S = S,
#'   cats = list(Sex = c("Sex_female", "Sex_male"))
#' )
merge_shap_columns <- function(S, cats) {
  S <- as.data.frame(S)
  for (group in names(cats)) {
    cols <- intersect(cats[[group]], names(S))
    if (length(cols) == 0) {
      next
    }
    S[[group]] <- rowSums(S[, cols, drop = FALSE])
    S[cols] <- NULL
  }
  return(S)
}

##########################################################################################
# RESOLVE POS LABEL
##########################################################################################
#' @title Get the number of a class
#' @description Turns a class label or number into the number of the class.
#' @param explainer a `ClassifierExplainer`
#' @param pos_label a label, a number, or `NULL` for the explainer's own `pos_label`
#' @return class number, from 1 to the number of classes
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' rexplainerdashboard:::resolve_pos_label(
#'   explainer = explainer,
#'   pos_label = "Not survived"
#' )
#' rexplainerdashboard:::resolve_pos_label(
#'   explainer = explainer,
#'   pos_label = NULL
#' )
resolve_pos_label <- function(explainer, pos_label) {
  if (is.null(pos_label)) {
    return(explainer$pos_label)
  }
  if (is.character(pos_label)) {
    idx <- match(pos_label, explainer$labels)
    if (is.na(idx)) {
      stop("Unknown label: ", pos_label, call. = FALSE)
    }
    return(idx)
  }
  idx <- as.integer(pos_label)
  if (is.na(idx) || idx < 1 || idx > length(explainer$labels)) {
    stop("pos_label must be a label or a number from 1 to ", length(explainer$labels), call. = FALSE)
  }
  return(idx)
}

##########################################################################################
# GET CLASS PROBABILITY
##########################################################################################
#' @title Get the probability of one class
#' @description Gets the probability of class `pl` from a prediction.
#' @details A matrix has one column per class; a vector is the probability of the second of two
#'   classes.
#' @param p matrix of probabilities, or the probabilities of the second class
#' @param pl class number
#' @return numeric vector of probabilities
#' @keywords internal
#' @examples
#' rexplainerdashboard:::get_class_probability(p = c(0.2, 0.9), pl = 1)
#' rexplainerdashboard:::get_class_probability(
#'   p = matrix(c(0.8, 0.1, 0.2, 0.9), ncol = 2),
#'   pl = 2
#' )
get_class_probability <- function(p, pl) {
  if (is.matrix(p)) {
    return(p[, pl])
  }
  p <- as.numeric(p)
  result <- if (pl == 1) 1 - p else p
  return(result)
}

##########################################################################################
# RUN WITH SEED
##########################################################################################
#' @title Run code with a fixed seed
#' @description Runs code with a fixed seed and puts the random stream of the caller back
#'   afterwards.
#' @details The results are reproducible, and the random numbers of the user do not change.
#' @param seed seed for `set.seed()`, or `NULL` to run the code as it is
#' @param code code to run
#' @return the value of `code`
#' @keywords internal
#' @examples
#' rexplainerdashboard:::run_with_seed(seed = 1, code = sample(10, 3))
#' rexplainerdashboard:::run_with_seed(seed = 1, code = sample(10, 3))
run_with_seed <- function(seed, code) {
  if (is.null(seed)) {
    return(code)
  }
  had_seed <- exists(".Random.seed", envir = globalenv(), inherits = FALSE)
  if (had_seed) {
    old_seed <- get(".Random.seed", envir = globalenv(), inherits = FALSE)
  }
  on.exit(if (had_seed) {
    assign(".Random.seed", old_seed, envir = globalenv())
  } else {
    rm(".Random.seed", envir = globalenv())
  })
  set.seed(seed)
  return(code)
}

##########################################################################################
# SPREAD ROWS
##########################################################################################
#' @title Pick evenly spaced rows
#' @description Picks up to `n` evenly spaced rows of a data frame.
#' @details The background sample is the same on every run, and the random stream is not used.
#' @param X data frame
#' @param n number of rows; `NULL` for all rows
#' @return data frame of at most `n` rows of `X`
#' @keywords internal
#' @examples
#' rexplainerdashboard:::spread_rows(X = mtcars, n = 4)
spread_rows <- function(X, n = 50) {
  if (is.null(n) || nrow(X) <= n) {
    return(X)
  }
  result <- X[unique(round(seq(1, nrow(X), length.out = n))), , drop = FALSE]
  return(result)
}

##########################################################################################
# SPREAD JITTER
##########################################################################################
#' @title Spread offsets evenly
#' @description Generates evenly spread offsets between `-width` and `width` from a golden-ratio
#'   sequence.
#' @details The dots of the SHAP summary keep their place when the plot is drawn again.
#' @param n number of offsets
#' @param width largest offset
#' @return numeric vector of `n` offsets
#' @keywords internal
#' @examples
#' rexplainerdashboard:::spread_jitter(n = 5, width = 0.35)
spread_jitter <- function(n, width = 0.35) {
  result <- ((seq_len(n) * 0.6180339887) %% 1 - 0.5) * 2 * width
  return(result)
}

##########################################################################################
# FORMAT VALUE
##########################################################################################
#' @title Format a feature value
#' @description Formats one feature value as text, with the `na_fill` value shown as "missing".
#' @param v a feature value
#' @param na_fill value that stands for a missing value
#' @return character string
#' @keywords internal
#' @examples
#' rexplainerdashboard:::format_value(v = 3.14159265, na_fill = -999)
#' rexplainerdashboard:::format_value(v = -999, na_fill = -999)
format_value <- function(v, na_fill = NULL) {
  if (is.numeric(v)) {
    if (!is.null(na_fill) && !is.na(v) && v == na_fill) {
      return("missing")
    }
    return(as.character(signif(v, 6)))
  }
  result <- as.character(v)
  return(result)
}

##########################################################################################
# READ REACTIVE
##########################################################################################
#' @title Read an optional reactive
#' @description Reads the value of an optional reactive argument of a module.
#' @param r a reactive, or `NULL`
#' @return the value of `r`, or `NULL`
#' @keywords internal
#' @examples
#' rexplainerdashboard:::read_reactive(r = NULL)
#' shiny::isolate(rexplainerdashboard:::read_reactive(r = shiny::reactive(5)))
read_reactive <- function(r) {
  result <- if (is.null(r)) NULL else r()
  return(result)
}

##########################################################################################
# READ NUMBER
##########################################################################################
#' @title Read a number
#' @description Reads one number, such as the value of a numeric input, or gives the default when
#'   the value is missing, empty or not a number.
#' @param value value to read
#' @param default value when `value` is not one number
#' @return a number
#' @keywords internal
#' @examples
#' rexplainerdashboard:::read_number(value = 5, default = 10)
#' rexplainerdashboard:::read_number(value = NA, default = 10)
#' rexplainerdashboard:::read_number(value = NULL, default = 10)
read_number <- function(value, default) {
  result <- if (is.numeric(value) && length(value) == 1 && !is.na(value)) value else default
  return(result)
}
