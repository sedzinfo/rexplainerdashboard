# Demo: titanic fare regression dashboard
#
# Run with:
#   shiny::runApp(system.file("examples", "regression", package = "rexplainerdashboard"))
# or, from the package folder while developing:
#   devtools::load_all(); shiny::runApp("inst/examples/regression")
library(rexplainerdashboard)
library(xgboost)

d<-titanic_fare()
model<-xgb.train(params=list(objective="reg:squarederror",max_depth=3,eta=0.3),
                 data=xgb.DMatrix(as.matrix(d$X_train),label=d$y_train),nrounds=50)

explainer<-build_explainer(model,d$X_test,d$y_test,type="regression",cats=titanic_cats,
                           descriptions=feature_descriptions,target="Fare",units="$",
                           index_name="Passenger")
explainer$calculate_properties()

ExplainerDashboard(explainer,title="Titanic Fare Regression")
