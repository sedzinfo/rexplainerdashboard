##########################################################################################
# GET TREE BACKEND
##########################################################################################
#' @title Get the tree backend of a model
#' @description Finds out whether a model is one of the supported tree ensembles.
#' @param model a fitted model
#' @return "xgboost", "lightgbm", "ranger", "randomForest" or `NA`
#' @keywords internal
#' @examples
#' model <- stats::lm(mpg ~ wt, data = mtcars)
#' rexplainerdashboard:::get_tree_backend(model = model)
get_tree_backend <- function(model) {
  if (inherits(model, "xgb.Booster")) {
    return("xgboost")
  }
  if (inherits(model, "lgb.Booster")) {
    return("lightgbm")
  }
  if (inherits(model, "ranger")) {
    return("ranger")
  }
  if (inherits(model, "randomForest")) {
    return("randomForest")
  }
  result <- NA_character_
  return(result)
}

##########################################################################################
# GET N TREES
##########################################################################################
#' @title Get the number of trees
#' @description Gets the number of trees of a forest, or of boosting rounds of a booster.
#' @param model an xgb.Booster, lgb.Booster, ranger or randomForest model
#' @return number of trees or rounds
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' get_n_trees(model = explainer$model)
get_n_trees <- function(model) {
  backend <- get_tree_backend(model)
  if (is.na(backend)) {
    stop("Not a supported tree-ensemble model: ", paste(class(model), collapse = "/"), call. = FALSE)
  }
  result <- switch(backend,
    xgboost = xgboost::xgb.get.num.boosted.rounds(model),
    lightgbm = model$current_iter(),
    ranger = model$num.trees,
    randomForest = model$ntree
  )
  return(result)
}

##########################################################################################
# GET TREE PREDICTIONS
##########################################################################################
#' @title Get the predictions of the trees
#' @description Gets the prediction of each tree for one row: per tree of a forest, or after each
#'   round of a booster.
#' @details These are the data of the bar chart of the individual trees.
#' @param explainer an explainer of a tree model
#' @param index row name; or give `X_row`
#' @param X_row data frame with one row of encoded features
#' @param pos_label class (classifiers): the predictions are probabilities of this class
#' @return data frame with the columns `tree` and `prediction`
#' @importFrom stats predict
#' @export
#' @examplesIf requireNamespace("ranger", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "ranger")
#' tree_df <- get_tree_predictions(
#'   explainer = explainer,
#'   index = explainer$get_index(idx = 1)
#' )
#' head(tree_df)
get_tree_predictions <- function(explainer, index = NULL, X_row = NULL, pos_label = NULL) {
  model <- explainer$model
  backend <- explainer$tree_backend
  row <- explainer$get_X_row(index = index, X_row = X_row)
  is_clf <- inherits(explainer, "ClassifierExplainer")
  pl <- if (is_clf) resolve_pos_label(explainer, pos_label) else NULL

  if (backend %in% c("xgboost", "lightgbm")) {
    nt <- get_n_trees(model)
    m <- as.matrix(row)
    preds <- numeric(nt)
    for (i in seq_len(nt)) {
      # xgboost >= 3 counts iteration ranges from 1, both ends included
      p <- if (backend == "xgboost") {
        stats::predict(model, m, iterationrange = c(1, i))
      } else {
        stats::predict(model, m, num_iteration = i)
      }
      preds[i] <- if (is_clf) get_class_probability(p, pl)[1] else as.numeric(p)[1]
    }
    return(data.frame(tree = seq_len(nt), prediction = preds))
  }
  if (backend == "randomForest") {
    ind <- stats::predict(model, row, predict.all = TRUE)$individual
    pred <- if (is_clf) {
      as.numeric(as.character(ind[1, ]) == as.character(explainer$y_values[pl]))
    } else {
      as.numeric(ind[1, ])
    }
    return(data.frame(tree = seq_along(pred), prediction = pred))
  }
  if (backend == "ranger") {
    p <- stats::predict(model, row, predict.all = TRUE)$predictions
    if (is_clf) {
      # probability forest: rows x classes x trees
      pred <- as.numeric(p[1, get_ranger_class_column(explainer, pl), ])
    } else {
      pred <- as.numeric(p[1, ])
    }
    return(data.frame(tree = seq_along(pred), prediction = pred))
  }
  stop("Not a supported tree-ensemble model: ", paste(class(model), collapse = "/"), call. = FALSE)
}

