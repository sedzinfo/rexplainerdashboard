# Models and explainers shared by the tests, fitted once on first use.
# Tests that need a suggested package call skip_if_not_installed() first.

.fitted<-new.env(parent=emptyenv())

##########################################################################################
# CACHED
##########################################################################################
cached<-function(name,code) {
  if(is.null(.fitted[[name]]))
    assign(name,code,envir=.fitted)
  result<-.fitted[[name]]
  return(result)
}

##########################################################################################
# SURV DATA
##########################################################################################
surv_data<-function() {
  result<-cached("surv",get_titanic_survival())
  return(result)
}
##########################################################################################
# FARE DATA
##########################################################################################
fare_data<-function() {
  result<-cached("fare",get_titanic_fare())
  return(result)
}

##########################################################################################
# XGB CLASSIFIER
##########################################################################################
xgb_classifier<-function() {
  result<-cached("xgb_clf",{
    d<-surv_data()
    model<-xgboost::xgb.train(params=list(objective="binary:logistic",max_depth=3,eta=0.3,
                                          nthread=1),
                              data=xgboost::xgb.DMatrix(as.matrix(d$X_train),label=d$y_train),
                              nrounds=20)
    build_explainer(model,d$X_test,d$y_test,type="classifier",labels=c("Not survived","Survived"),
                    cats=titanic_cats,descriptions=feature_descriptions,target="Survival")
  })
  return(result)
}

##########################################################################################
# RF CLASSIFIER
##########################################################################################
rf_classifier<-function() {
  result<-cached("rf_clf",{
    d<-surv_data()
    model<-run_with_seed(1,randomForest::randomForest(x=d$X_train,y=factor(d$y_train),ntree=30))
    build_explainer(model,d$X_test,d$y_test,type="classifier",labels=c("Not survived","Survived"),
                    cats=titanic_cats)
  })
  return(result)
}

##########################################################################################
# RANGER CLASSIFIER
##########################################################################################
ranger_classifier<-function() {
  result<-cached("ranger_clf",{
    d<-surv_data()
    model<-ranger::ranger(x=d$X_train,y=factor(d$y_train),num.trees=30,probability=TRUE,seed=1,
                          num.threads=1)
    build_explainer(model,d$X_test,d$y_test,type="classifier",cats=titanic_cats)
  })
  return(result)
}

##########################################################################################
# XGB REGRESSION
##########################################################################################
xgb_regression<-function() {
  result<-cached("xgb_reg",{
    d<-fare_data()
    model<-xgboost::xgb.train(params=list(objective="reg:squarederror",max_depth=3,eta=0.3,
                                          nthread=1),
                              data=xgboost::xgb.DMatrix(as.matrix(d$X_train),label=d$y_train),
                              nrounds=30)
    build_explainer(model,d$X_test,d$y_test,type="regression",cats=titanic_cats,
                    descriptions=feature_descriptions,target="Fare",units="$")
  })
  return(result)
}

##########################################################################################
# LM REGRESSION
##########################################################################################
lm_regression<-function() {
  result<-cached("lm_reg",{
    d<-fare_data()
    cols<-c("Age","PassengerClass","Sex_male")
    model<-stats::lm(y~.,data=cbind(d$X_train[cols],y=d$y_train))
    build_explainer(model,d$X_test[cols],d$y_test,type="regression")
  })
  return(result)
}

##########################################################################################
# GLM CLASSIFIER
##########################################################################################
glm_classifier<-function() {
  result<-cached("glm_clf",{
    d<-surv_data()
    cols<-c("Age","PassengerClass","Sex_male","Fare")
    model<-stats::glm(y~.,data=cbind(d$X_train[cols],y=d$y_train),family=stats::binomial)
    build_explainer(model,d$X_test[1:60,cols],d$y_test[1:60],type="classifier")
  })
  return(result)
}

##########################################################################################
# XGB MULTICLASS
##########################################################################################
xgb_multiclass<-function() {
  result<-cached("xgb_multi",{
    d<-get_titanic_embarked()
    model<-xgboost::xgb.train(params=list(objective="multi:softprob",num_class=3,max_depth=3,
                                          nthread=1),
                              data=xgboost::xgb.DMatrix(as.matrix(d$X_train),label=d$y_train),
                              nrounds=10)
    build_explainer(model,d$X_test,d$y_test,type="classifier",
                    labels=c("Queenstown","Southampton","Cherbourg"),cats=c("Sex","Deck"))
  })
  return(result)
}

##########################################################################################
# LGB CLASSIFIER
##########################################################################################
lgb_classifier<-function() {
  result<-cached("lgb_clf",{
    d<-surv_data()
    model<-lightgbm::lgb.train(params=list(objective="binary",num_leaves=8,verbose=-1,
                                           num_threads=1),
                               data=lightgbm::lgb.Dataset(as.matrix(d$X_train),label=d$y_train),
                               nrounds=20)
    build_explainer(model,d$X_test,d$y_test,type="classifier",cats=titanic_cats)
  })
  return(result)
}

##########################################################################################
# MID INDEX
##########################################################################################
# a row whose predicted probability is strictly between 0 and 1
mid_index<-function(explainer) {
  p<-explainer$get_pred_probas()
  result<-explainer$get_index_list()[which(p>0.2&p<0.8)[1]]
  return(result)
}
