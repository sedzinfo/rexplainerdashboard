##########################################################################################
# DIRECTORIES
##########################################################################################
# R CMD check rexplainerdashboard
# R CMD Rd2pdf rexplainerdashboard
# R CMD build rexplainerdashboard --resave-data
# .rs.restartR()
library(devtools)
library(roxygen2)
rm(list = ls())
graphics.off()
cat("\014")
##########################################################################################
# FUNCTIONS PACKAGE
##########################################################################################
directory <- dirname(rstudioapi::getActiveDocumentContext()$path)
setwd(directory)
document()
test()
# an old version still loaded would make the reinstalled one look corrupt
if ("rexplainerdashboard" %in% loadedNamespaces()) {
  unloadNamespace("rexplainerdashboard")
}
if ("rexplainerdashboard" %in% rownames(installed.packages())) {
  remove.packages("rexplainerdashboard")
}
# with the vignette, so that vignette("rexplainerdashboard") works
install(build_vignettes = TRUE)
library(rexplainerdashboard)

pkgdown::build_site(getwd())
system("R CMD Rd2pdf . --force --no-preview --output=rexplainerdashboard.pdf")
if (.Platform$OS.type == "windows") {
  shell.exec("rexplainerdashboard.pdf")
} else {
  system("evince rexplainerdashboard.pdf")
}
system("R CMD build . --resave-data")
##########################################################################################
#
##########################################################################################
library(rexplainerdashboard)
library(xgboost)

d <- get_titanic_survival()
model <- xgb.train(
  params = list(objective = "binary:logistic", max_depth = 3, eta = 0.3),
  data = xgb.DMatrix(as.matrix(d$X_train), label = d$y_train), nrounds = 50
)

explainer <- build_explainer(
  model,
  d$X_test,
  d$y_test,
  type = "classifier",
  labels = c("Not survived", "Survived"),
  cats = c("Sex", "Deck", "Embarked"), # one-hot Sex_*/Deck_*/Embarked_* shown as one feature each
  descriptions = feature_descriptions,
  target = "Survival",
  index_name = "Passenger"
)
explainer$calculate_properties() # compute predictions, SHAP values and importances once, up front

run_app(explainer, title = "Titanic Survival Classifier")
run_app(explainer, simple = TRUE) # the main views on one page