##########################################################################################
# GET TREE TABLE
##########################################################################################
#' @title Get one tree as a table
#' @description Gets one tree of the ensemble as a table of nodes.
#' @details The common form behind the decision paths and tree diagrams of all four backends: one
#'   row per node with `id`, `feature`, `split`, `op` ("<", "<=" or "=="), `yes` (the child when
#'   `value op split` holds), `no`, `missing` (the child for a missing value), `leaf`, `value` (the
#'   prediction of a leaf; classifiers: for `pos_label`) and `label` (the text of a leaf). The first
#'   row is the root.
#' @param explainer an explainer of an xgboost, lightgbm, ranger or randomForest model
#' @param tree_idx tree (forests) or boosting round (boosters), from 1
#' @param pos_label class (classifiers); multiclass boosters have one tree per class and round
#' @return data frame with one row per node
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' get_tree_table(explainer = explainer, tree_idx = 1)
get_tree_table <- function(explainer, tree_idx, pos_label = NULL) {
  backend <- explainer$tree_backend
  key <- paste(
    "tree", backend, tree_idx,
    if (inherits(explainer, "ClassifierExplainer")) resolve_pos_label(explainer, pos_label)
  )
  if (!is.null(explainer$cache[[key]])) {
    return(explainer$cache[[key]])
  }
  if (is.na(backend)) {
    stop("Tree tables need an xgboost, lightgbm, ranger or randomForest model", call. = FALSE)
  }
  tt <- switch(backend,
    xgboost = get_xgboost_tree_table(explainer, tree_idx, pos_label),
    lightgbm = get_lightgbm_tree_table(explainer, tree_idx, pos_label),
    ranger = get_ranger_tree_table(explainer, tree_idx, pos_label),
    randomForest = get_randomforest_tree_table(explainer, tree_idx, pos_label)
  )
  assign(key, tt, envir = explainer$cache)
  return(tt)
}

##########################################################################################
# GET DECISIONPATH DF
##########################################################################################
#' @title Get the decision path of a row
#' @description Gets the split conditions that one row meets in one tree.
#' @param explainer an explainer of a tree model
#' @param tree_idx tree (forests) or boosting round (boosters), from 1
#' @param index row name; or give `X_row`
#' @param X_row data frame with one row of encoded features
#' @param pos_label class (classifiers)
#' @return data frame with `Feature` ("Leaf" in the last row), `Split`, `Value`, `Direction`,
#'   `LeafValue`, `LeafLabel` and `NodeID`
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' get_decisionpath_df(
#'   explainer = explainer,
#'   tree_idx = 1,
#'   index = explainer$get_index(idx = 1)
#' )
get_decisionpath_df <- function(explainer, tree_idx, index = NULL, X_row = NULL, pos_label = NULL) {
  tt <- get_tree_table(explainer, tree_idx, pos_label)
  row <- explainer$get_X_row(index = index, X_row = X_row)
  node <- tt$id[1]
  steps <- list()
  repeat {
    i <- match(node, tt$id)
    if (tt$leaf[i]) {
      steps[[length(steps) + 1]] <- data.frame(
        Feature = "Leaf", Split = NA_character_, Value = NA_real_,
        Direction = NA_character_, LeafValue = tt$value[i],
        LeafLabel = tt$label[i], NodeID = node, stringsAsFactors = FALSE
      )
      break
    }
    if (!tt$feature[i] %in% names(row)) {
      stop("The tree splits on '", tt$feature[i], "', which is not a column of X: ",
        "train the model on a matrix or data.frame with the column names of X",
        call. = FALSE
      )
    }
    val <- row[[tt$feature[i]]][1]
    if (is.na(val)) {
      node_next <- if (is.na(tt$missing[i])) tt$no[i] else tt$missing[i]
      direction <- "missing"
    } else {
      go_yes <- check_split(val, tt$op[i], tt$split[i])
      node_next <- if (go_yes) tt$yes[i] else tt$no[i]
      direction <- if (go_yes) tt$op[i] else negate_op(tt$op[i])
    }
    steps[[length(steps) + 1]] <- data.frame(
      Feature = tt$feature[i], Split = tt$split[i],
      Value = as.numeric(val), Direction = direction,
      LeafValue = NA_real_, LeafLabel = NA_character_, NodeID = node,
      stringsAsFactors = FALSE
    )
    node <- node_next
  }
  result <- do.call(rbind, steps)
  return(result)
}

