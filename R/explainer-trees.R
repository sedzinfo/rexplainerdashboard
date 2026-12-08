##########################################################################################
# TREE BACKEND OF
##########################################################################################
#' Detect whether a model is a supported tree ensemble
#' @param model a fitted model
#' @return "xgboost", "lightgbm", "ranger", "randomForest" or `NA`
#' @keywords internal
tree_backend_of<-function(model) {
  if(inherits(model,"xgb.Booster"))
    return("xgboost")
  if(inherits(model,"lgb.Booster"))
    return("lightgbm")
  if(inherits(model,"ranger"))
    return("ranger")
  if(inherits(model,"randomForest"))
    return("randomForest")
  result<-NA_character_
  return(result)
}

##########################################################################################
# N TREES
##########################################################################################
#' Number of trees of a forest, or of boosting rounds of a booster
#' @param model an xgb.Booster, lgb.Booster, ranger or randomForest model
#' @export
n_trees<-function(model) {
  backend<-tree_backend_of(model)
  if(is.na(backend))
    stop("Not a supported tree-ensemble model: ",paste(class(model),collapse="/"),call.=FALSE)
  result<-switch(backend,xgboost=xgboost::xgb.get.num.boosted.rounds(model),
                 lightgbm=model$current_iter(),ranger=model$num.trees,randomForest=model$ntree)
  return(result)
}

##########################################################################################
# GET TREE PREDICTIONS
##########################################################################################
#' Per-tree (forests) or cumulative-after-N-rounds (boosters) predictions for
#' one observation: the data of the "individual trees" bar chart
#'
#' @param explainer a ClassifierExplainer or RegressionExplainer of a tree model
#' @param index stored row index, or supply `X_row` directly
#' @param X_row a 1-row data.frame of encoded columns
#' @param pos_label class (classifiers); predictions are probabilities of this class
#' @return data.frame with `tree` and `prediction`
#' @export
get_tree_predictions<-function(explainer,index=NULL,X_row=NULL,pos_label=NULL) {
  model<-explainer$model
  backend<-explainer$tree_backend
  row<-explainer$get_X_row(index=index,X_row=X_row)
  is_clf<-inherits(explainer,"ClassifierExplainer")
  pl<-if(is_clf) resolve_pos_label(explainer,pos_label) else NULL

  if(backend%in%c("xgboost","lightgbm")) {
    nt<-n_trees(model)
    m<-as.matrix(row)
    preds<-numeric(nt)
    for(i in seq_len(nt)) {
      # xgboost >= 3 counts iteration ranges from 1, both ends included
      p<-if(backend=="xgboost") {
        stats::predict(model,m,iterationrange=c(1,i))
      } else {
        stats::predict(model,m,num_iteration=i)
      }
      preds[i]<-if(is_clf) class_probability(p,pl)[1] else as.numeric(p)[1]
    }
    return(data.frame(tree=seq_len(nt),prediction=preds))
  }
  if(backend=="randomForest") {
    ind<-stats::predict(model,row,predict.all=TRUE)$individual
    pred<-if(is_clf) {
      as.numeric(as.character(ind[1,])==as.character(explainer$y_values[pl]))
    } else {
      as.numeric(ind[1,])
    }
    return(data.frame(tree=seq_along(pred),prediction=pred))
  }
  if(backend=="ranger") {
    p<-stats::predict(model,row,predict.all=TRUE)$predictions
    if(is_clf) {
      # probability forest: rows x classes x trees
      pred<-as.numeric(p[1,ranger_class_column(explainer,pl),])
    } else {
      pred<-as.numeric(p[1,])
    }
    return(data.frame(tree=seq_along(pred),prediction=pred))
  }
  stop("Not a supported tree-ensemble model: ",paste(class(model),collapse="/"),call.=FALSE)
}

##########################################################################################
# GET TREE TABLE
##########################################################################################
#' One tree of the ensemble as a table of nodes
#'
#' The common representation behind decision paths and tree diagrams of all
#' four backends: one row per node with `id`, `feature`, `split`, `op` ("<",
#' "<=" or "=="), `yes` (child when `value op split` holds), `no`, `missing`
#' (child for a missing value), `leaf`, `value` (leaf prediction; classifiers:
#' for `pos_label`) and `label` (leaf text). The first row is the root.
#'
#' @param explainer an explainer of an xgboost, lightgbm, ranger or randomForest model
#' @param tree_idx 1-based tree (forests) or boosting round (boosters)
#' @param pos_label class (classifiers); multiclass boosters have one tree per class and round
#' @export
get_tree_table<-function(explainer,tree_idx,pos_label=NULL) {
  backend<-explainer$tree_backend
  key<-paste("tree",backend,tree_idx,
             if(inherits(explainer,"ClassifierExplainer")) resolve_pos_label(explainer,pos_label))
  if(!is.null(explainer$cache[[key]]))
    return(explainer$cache[[key]])
  if(is.na(backend))
    stop("Tree tables need an xgboost, lightgbm, ranger or randomForest model",call.=FALSE)
  tt<-switch(backend,xgboost=xgboost_tree_table(explainer,tree_idx,pos_label),
             lightgbm=lightgbm_tree_table(explainer,tree_idx,pos_label),
             ranger=ranger_tree_table(explainer,tree_idx,pos_label),
             randomForest=randomforest_tree_table(explainer,tree_idx,pos_label))
  assign(key,tt,envir=explainer$cache)
  return(tt)
}

