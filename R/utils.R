#' @importFrom R6 R6Class
#' @importFrom plotly %>%
#' @importFrom stats predict quantile sd
NULL

##########################################################################################
# %||%
##########################################################################################
# base R has %||% only from R 4.4 on; this package supports R >= 4.1
`%||%`<-function(a,b) {
  result<-if(is.null(a)) b else a
  return(result)
}

##########################################################################################
# NORMALIZE CATS
##########################################################################################
# Normalise the `cats` argument into a named list: group name -> one-hot
# columns present in X. Accepts the forms the Python library accepts: NULL, a
# character vector of prefixes (c("Sex", "Deck"): every column starting with
# "Sex_" becomes the group Sex), or a list of named groups
# (list(Gender = c("Sex_female", "Sex_male"))), unnamed prefixes allowed too.
normalize_cats<-function(cats,X) {
  if(is.null(cats)||length(cats)==0)
    return(list())
  cats<-as.list(cats)
  nms<-names(cats)%||%rep("",length(cats))
  out<-list()
  for(i in seq_along(cats)) {
    if(nzchar(nms[i])) {
      group<-nms[i]
      cols<-as.character(cats[[i]])
    } else {
      group<-as.character(cats[[i]])[1]
      cols<-names(X)[startsWith(names(X),paste0(group,"_"))]
    }
    cols<-cols[cols%in%names(X)]
    if(length(cols)==0) {
      warning("cats: no column of X belongs to group '",group,"'",call.=FALSE)
      next
    }
    out[[group]]<-cols
  }
  return(out)
}

##########################################################################################
# CAT LEVEL COLS
##########################################################################################
# Level label -> one-hot column of one categorical group. The label is the
# column name without its "<group>_" prefix (Sex_male -> male); a column
# without that prefix keeps its full name. merge_categoricals(), the PDP grid
# and the what-if editor all map levels to columns through this function.
cat_level_cols<-function(cats,group) {
  cols<-cats[[group]]
  prefix<-paste0(group,"_")
  lvls<-ifelse(startsWith(cols,prefix),substring(cols,nchar(prefix)+1),cols)
  result<-stats::setNames(cols,lvls)
  return(result)
}

##########################################################################################
# MERGE CATEGORICALS
##########################################################################################
# Merge one-hot encoded columns of X back into one factor column per group of
# `cats`. A row with none of the group's columns set gets NA.
merge_categoricals<-function(X,cats) {
  if(length(cats)==0)
    return(X)
  X_cats<-X
  for(group in names(cats)) {
    lc<-cat_level_cols(cats,group)
    lc<-lc[lc%in%names(X)]
    if(length(lc)==0)
      next
    hot<-as.matrix(X[,lc,drop=FALSE])==1
    hot[is.na(hot)]<-FALSE
    first<-max.col(hot,ties.method="first")
    first[rowSums(hot)==0]<-NA_integer_
    X_cats[[group]]<-factor(names(lc)[first],levels=names(lc))
    X_cats[lc]<-NULL
  }
  return(X_cats)
}

##########################################################################################
# MERGE SHAP COLUMNS
##########################################################################################
# Add up the SHAP columns of each one-hot group into one column per group:
# SHAP values are additive, so a group's value is the sum of its columns.
merge_shap_columns<-function(S,cats) {
  S<-as.data.frame(S)
  for(group in names(cats)) {
    cols<-intersect(cats[[group]],names(S))
    if(length(cols)==0)
      next
    S[[group]]<-rowSums(S[,cols,drop=FALSE])
    S[cols]<-NULL
  }
  return(S)
}

##########################################################################################
# RESOLVE POS LABEL
##########################################################################################
resolve_pos_label<-function(explainer,pos_label) {
  if(is.null(pos_label))
    return(explainer$pos_label)
  if(is.character(pos_label)) {
    idx<-match(pos_label,explainer$labels)
    if(is.na(idx))
      stop("Unknown label: ",pos_label,call.=FALSE)
    return(idx)
  }
  idx<-as.integer(pos_label)
  if(is.na(idx)||idx<1||idx>length(explainer$labels))
    stop("pos_label must be a label or a number from 1 to ",length(explainer$labels),call.=FALSE)
  return(idx)
}

##########################################################################################
# CLASS PROBABILITY
##########################################################################################
# Probability of class `pl` from a prediction: a matrix has one column per
# class; a vector is the probability of the second of two classes.
class_probability<-function(p,pl) {
  if(is.matrix(p))
    return(p[,pl])
  p<-as.numeric(p)
  result<-if(pl==1) 1-p else p
  return(result)
}

##########################################################################################
# WITH SEED
##########################################################################################
# Evaluate `code` with a fixed seed and put the caller's random stream back
# afterwards: reproducible results without changing the user's RNG state.
with_seed<-function(seed,code) {
  if(is.null(seed))
    return(code)
  had_seed<-exists(".Random.seed",envir=globalenv(),inherits=FALSE)
  if(had_seed)
    old_seed<-get(".Random.seed",envir=globalenv(),inherits=FALSE)
  on.exit(if(had_seed) {
    assign(".Random.seed",old_seed,envir=globalenv())
  } else {
    rm(".Random.seed",envir=globalenv())
  })
  set.seed(seed)
  return(code)
}

##########################################################################################
# SPREAD ROWS
##########################################################################################
# Up to n evenly spaced rows of X: a background sample that is the same on
# every run, without drawing from the random stream.
spread_rows<-function(X,n=50) {
  if(is.null(n)||nrow(X)<=n)
    return(X)
  result<-X[unique(round(seq(1,nrow(X),length.out=n))),,drop=FALSE]
  return(result)
}

##########################################################################################
# SPREAD JITTER
##########################################################################################
# Evenly spread offsets in [-width, width] (golden-ratio sequence) for the
# SHAP summary: points keep their place between re-renders.
spread_jitter<-function(n,width=0.35) {
  result<-((seq_len(n)*0.6180339887)%%1-0.5)*2*width
  return(result)
}

##########################################################################################
# FORMAT VALUE
##########################################################################################
# Show a feature value; the na_fill sentinel is shown as "missing".
format_value<-function(v,na_fill=NULL) {
  if(is.numeric(v)) {
    if(!is.null(na_fill)&&!is.na(v)&&v==na_fill)
      return("missing")
    return(as.character(signif(v,6)))
  }
  result<-as.character(v)
  return(result)
}

##########################################################################################
# READ REACTIVE
##########################################################################################
# Value of an optional reactive argument of a module (NULL when not given).
read_reactive<-function(r) {
  result<-if(is.null(r)) NULL else r()
  return(result)
}