##########################################################################################
# BUILD TREE NETWORK
##########################################################################################
#' @title Build a tree diagram
#' @description Builds the nodes and edges of one tree for visNetwork, with the path of one row in
#'   orange.
#' @details The closest R counterpart of the dtreeviz picture of a tree in the Python library: an
#'   approximation, not the same picture.
#' @param explainer an explainer of a tree model
#' @param tree_idx tree (forests) or boosting round (boosters), from 1
#' @param index row name; or give `X_row`
#' @param X_row data frame with one row of encoded features
#' @param pos_label class (classifiers)
#' @return list with the data frames `nodes` and `edges`
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' net <- build_tree_network(
#'   explainer = explainer,
#'   tree_idx = 1,
#'   index = explainer$get_index(idx = 1)
#' )
#' graph <- visNetwork::visNetwork(nodes = net$nodes, edges = net$edges)
#' if (interactive()) graph
build_tree_network <- function(explainer, tree_idx, index = NULL, X_row = NULL, pos_label = NULL) {
  tt <- get_tree_table(explainer, tree_idx, pos_label)
  path <- get_decisionpath_df(explainer, tree_idx, index = index, X_row = X_row, pos_label = pos_label)
  path_ids <- path$NodeID
  nodes <- data.frame(
    id = tt$id,
    label = ifelse(tt$leaf, paste0("leaf\n", tt$label),
      paste0(tt$feature, "\n", tt$op, " ", tt$split)
    ),
    shape = ifelse(tt$leaf, "box", "ellipse"),
    color = ifelse(tt$id %in% path_ids, "#f47230", "#257de0"),
    font.color = ifelse(tt$id %in% path_ids, "#191919", "white"), stringsAsFactors = FALSE
  )
  splits <- tt[!tt$leaf, , drop = FALSE]
  edges <- data.frame(
    from = c(splits$id, splits$id), to = c(splits$yes, splits$no),
    label = rep(c("yes", "no"), each = nrow(splits)), stringsAsFactors = FALSE
  )
  edges$color <- ifelse(edges$from %in% path_ids & edges$to %in% path_ids, "#f47230", "#c2c2c2")
  result <- list(nodes = nodes, edges = edges)
  return(result)
}

##########################################################################################
# PLOT DECISION TREE
##########################################################################################
#' @title Plot a decision tree
#' @description Plots one tree as an interactive network, with the path of one row in orange.
#' @details The diagram of the trees tab and of the HTML report.
#' @param explainer an explainer of a tree model
#' @param tree_idx tree (forests) or boosting round (boosters), from 1
#' @param index row name; or give `X_row`
#' @param X_row data frame with one row of encoded features
#' @param pos_label class (classifiers)
#' @param height height of the diagram, as CSS
#' @return a visNetwork htmlwidget
#' @importFrom plotly %>%
#' @importFrom visNetwork visEdges visHierarchicalLayout visNetwork visOptions
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' graph <- plot_decision_tree(
#'   explainer = explainer,
#'   tree_idx = 1,
#'   index = explainer$get_index(idx = 1)
#' )
#' if (interactive()) graph
plot_decision_tree <- function(explainer, tree_idx, index = NULL, X_row = NULL, pos_label = NULL,
                               height = "500px") {
  net <- build_tree_network(explainer,
    tree_idx = tree_idx, index = index, X_row = X_row,
    pos_label = pos_label
  )
  result <- visNetwork::visNetwork(net$nodes, net$edges, height = height, width = "100%") %>%
    visNetwork::visEdges(arrows = "to") %>%
    visNetwork::visHierarchicalLayout(direction = "UD", sortMethod = "directed") %>%
    visNetwork::visOptions(highlightNearest = TRUE)
  return(result)
}