##########################################################################################
# GET DECISIONPATH DF
##########################################################################################
#' Decision path: the split conditions one observation meets in one tree
#'
#' @param explainer a ClassifierExplainer/RegressionExplainer built on a tree model
#' @param tree_idx 1-based tree (forests) or boosting round (boosters)
#' @param index stored row index, or supply `X_row` directly
#' @param X_row a 1-row data.frame of encoded columns
#' @param pos_label class (classifiers)
#' @return data.frame with `Feature` ("Leaf" in the last row), `Split`,
#'   `Value`, `Direction`, `LeafValue`, `LeafLabel` and `NodeID`
#' @export
get_decisionpath_df<-function(explainer,tree_idx,index=NULL,X_row=NULL,pos_label=NULL) {
  tt<-get_tree_table(explainer,tree_idx,pos_label)
  row<-explainer$get_X_row(index=index,X_row=X_row)
  node<-tt$id[1]
  steps<-list()
  repeat {
    i<-match(node,tt$id)
    if(tt$leaf[i]) {
      steps[[length(steps)+1]]<-data.frame(Feature="Leaf",Split=NA_character_,Value=NA_real_,
                                           Direction=NA_character_,LeafValue=tt$value[i],
                                           LeafLabel=tt$label[i],NodeID=node,stringsAsFactors=FALSE)
      break
    }
    if(!tt$feature[i]%in%names(row)) {
      stop("The tree splits on '",tt$feature[i],"', which is not a column of X: ",
           "train the model on a matrix or data.frame with the column names of X",call.=FALSE)
    }
    val<-row[[tt$feature[i]]][1]
    if(is.na(val)) {
      node_next<-if(is.na(tt$missing[i])) tt$no[i] else tt$missing[i]
      direction<-"missing"
    } else {
      go_yes<-split_holds(val,tt$op[i],tt$split[i])
      node_next<-if(go_yes) tt$yes[i] else tt$no[i]
      direction<-if(go_yes) tt$op[i] else negate_op(tt$op[i])
    }
    steps[[length(steps)+1]]<-data.frame(Feature=tt$feature[i],Split=tt$split[i],
                                         Value=as.numeric(val),Direction=direction,
                                         LeafValue=NA_real_,LeafLabel=NA_character_,NodeID=node,
                                         stringsAsFactors=FALSE)
    node<-node_next
  }
  result<-do.call(rbind,steps)
  return(result)
}

##########################################################################################
# BUILD TREE NETWORK
##########################################################################################
#' Full tree structure plus the path one observation takes, as visNetwork
#' `nodes`/`edges` data.frames
#'
#' The closest R equivalent of Python's dtreeviz single-tree SVG (an
#' approximation, not a faithful visual match; see the package README).
#' @inheritParams get_decisionpath_df
#' @export
build_tree_network<-function(explainer,tree_idx,index=NULL,X_row=NULL,pos_label=NULL) {
  tt<-get_tree_table(explainer,tree_idx,pos_label)
  path<-get_decisionpath_df(explainer,tree_idx,index=index,X_row=X_row,pos_label=pos_label)
  path_ids<-path$NodeID
  nodes<-data.frame(id=tt$id,
                    label=ifelse(tt$leaf,paste0("leaf\n",tt$label),
                                 paste0(tt$feature,"\n",tt$op," ",tt$split)),
                    shape=ifelse(tt$leaf,"box","ellipse"),
                    color=ifelse(tt$id%in%path_ids,"#f47230","#257de0"),
                    font.color=ifelse(tt$id%in%path_ids,"#191919","white"),stringsAsFactors=FALSE)
  splits<-tt[!tt$leaf,,drop=FALSE]
  edges<-data.frame(from=c(splits$id,splits$id),to=c(splits$yes,splits$no),
                    label=rep(c("yes","no"),each=nrow(splits)),stringsAsFactors=FALSE)
  edges$color<-ifelse(edges$from%in%path_ids&edges$to%in%path_ids,"#f47230","#c2c2c2")
  result<-list(nodes=nodes,edges=edges)
  return(result)
}

