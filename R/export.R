##########################################################################################
# SAVE DASHBOARD HTML
##########################################################################################
#' @title Save a dashboard as HTML
#' @description Saves the main views of an explainer as plotly figures in one HTML page.
#' @details The R counterpart of `to_html()` and `save_html()` in Python. Zoom and hover work;
#'   without a server there are no dropdowns or click links.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param file path of the `.html` file to write
#' @param title title of the page
#' @param index row names whose contributions are shown; `NULL` for the rows with the lowest, the
#'   middle and the highest prediction
#' @param topx number of features in the importance and contribution plots
#' @param n_dependence number of dependence plots, most important features first
#' @param cutoff probability cutoff of the classifier views
#' @param pos_label class to explain (classifiers); `NULL` for the explainer's own
#' @param selfcontained `TRUE`: one file with every script inside (about 4 MB, mostly plotly.js);
#'   `FALSE`: the scripts go to a folder `<file>_files` next to the file
#' @return the path of the file, invisibly
#' @importFrom htmltools save_html tagList tags
#' @importFrom plotly %>% layout
#' @importFrom utils head
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' file<-tempfile(fileext=".html")
#' save_dashboard_html(explainer=explainer,file=file,title="Titanic survival",selfcontained=FALSE)
#' file.exists(file)
save_dashboard_html<-function(explainer,file,title="Model Explainer",index=NULL,topx=10,
                              n_dependence=4,cutoff=0.5,pos_label=NULL,selfcontained=TRUE) {
  pl<-pos_label
  is_clf<-inherits(explainer,"ClassifierExplainer")
  sections<-list(build_report_header(explainer,title,pl))

  importances<-list(explainer$plot_importances("shap",topx=topx,pos_label=pl))
  if(!is.null(explainer$y))
    importances<-c(importances,
                   list(explainer$plot_importances("permutation",topx=topx,pos_label=pl)))
  sections<-c(sections,list(build_report_section("Feature importances",importances)))

  if(!is.null(explainer$y)) {
    if(is_clf) {
      metrics<-explainer$report_metrics(cutoff=cutoff,pos_label=pl)
      figs<-list(explainer$plot_confusion_matrix(cutoff=cutoff,pos_label=pl),
                 explainer$plot_roc_auc(cutoff=cutoff,pos_label=pl),
                 explainer$plot_pr_auc(cutoff=cutoff,pos_label=pl),
                 explainer$plot_precision(cutoff=cutoff,pos_label=pl),
                 explainer$plot_lift_curve(cutoff=cutoff,pos_label=pl),
                 explainer$plot_classification(cutoff=cutoff,pos_label=pl))
      note<-paste0("Cutoff ",cutoff,".")
    } else {
      metrics<-explainer$report_metrics()
      figs<-list(explainer$plot_predicted_vs_actual(),explainer$plot_residuals(),
                 explainer$plot_residuals(vs_actual=TRUE))
      note<-NULL
    }
    sections<-c(sections,
                list(build_report_section("Model performance",figs,table=metrics,note=note)))
  }

  dependence<-list(explainer$plot_shap_summary(topx=topx,pos_label=pl))
  for (col in utils::head(explainer$get_columns_ranked_by_shap(pl),n_dependence)) {
    color_col<-explainer$get_top_shap_interactions(col,topx=1,pos_label=pl)
    dependence<-c(dependence,list(explainer$plot_dependence(col,color_col=color_col,pos_label=pl)))
  }
  sections<-c(sections,list(build_report_section("SHAP summary and dependence",dependence)))

  index<-index%||%get_report_rows(explainer,pl)
  contributions<-list()
  for (idx in index) {
    contributions<-c(contributions,
                     list(explainer$plot_contributions(index=idx,topx=topx,pos_label=pl) %>%
                       plotly::layout(title=paste("Contributions:",idx))))
  }
  sections<-c(sections,list(build_report_section("Individual predictions",contributions)))

  page<-htmltools::tagList(htmltools::tags$head(htmltools::tags$title(title),
                                                htmltools::tags$style(generate_report_css())),
                           sections)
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
#' @title Write a self-contained HTML file
#' @description Writes a page as one HTML file with every script and stylesheet it needs inside it.
#' @details Inlining with pandoc reads the page as Markdown and can break the JSON data of the
#'   plots, so the dependencies are inlined here.
#' @param page an htmltools tag or tag list
#' @param file path of the file to write
#' @return `NULL`, invisibly
#' @importFrom htmltools renderTags resolveDependencies
#' @keywords internal
#' @examples
#' fig<-plotly::plot_ly(x=1:3,y=c(2,1,3),type="bar")
#' page<-htmltools::tagList(htmltools::tags$h1("A plot"),fig)
#' file<-tempfile(fileext=".html")
#' rexplainerdashboard:::write_selfcontained_html(page=page,file=file)
#' file.exists(file)
write_selfcontained_html<-function(page,file) {
  rendered<-htmltools::renderTags(page)
  inlined<-character(0)
  for (dep in htmltools::resolveDependencies(rendered$dependencies)) {
    dir<-dep$src$file
    if(!is.null(dir)&&!is.null(dep$package))
      dir<-system.file(dir,package=dep$package)
    for (css in dep$stylesheet) {
      inlined<-c(inlined,
                 if(is.null(dir)) {
                   sprintf('<link rel="stylesheet" href="%s/%s">',dep$src$href,css)
                 } else {
                   paste0("<style>",read_text(file.path(dir,css)),"</style>")
                 })
    }
    for (js in dep$script) {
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
#' @title Read a text file
#' @description Reads a text file into one string.
#' @param path path of the file
#' @return character string
#' @keywords internal
#' @examples
#' file<-tempfile()
#' writeLines(text=c("a","b"),con=file)
#' rexplainerdashboard:::read_text(path=file)
read_text<-function(path) {
  result<-paste(readLines(path,warn=FALSE,encoding="UTF-8"),collapse="\n")
  return(result)
}

##########################################################################################
# GET REPORT ROWS
##########################################################################################
#' @title Get the rows of the report
#' @description Gets the rows with the lowest, the middle and the highest prediction, for the
#'   report.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param pos_label class (classifiers)
#' @return row names
#' @keywords internal
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' rexplainerdashboard:::get_report_rows(explainer=explainer)
get_report_rows<-function(explainer,pos_label=NULL) {
  is_clf<-inherits(explainer,"ClassifierExplainer")
  p<-if(is_clf) explainer$get_pred_probas(pos_label) else explainer$preds
  ord<-order(p)
  result<-explainer$get_index_list()[unique(ord[c(1,ceiling(length(ord)/2),length(ord))])]
  return(result)
}

##########################################################################################
# BUILD REPORT HEADER
##########################################################################################
#' @title Build the header of the report
#' @description Builds the title and the key facts of the model for the HTML report.
#' @param explainer a `ClassifierExplainer` or `RegressionExplainer`
#' @param title title of the report
#' @param pos_label class (classifiers)
#' @return an htmltools tag list
#' @importFrom htmltools tagList tags
#' @keywords internal
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' header<-rexplainerdashboard:::build_report_header(explainer=explainer,title="Titanic survival")
build_report_header<-function(explainer,title,pos_label=NULL) {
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
# BUILD REPORT SECTION
##########################################################################################
#' @title Build a section of the report
#' @description Builds a section of the HTML report: a heading, an optional note and table, and a
#'   grid of figures.
#' @param heading heading of the section
#' @param figures list of plotly figures
#' @param table data frame to show above the figures; `NULL` for none
#' @param note text under the heading; `NULL` for none
#' @return an htmltools tag
#' @importFrom htmltools tags
#' @importFrom plotly plotly_build
#' @keywords internal
#' @examples
#' explainer<-build_demo_explainer(type="classifier")
#' figures<-list(explainer$plot_importances(kind="shap"))
#' section<-rexplainerdashboard:::build_report_section(heading="Feature importances",
#'                                                     figures=figures)
build_report_section<-function(heading,figures,table=NULL,note=NULL) {
  widgets<-lapply(figures,function(f) htmltools::tags$div(plotly::plotly_build(f)))
  result<-htmltools::tags$section(htmltools::tags$h2(heading),
                                  if(!is.null(note)) htmltools::tags$p(note),
                                  if(!is.null(table)) generate_html_table(table),
                                  htmltools::tags$div(class="grid",widgets))
  return(result)
}

##########################################################################################
# GENERATE HTML TABLE
##########################################################################################
#' @title Generate an HTML table
#' @description Generates an HTML table from a data frame.
#' @param df data frame
#' @return an htmltools tag
#' @importFrom htmltools tags
#' @keywords internal
#' @examples
#' rexplainerdashboard:::generate_html_table(df=head(mtcars[,1:3],n=3))
generate_html_table<-function(df) {
  rows<-lapply(seq_len(nrow(df)),
               function(i) htmltools::tags$tr(lapply(df[i,],
                                                     function(v) htmltools::tags$td(format(v)))))
  header<-htmltools::tags$tr(lapply(names(df),htmltools::tags$th))
  result<-htmltools::tags$table(htmltools::tags$thead(header),htmltools::tags$tbody(rows))
  return(result)
}

##########################################################################################
# GENERATE REPORT CSS
##########################################################################################
#' @title Generate the report CSS
#' @description Generates the CSS rules of the HTML report.
#' @return character string of CSS rules
#' @keywords internal
#' @examples
#' cat(rexplainerdashboard:::generate_report_css())
generate_report_css<-function() {
  result<-paste("body { font-family: system-ui, sans-serif; margin: 2em; color: #222; }",
                ".facts span { margin-right: 1.5em; } .facts b { margin-right: 0.4em; }",
                ".grid { display: grid; gap: 1em;",
                "  grid-template-columns: repeat(auto-fill, minmax(560px, 1fr)); }",
                "table { border-collapse: collapse; margin: 1em 0; }",
                "td, th { border-bottom: 1px solid #ddd; padding: 4px 10px; text-align: left; }",
                "section { margin-bottom: 2em; }",sep="\n")
  return(result)
}