##########################################################################################
# GET DECISIONPATH SUMMARY DF
##########################################################################################
#' @title Describe the decision path of a row
#' @description Describes each split of the decision path of one row in one line of text.
#' @param explainer an explainer of a tree model
#' @param tree_idx tree (forests) or boosting round (boosters), from 1
#' @param index row name; or give `X_row`
#' @param X_row data frame with one row of encoded features
#' @param round number of decimals
#' @param pos_label class (classifiers)
#' @return data frame with `Step` and `Description`
#' @export
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' get_decisionpath_summary_df(
#'   explainer = explainer,
#'   tree_idx = 1,
#'   index = explainer$get_index(idx = 1)
#' )
get_decisionpath_summary_df <- function(explainer, tree_idx, index = NULL, X_row = NULL, round = 2,
                                        pos_label = NULL) {
  df <- get_decisionpath_df(explainer, tree_idx, index = index, X_row = X_row, pos_label = pos_label)
  value <- ifelse(df$Value == explainer$na_fill, "missing", as.character(round(df$Value, round)))
  # a booster's leaf holds that tree's addition to the margin, not a prediction
  is_booster <- explainer$tree_backend %in% c("xgboost", "lightgbm")
  leaf_text <- if (is_booster) "Leaf: value added = " else "Leaf: prediction = "
  desc <- ifelse(df$Feature == "Leaf", paste0(leaf_text, df$LeafLabel),
    ifelse(df$Direction == "missing", paste0(df$Feature, " is missing"),
      paste0(df$Feature, " = ", value, " ", df$Direction, " ", df$Split)
    )
  )
  result <- data.frame(Step = seq_len(nrow(df)), Description = desc, stringsAsFactors = FALSE)
  return(result)
}

##########################################################################################
# CHECK SPLIT
##########################################################################################
#' @title Check a split condition
#' @description Checks whether `value op split` holds.
#' @details "==" is the categorical split of lightgbm, with the categories of the left branch
#'   written as "1||4||7".
#' @param value feature value
#' @param op "<", "<=" or "=="
#' @param split split value as text
#' @return `TRUE` or `FALSE`
#' @keywords internal
#' @examples
#' rexplainerdashboard:::check_split(value = 3, op = "<=", split = "3")
#' rexplainerdashboard:::check_split(value = 4, op = "==", split = "1||4||7")
check_split <- function(value, op, split) {
  if (op == "==") {
    return(value %in% as.numeric(strsplit(split, "||", fixed = TRUE)[[1]]))
  }
  split <- as.numeric(split)
  result <- if (op == "<") value < split else value <= split
  return(result)
}

##########################################################################################
# NEGATE OP
##########################################################################################
#' @title Negate a comparison
#' @description Gives the comparison that holds when `op` does not.
#' @param op "<", "<=" or "=="
#' @return ">=", ">" or "!="
#' @keywords internal
#' @examples
#' rexplainerdashboard:::negate_op(op = "<=")
negate_op <- function(op) {
  result <- switch(op,
    "<" = ">=",
    "<=" = ">",
    "==" = "!=",
    op
  )
  return(result)
}

