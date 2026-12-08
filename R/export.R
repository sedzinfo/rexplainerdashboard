##########################################################################################
# SAVE DASHBOARD HTML
##########################################################################################
#' Save a static HTML report of an explainer
#'
#' The R counterpart of Python's `ExplainerDashboard.to_html()`/`save_html()`:
#' one HTML page with the main views of the dashboard as plotly figures. Zoom
#' and hover work; there is no server, so there are no dropdowns or click links.
#'
#' @param explainer a ClassifierExplainer or RegressionExplainer
#' @param file path of the `.html` file to write
#' @param title page title
#' @param index row names whose contributions are shown; default: the rows
#'   with the lowest, the middle and the highest prediction
#' @param topx number of features in the importance and contribution plots
#' @param n_dependence number of dependence plots (most important features first)
#' @param cutoff probability cutoff of the classifier views
#' @param pos_label class to explain (classifiers); default: the explainer's own
#' @param selfcontained `TRUE`: one file with every script inside (about 4 MB,
#'   mostly plotly.js). `FALSE`: the scripts go to a folder `<file>_files`
#'   next to the file.
#' @return the path of the file, invisibly
#' @export
save_dashboard_html<-function(explainer,file,title="Model Explainer",index=NULL,topx=10,
                              n_dependence=4,cutoff=0.5,pos_label=NULL,selfcontained=TRUE) {
  pl<-pos_label
  is_clf<-inherits(explainer,"ClassifierExplainer")
  sections<-list(report_header(explainer,title,pl))

  importances<-list(explainer$plot_importances("shap",topx=topx,pos_label=pl))
  if(!is.null(explainer$y))
    importances<-c(importances,
                   list(explainer$plot_importances("permutation",topx=topx,pos_label=pl)))
  sections<-c(sections,list(report_section("Feature importances",importances)))

  if(!is.null(explainer$y)) {
    if(is_clf) {
      metrics<-explainer$metrics_descriptions(cutoff=cutoff,pos_label=pl)
      figs<-list(explainer$plot_confusion_matrix(cutoff=cutoff,pos_label=pl),
                 explainer$plot_roc_auc(cutoff=cutoff,pos_label=pl),
                 explainer$plot_pr_auc(cutoff=cutoff,pos_label=pl),
                 explainer$plot_precision(cutoff=cutoff,pos_label=pl),
                 explainer$plot_lift_curve(cutoff=cutoff,pos_label=pl),
                 explainer$plot_classification(cutoff=cutoff,pos_label=pl))
      note<-paste0("Cutoff ",cutoff,".")
    } else {
      metrics<-explainer$metrics_descriptions()
      figs<-list(explainer$plot_predicted_vs_actual(),explainer$plot_residuals(),
                 explainer$plot_residuals(vs_actual=TRUE))
      note<-NULL
    }
    sections<-c(sections,list(report_section("Model performance",figs,table=metrics,note=note)))
  }

  dependence<-list(explainer$plot_shap_summary(topx=topx,pos_label=pl))
  for(col in utils::head(explainer$columns_ranked_by_shap(pl),n_dependence)) {
    color_col<-explainer$top_shap_interactions(col,topx=1,pos_label=pl)
    dependence<-c(dependence,list(explainer$plot_dependence(col,color_col=color_col,pos_label=pl)))
  }
  sections<-c(sections,list(report_section("SHAP summary and dependence",dependence)))

  index<-index%||%report_rows(explainer,pl)
  contributions<-list()
  for(idx in index) {
    contributions<-c(contributions,
                     list(explainer$plot_contributions(index=idx,topx=topx,pos_label=pl) %>%
                       plotly::layout(title=paste("Contributions:",idx))))
  }
  sections<-c(sections,list(report_section("Individual predictions",contributions)))

  page<-htmltools::tagList(htmltools::tags$head(htmltools::tags$title(title),
                                                htmltools::tags$style(report_css())),sections)
  if(selfcontained) {
    write_selfcontained_html(page,file)
  } else {
    htmltools::save_html(page,file,libdir=paste0(sub("[.][^.]*$","",basename(file)),"_files"))
  }
  return(invisible(file))
}

