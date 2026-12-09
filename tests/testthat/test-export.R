test_that("save_dashboard_html writes a static report",{
  skip_if_not_installed("xgboost")
  ex<-xgb_classifier()
  dir<-tempfile("report")
  dir.create(dir)
  on.exit(unlink(dir,recursive=TRUE))
  file<-file.path(dir,"report.html")
  save_dashboard_html(ex,file,title="Titanic report",n_dependence=2,selfcontained=FALSE)
  html<-paste(readLines(file,warn=FALSE),collapse="\n")
  headings<-c("Titanic report","Feature importances","Model performance",
              "SHAP summary and dependence","Individual predictions")
  for (heading in headings) {
    expect_match(html,heading,fixed=TRUE)
  }
  expect_true(dir.exists(file.path(dir,"report_files")))
  expect_equal(length(get_report_rows(ex)),3)
  one<-file.path(dir,"one.html")
  save_dashboard_html(xgb_regression(),one,n_dependence=1)
  expect_false(dir.exists(file.path(dir,"one_files")))
  expect_true(file.size(one)>1e6) # the plotly library is inside the file
})