##########################################################################################
# GET BOOSTER TREE ID
##########################################################################################
#' @title Get the number of a booster tree
#' @description Gets the number of the tree of one round and class, from 0 as boosters number them.
#' @details Multiclass boosters grow one tree per class per round, times `num_parallel_tree` for
#'   xgboost.
#' @param tree_idx boosting round, from 1
#' @param pl class number
#' @param n_class number of classes with their own trees
#' @param trees_per_round number of trees per round
#' @return tree number, from 0
#' @keywords internal
#' @examples
#' rexplainerdashboard:::get_booster_tree_id(
#'   tree_idx = 2,
#'   pl = 3,
#'   n_class = 3,
#'   trees_per_round = 3
#' )
get_booster_tree_id <- function(tree_idx, pl, n_class, trees_per_round) {
  per_class <- trees_per_round %/% n_class
  result <- (tree_idx - 1) * trees_per_round + (pl - 1) * per_class
  return(result)
}

##########################################################################################
# GET BOOSTER N CLASS
##########################################################################################
#' @title Count the classes with their own trees
#' @description Counts the classes that have their own trees in a booster.
#' @param explainer an explainer of a booster
#' @return number of classes; 1 for regression and binary models
#' @keywords internal
#' @examples
#' explainer <- build_demo_explainer(type = "classifier")
#' rexplainerdashboard:::get_booster_n_class(explainer = explainer)
get_booster_n_class <- function(explainer) {
  multiclass <- inherits(explainer, "ClassifierExplainer") && length(explainer$labels) > 2
  result <- if (multiclass) length(explainer$labels) else 1
  return(result)
}

##########################################################################################
# FORMAT LEAF LABEL
##########################################################################################
#' @title Format the value of a leaf
#' @description Formats the values of leaves with four significant digits.
#' @param value values of leaves
#' @return character vector
#' @keywords internal
#' @examples
#' rexplainerdashboard:::format_leaf_label(value = 0.123456)
format_leaf_label <- function(value) {
  result <- as.character(signif(value, 4))
  return(result)
}

##########################################################################################
# GET XGBOOST TREE TABLE
##########################################################################################
#' @title Get an xgboost tree as a table
#' @description Gets one tree of an xgboost model in the form of [get_tree_table()].
#' @param explainer an explainer of an xgboost model
#' @param tree_idx boosting round, from 1
#' @param pos_label class (multiclass models)
#' @return data frame with one row per node
#' @keywords internal
#' @examplesIf requireNamespace("xgboost", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "xgboost")
#' rexplainerdashboard:::get_xgboost_tree_table(
#'   explainer = explainer,
#'   tree_idx = 1
#' )
get_xgboost_tree_table <- function(explainer, tree_idx, pos_label = NULL) {
  model <- explainer$model
  if (is.null(explainer$cache[["xgb_dt"]])) {
    assign("xgb_dt", as.data.frame(xgboost::xgb.model.dt.tree(model = model)), envir = explainer$cache)
  }
  dt <- explainer$cache[["xgb_dt"]]
  n_class <- get_booster_n_class(explainer)
  pl <- if (n_class > 1) resolve_pos_label(explainer, pos_label) else 1
  trees_per_round <- length(unique(dt$Tree)) %/% get_n_trees(model)
  td <- dt[dt$Tree == get_booster_tree_id(tree_idx, pl, n_class, trees_per_round), , drop = FALSE]
  leaf <- td$Feature == "Leaf"
  # for a leaf row, xgb.model.dt.tree() keeps the leaf value in `Gain`
  result <- data.frame(
    id = td$ID, feature = ifelse(leaf, NA_character_, td$Feature),
    split = ifelse(leaf, NA_character_, as.character(signif(td$Split, 6))), op = "<",
    yes = td$Yes, no = td$No, missing = td$Missing, leaf = leaf,
    value = ifelse(leaf, td$Gain, NA_real_),
    label = ifelse(leaf, format_leaf_label(td$Gain), NA_character_),
    stringsAsFactors = FALSE
  )
  return(result)
}