##########################################################################################
# GET DECISIONPATH SUMMARY DF
##########################################################################################
#' Human-readable decision path (one row of text per split)
#' @inheritParams get_decisionpath_df
#' @param round number of decimals
#' @export
get_decisionpath_summary_df<-function(explainer,tree_idx,index=NULL,X_row=NULL,round=2,
                                      pos_label=NULL) {
  df<-get_decisionpath_df(explainer,tree_idx,index=index,X_row=X_row,pos_label=pos_label)
  value<-ifelse(df$Value==explainer$na_fill,"missing",as.character(round(df$Value,round)))
  # a booster's leaf holds that tree's addition to the margin, not a prediction
  is_booster<-explainer$tree_backend%in%c("xgboost","lightgbm")
  leaf_text<-if(is_booster) "Leaf: value added = " else "Leaf: prediction = "
  desc<-ifelse(df$Feature=="Leaf",paste0(leaf_text,df$LeafLabel),
               ifelse(df$Direction=="missing",paste0(df$Feature," is missing"),
                      paste0(df$Feature," = ",value," ",df$Direction," ",df$Split)))
  result<-data.frame(Step=seq_len(nrow(df)),Description=desc,stringsAsFactors=FALSE)
  return(result)
}

##########################################################################################
# SPLIT HOLDS
##########################################################################################
# Does `value op split` hold? "==" is lightgbm's categorical split, with the
# categories of the left branch written as "1||4||7".
split_holds<-function(value,op,split) {
  if(op=="==")
    return(value%in%as.numeric(strsplit(split,"||",fixed=TRUE)[[1]]))
  split<-as.numeric(split)
  result<-if(op=="<") value<split else value<=split
  return(result)
}

##########################################################################################
# NEGATE OP
##########################################################################################
negate_op<-function(op) {
  result<-switch(op,"<"=">=","<="=">","=="="!=",op)
  return(result)
}

##########################################################################################
# BOOSTER TREE ID
##########################################################################################
# Index of the tree of round `tree_idx` (1-based) for class `pl`, 0-based as
# boosters number their trees: multiclass boosters grow one tree per class
# per round (times num_parallel_tree for xgboost).
booster_tree_id<-function(tree_idx,pl,n_class,trees_per_round) {
  per_class<-trees_per_round%/%n_class
  result<-(tree_idx-1)*trees_per_round+(pl-1)*per_class
  return(result)
}

##########################################################################################
# BOOSTER N CLASS
##########################################################################################
# Number of classes with their own trees (1 for regression and binary models)
booster_n_class<-function(explainer) {
  multiclass<-inherits(explainer,"ClassifierExplainer")&&length(explainer$labels)>2
  result<-if(multiclass) length(explainer$labels) else 1
  return(result)
}

##########################################################################################
# TREE LEAF LABEL
##########################################################################################
tree_leaf_label<-function(value) {
  result<-as.character(signif(value,4))
  return(result)
}

##########################################################################################
# XGBOOST TREE TABLE
##########################################################################################
xgboost_tree_table<-function(explainer,tree_idx,pos_label=NULL) {
  model<-explainer$model
  if(is.null(explainer$cache[["xgb_dt"]]))
    assign("xgb_dt",as.data.frame(xgboost::xgb.model.dt.tree(model=model)),envir=explainer$cache)
  dt<-explainer$cache[["xgb_dt"]]
  n_class<-booster_n_class(explainer)
  pl<-if(n_class>1) resolve_pos_label(explainer,pos_label) else 1
  trees_per_round<-length(unique(dt$Tree))%/%n_trees(model)
  td<-dt[dt$Tree==booster_tree_id(tree_idx,pl,n_class,trees_per_round),,drop=FALSE]
  leaf<-td$Feature=="Leaf"
  # for a leaf row, xgb.model.dt.tree() keeps the leaf value in `Gain`
  result<-data.frame(id=td$ID,feature=ifelse(leaf,NA_character_,td$Feature),
                     split=ifelse(leaf,NA_character_,as.character(signif(td$Split,6))),op="<",
                     yes=td$Yes,no=td$No,missing=td$Missing,leaf=leaf,
                     value=ifelse(leaf,td$Gain,NA_real_),
                     label=ifelse(leaf,tree_leaf_label(td$Gain),NA_character_),
                     stringsAsFactors=FALSE)
  return(result)
}

