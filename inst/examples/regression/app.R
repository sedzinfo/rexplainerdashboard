# Demo: titanic fare regression dashboard
#
# Run with:
#   shiny::runApp(appDir=system.file("examples","regression",package="rexplainerdashboard"))
# or, from the package folder while developing:
#   devtools::load_all(); shiny::runApp(appDir="inst/examples/regression")
library(rexplainerdashboard)
library(xgboost)

d<-get_titanic_fare()
model<-xgb.train(params=list(objective="reg:squarederror",max_depth=3,eta=0.3),
                 data=xgb.DMatrix(data=as.matrix(d$X_train),label=d$y_train),nrounds=50)

explainer<-build_explainer(model=model,X=d$X_test,y=d$y_test,type="regression",cats=titanic_cats,
                           descriptions=feature_descriptions,target="Fare",units="$",
                           index_name="Passenger")
explainer$calculate_properties()

run_app(explainer=explainer,title="Titanic Fare Regression")