##########################################################################################
# GET LIGHTGBM TREE TABLE
##########################################################################################
#' @title Get a lightgbm tree as a table
#' @description Gets one tree of a lightgbm model in the form of [get_tree_table()].
#' @param explainer an explainer of a lightgbm model
#' @param tree_idx boosting round, from 1
#' @param pos_label class (multiclass models)
#' @return data frame with one row per node
#' @keywords internal
#' @examplesIf requireNamespace("lightgbm", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "lightgbm")
#' rexplainerdashboard:::get_lightgbm_tree_table(
#'   explainer = explainer,
#'   tree_idx = 1
#' )
get_lightgbm_tree_table <- function(explainer, tree_idx, pos_label = NULL) {
  model <- explainer$model
  if (is.null(explainer$cache[["lgb_dt"]])) {
    assign("lgb_dt", as.data.frame(lightgbm::lgb.model.dt.tree(model)), envir = explainer$cache)
  }
  dt <- explainer$cache[["lgb_dt"]]
  n_class <- get_booster_n_class(explainer)
  pl <- if (n_class > 1) resolve_pos_label(explainer, pos_label) else 1
  td <- dt[dt$tree_index == get_booster_tree_id(tree_idx, pl, n_class, n_class), , drop = FALSE]
  leaf <- !is.na(td$leaf_index)
  id <- ifelse(leaf, paste0("L", td$leaf_index), paste0("S", td$split_index))
  parent <- ifelse(leaf, paste0("S", td$leaf_parent), paste0("S", td$node_parent))
  # the table lists the nodes depth first, left child before right child
  yes <- no <- rep(NA_character_, nrow(td))
  for (i in which(!leaf)) {
    children <- id[parent == id[i]]
    yes[i] <- children[1]
    no[i] <- children[2]
  }
  default_left <- as.logical(td$default_left)
  result <- data.frame(
    id = id, feature = ifelse(leaf, NA_character_, td$split_feature),
    split = ifelse(leaf, NA_character_,
      format_lightgbm_threshold(td$threshold, td$decision_type)
    ),
    op = ifelse(leaf, NA_character_, as.character(td$decision_type)), yes = yes, no = no,
    missing = ifelse(!leaf & default_left %in% TRUE, yes, no), leaf = leaf,
    value = ifelse(leaf, td$leaf_value, NA_real_),
    label = ifelse(leaf, format_leaf_label(td$leaf_value), NA_character_),
    stringsAsFactors = FALSE
  )
  return(result)
}

##########################################################################################
# FORMAT LIGHTGBM THRESHOLD
##########################################################################################
#' @title Format lightgbm thresholds
#' @description Formats the thresholds of lightgbm splits as text.
#' @details The numbers of "<=" splits get 6 digits, so the 1e-35 of a 0/1 column does not show as
#'   1.00000001800251e-35; "==" splits keep their lists of categories such as "1||4".
#' @param threshold thresholds of the splits
#' @param decision_type "<=" or "==" for each split
#' @return character vector
#' @keywords internal
#' @examples
#' rexplainerdashboard:::format_lightgbm_threshold(
#'   threshold = c("1.00000001800251e-35", "1||4"),
#'   decision_type = c("<=", "==")
#' )
format_lightgbm_threshold <- function(threshold, decision_type) {
  out <- as.character(threshold)
  num <- !is.na(decision_type) & decision_type != "=="
  out[num] <- as.character(signif(as.numeric(threshold[num]), 6))
  return(out)
}

##########################################################################################
# GET RANGER CLASS COLUMN
##########################################################################################
#' @title Get the ranger column of a class
#' @description Gets the column of class `pl` in the probabilities of a ranger forest, matched by
#'   class value.
#' @param explainer an explainer of a ranger probability forest
#' @param pl class number
#' @return column number
#' @keywords internal
#' @examplesIf requireNamespace("ranger", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "ranger")
#' rexplainerdashboard:::get_ranger_class_column(explainer = explainer, pl = 2)
get_ranger_class_column <- function(explainer, pl) {
  lv <- as.character(explainer$model$forest$levels %||% explainer$model$forest$class.values)
  k <- match(as.character(explainer$y_values[pl]), lv)
  result <- if (is.na(k)) pl else k
  return(result)
}

