# Demo: titanic survival classifier dashboard
#
# Run with:
#   shiny::runApp(system.file("examples", "classifier", package = "rexplainerdashboard"))
# or, from the package folder while developing:
#   devtools::load_all(); shiny::runApp("inst/examples/classifier")
library(rexplainerdashboard)
library(xgboost)

d<-titanic_survive()
model<-xgb.train(params=list(objective="binary:logistic",max_depth=3,eta=0.3,eval_metric="logloss"),
                 data=xgb.DMatrix(as.matrix(d$X_train),label=d$y_train),nrounds=50)

explainer<-build_explainer(model,d$X_test,d$y_test,type="classifier",
                           labels=c("Not survived","Survived"),cats=titanic_cats,
                           descriptions=feature_descriptions,target="Survival",
                           index_name="Passenger")
explainer$calculate_properties()

ExplainerDashboard(explainer,title="Titanic Survival Classifier")