##########################################################################################
# LIGHTGBM TREE TABLE
##########################################################################################
lightgbm_tree_table<-function(explainer,tree_idx,pos_label=NULL) {
  model<-explainer$model
  if(is.null(explainer$cache[["lgb_dt"]]))
    assign("lgb_dt",as.data.frame(lightgbm::lgb.model.dt.tree(model)),envir=explainer$cache)
  dt<-explainer$cache[["lgb_dt"]]
  n_class<-booster_n_class(explainer)
  pl<-if(n_class>1) resolve_pos_label(explainer,pos_label) else 1
  td<-dt[dt$tree_index==booster_tree_id(tree_idx,pl,n_class,n_class),,drop=FALSE]
  leaf<-!is.na(td$leaf_index)
  id<-ifelse(leaf,paste0("L",td$leaf_index),paste0("S",td$split_index))
  parent<-ifelse(leaf,paste0("S",td$leaf_parent),paste0("S",td$node_parent))
  # the table lists the nodes depth first, left child before right child
  yes<-no<-rep(NA_character_,nrow(td))
  for(i in which(!leaf)) {
    children<-id[parent==id[i]]
    yes[i]<-children[1]
    no[i]<-children[2]
  }
  default_left<-as.logical(td$default_left)
  result<-data.frame(id=id,feature=ifelse(leaf,NA_character_,td$split_feature),
                     split=ifelse(leaf,NA_character_,
                                  lightgbm_threshold_text(td$threshold,td$decision_type)),
                     op=ifelse(leaf,NA_character_,as.character(td$decision_type)),yes=yes,no=no,
                     missing=ifelse(!leaf&default_left%in%TRUE,yes,no),leaf=leaf,
                     value=ifelse(leaf,td$leaf_value,NA_real_),
                     label=ifelse(leaf,tree_leaf_label(td$leaf_value),NA_character_),
                     stringsAsFactors=FALSE)
  return(result)
}

##########################################################################################
# LIGHTGBM THRESHOLD TEXT
##########################################################################################
# lightgbm thresholds: numbers for "<=" splits (shown to 6 digits, so the
# 1e-35 of a 0/1 column does not show as 1.00000001800251e-35), category
# lists such as "1||4" for "==" splits
lightgbm_threshold_text<-function(threshold,decision_type) {
  out<-as.character(threshold)
  num<-!is.na(decision_type)&decision_type!="=="
  out[num]<-as.character(signif(as.numeric(threshold[num]),6))
  return(out)
}

##########################################################################################
# RANGER CLASS COLUMN
##########################################################################################
# Column of class `pl` in ranger's probability output (matched by class value)
ranger_class_column<-function(explainer,pl) {
  lv<-as.character(explainer$model$forest$levels%||%explainer$model$forest$class.values)
  k<-match(as.character(explainer$y_values[pl]),lv)
  result<-if(is.na(k)) pl else k
  return(result)
}

##########################################################################################
# RANGER TREE TABLE
##########################################################################################
ranger_tree_table<-function(explainer,tree_idx,pos_label=NULL) {
  ti<-ranger::treeInfo(explainer$model,tree=tree_idx)
  leaf<-ti$terminal
  if(inherits(explainer,"ClassifierExplainer")) {
    pred_cols<-grep("^pred\\.",names(ti),value=TRUE)
    value<-ti[[pred_cols[ranger_class_column(explainer,resolve_pos_label(explainer,pos_label))]]]
  } else {
    value<-ti$prediction
  }
  result<-data.frame(id=as.character(ti$nodeID),feature=ifelse(leaf,NA_character_,ti$splitvarName),
                     split=ifelse(leaf,NA_character_,as.character(signif(ti$splitval,6))),op="<=",
                     yes=as.character(ti$leftChild),no=as.character(ti$rightChild),
                     missing=NA_character_,leaf=leaf,value=ifelse(leaf,value,NA_real_),
                     label=ifelse(leaf,tree_leaf_label(value),NA_character_),stringsAsFactors=FALSE)
  return(result)
}

##########################################################################################
# RANDOMFOREST TREE TABLE
##########################################################################################
randomforest_tree_table<-function(explainer,tree_idx,pos_label=NULL) {
  tr<-randomForest::getTree(explainer$model,tree_idx,labelVar=TRUE)
  leaf<-tr$status==-1
  if(inherits(explainer,"ClassifierExplainer")) {
    # a classification tree votes for one class: 1 for pos_label, else 0
    cls<-as.character(tr$prediction)
    value<-as.numeric(cls==as.character(explainer$y_values[resolve_pos_label(explainer,pos_label)]))
    label<-cls
  } else {
    value<-as.numeric(tr$prediction)
    label<-tree_leaf_label(value)
  }
  result<-data.frame(id=as.character(seq_len(nrow(tr))),
                     feature=ifelse(leaf,NA_character_,as.character(tr$`split var`)),
                     split=ifelse(leaf,NA_character_,as.character(signif(tr$`split point`,6))),
                     op="<=",yes=as.character(tr$`left daughter`),
                     no=as.character(tr$`right daughter`),missing=NA_character_,leaf=leaf,
                     value=ifelse(leaf,value,NA_real_),label=ifelse(leaf,label,NA_character_),
                     stringsAsFactors=FALSE)
  return(result)
}