##########################################################################################
# GET RANGER TREE TABLE
##########################################################################################
#' @title Get a ranger tree as a table
#' @description Gets one tree of a ranger model in the form of [get_tree_table()].
#' @param explainer an explainer of a ranger model
#' @param tree_idx tree, from 1
#' @param pos_label class (classifiers)
#' @return data frame with one row per node
#' @keywords internal
#' @examplesIf requireNamespace("ranger", quietly = TRUE)
#' explainer <- build_demo_explainer(type = "classifier", model = "ranger")
#' rexplainerdashboard:::get_ranger_tree_table(
#'   explainer = explainer,
#'   tree_idx = 1
#' )
get_ranger_tree_table <- function(explainer, tree_idx, pos_label = NULL) {
  ti <- ranger::treeInfo(explainer$model, tree = tree_idx)
  leaf <- ti$terminal
  if (inherits(explainer, "ClassifierExplainer")) {
    pred_cols <- grep("^pred\\.", names(ti), value = TRUE)
    value <- ti[[pred_cols[get_ranger_class_column(
      explainer,
      resolve_pos_label(explainer, pos_label)
    )]]]
  } else {
    value <- ti$prediction
  }
  result <- data.frame(
    id = as.character(ti$nodeID), feature = ifelse(leaf, NA_character_, ti$splitvarName),
    split = ifelse(leaf, NA_character_, as.character(signif(ti$splitval, 6))), op = "<=",
    yes = as.character(ti$leftChild), no = as.character(ti$rightChild),
    missing = NA_character_, leaf = leaf, value = ifelse(leaf, value, NA_real_),
    label = ifelse(leaf, format_leaf_label(value), NA_character_),
    stringsAsFactors = FALSE
  )
  return(result)
}

##########################################################################################
# GET RANDOMFOREST TREE TABLE
##########################################################################################
#' @title Get a randomForest tree as a table
#' @description Gets one tree of a randomForest model in the form of [get_tree_table()].
#' @details A classification tree votes for one class: the value of a leaf is 1 for `pos_label`
#'   and 0 otherwise.
#' @param explainer an explainer of a randomForest model
#' @param tree_idx tree, from 1
#' @param pos_label class (classifiers)
#' @return data frame with one row per node
#' @keywords internal
#' @examplesIf requireNamespace("randomForest", quietly = TRUE)
#' explainer <- build_demo_explainer(
#'   type = "classifier",
#'   model = "randomForest"
#' )
#' rexplainerdashboard:::get_randomforest_tree_table(
#'   explainer = explainer,
#'   tree_idx = 1
#' )
get_randomforest_tree_table <- function(explainer, tree_idx, pos_label = NULL) {
  tr <- randomForest::getTree(explainer$model, tree_idx, labelVar = TRUE)
  leaf <- tr$status == -1
  if (inherits(explainer, "ClassifierExplainer")) {
    # a classification tree votes for one class: 1 for pos_label, else 0
    cls <- as.character(tr$prediction)
    value <- as.numeric(cls == as.character(explainer$y_values[resolve_pos_label(explainer, pos_label)]))
    label <- cls
  } else {
    value <- as.numeric(tr$prediction)
    label <- format_leaf_label(value)
  }
  result <- data.frame(
    id = as.character(seq_len(nrow(tr))),
    feature = ifelse(leaf, NA_character_, as.character(tr$`split var`)),
    split = ifelse(leaf, NA_character_, as.character(signif(tr$`split point`, 6))),
    op = "<=", yes = as.character(tr$`left daughter`),
    no = as.character(tr$`right daughter`), missing = NA_character_, leaf = leaf,
    value = ifelse(leaf, value, NA_real_), label = ifelse(leaf, label, NA_character_),
    stringsAsFactors = FALSE
  )
  return(result)
}