##########################################################################################
# WRITE SELFCONTAINED HTML
##########################################################################################
# Write `page` as one HTML file with every script and stylesheet it depends on
# inside it. (pandoc-based inlining reads the page as Markdown and can break
# the JSON data of the plots.)
write_selfcontained_html<-function(page,file) {
  rendered<-htmltools::renderTags(page)
  inlined<-character(0)
  for(dep in htmltools::resolveDependencies(rendered$dependencies)) {
    dir<-dep$src$file
    if(!is.null(dir)&&!is.null(dep$package))
      dir<-system.file(dir,package=dep$package)
    for(css in dep$stylesheet) {
      inlined<-c(inlined,
                 if(is.null(dir)) {
                   sprintf('<link rel="stylesheet" href="%s/%s">',dep$src$href,css)
                 } else {
                   paste0("<style>",read_text(file.path(dir,css)),"</style>")
                 })
    }
    for(js in dep$script) {
      if(is.list(js))
        js<-js$src
      inlined<-c(inlined,
                 if(is.null(dir)) {
                   sprintf('<script src="%s/%s"></script>',dep$src$href,js)
                 } else {
                   # "</script" would end the script early; "<\/script" means the same
                   paste0("<script>",
                          gsub("</script","<\\/script",read_text(file.path(dir,js)),
                               ignore.case=TRUE),"</script>")
                 })
    }
    if(!is.null(dep$head))
      inlined<-c(inlined,dep$head)
  }
  html<-c("<!DOCTYPE html>","<html>","<head>",'<meta charset="utf-8"/>',inlined,
          as.character(rendered$head),"</head>","<body>",as.character(rendered$html),"</body>",
          "</html>")
  con<-file(file,open="w",encoding="UTF-8")
  on.exit(close(con))
  writeLines(html,con)
  return(invisible(NULL))
}

##########################################################################################
# READ TEXT
##########################################################################################
read_text<-function(path) {
  result<-paste(readLines(path,warn=FALSE,encoding="UTF-8"),collapse="\n")
  return(result)
}

##########################################################################################
# REPORT ROWS
##########################################################################################
# rows shown in the report: lowest, middle and highest prediction
report_rows<-function(explainer,pos_label=NULL) {
  is_clf<-inherits(explainer,"ClassifierExplainer")
  p<-if(is_clf) explainer$pred_probas(pos_label) else explainer$preds
  ord<-order(p)
  result<-explainer$get_index_list()[unique(ord[c(1,ceiling(length(ord)/2),length(ord))])]
  return(result)
}

##########################################################################################
# REPORT HEADER
##########################################################################################
report_header<-function(explainer,title,pos_label=NULL) {
  facts<-c(Model=paste(class(explainer$model),collapse="/"),Rows=nrow(explainer$X),
           Features=paste0(explainer$n_features," (",ncol(explainer$X)," encoded columns)"),
           SHAP=paste0(explainer$shap_method,", ",explainer$model_output," scale"),
           Outcome=explainer$target)
  if(inherits(explainer,"ClassifierExplainer")) {
    facts["Classes"]<-paste(explainer$labels,collapse=", ")
    facts["Positive class"]<-explainer$labels[resolve_pos_label(explainer,pos_label)]
  }
  spans<-lapply(names(facts),function(n) htmltools::tags$span(htmltools::tags$b(n),facts[[n]]))
  result<-htmltools::tagList(htmltools::tags$h1(title),htmltools::tags$p(class="facts",spans))
  return(result)
}

##########################################################################################
# REPORT SECTION
##########################################################################################
report_section<-function(heading,figures,table=NULL,note=NULL) {
  widgets<-lapply(figures,function(f) htmltools::tags$div(plotly::plotly_build(f)))
  result<-htmltools::tags$section(htmltools::tags$h2(heading),
                                  if(!is.null(note)) htmltools::tags$p(note),
                                  if(!is.null(table)) html_table(table),
                                  htmltools::tags$div(class="grid",widgets))
  return(result)
}

##########################################################################################
# HTML TABLE
##########################################################################################
# a data.frame as an HTML table
html_table<-function(df) {
  rows<-lapply(seq_len(nrow(df)),
               function(i) htmltools::tags$tr(lapply(df[i,],
                                                     function(v) htmltools::tags$td(format(v)))))
  header<-htmltools::tags$tr(lapply(names(df),htmltools::tags$th))
  result<-htmltools::tags$table(htmltools::tags$thead(header),htmltools::tags$tbody(rows))
  return(result)
}

##########################################################################################
# REPORT CSS
##########################################################################################
report_css<-function() {
  result<-paste("body { font-family: system-ui, sans-serif; margin: 2em; color: #222; }",
                ".facts span { margin-right: 1.5em; } .facts b { margin-right: 0.4em; }",
                ".grid { display: grid; gap: 1em;",
                "  grid-template-columns: repeat(auto-fill, minmax(560px, 1fr)); }",
                "table { border-collapse: collapse; margin: 1em 0; }",
                "td, th { border-bottom: 1px solid #ddd; padding: 4px 10px; text-align: left; }",
                "section { margin-bottom: 2em; }",sep="\n")
  return(result)
}
