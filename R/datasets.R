#' @title Describe the titanic features
#' @description Describes each feature of the titanic demo data in one sentence.
#' @format named list: feature name -> description
#' @source The Python 'explainerdashboard' library by Oege Dijk (MIT license),
#'   <https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.
#' @export
#' @examples
#' feature_descriptions$Age
#' explainer<-build_demo_explainer(type="classifier")
#' explainer$get_description(col="PassengerClass")
feature_descriptions<-list(Sex="Gender of passenger",Gender="Gender of passenger",
                           Deck="The deck the passenger had their cabin on",
                           PassengerClass="The class of the ticket: 1st, 2nd or 3rd class",
                           Fare="The amount of money people paid for their ticket",
                           Embarked=paste0("the port where the passenger boarded the Titanic. ",
                                           "Either Southampton, Cherbourg or Queenstown"),
                           Age="Age of the passenger",
                           No_of_siblings_plus_spouses_on_board=paste0("The sum of the number of ",
                                                                       "siblings plus the number ",
                                                                       "of spouses on board"),
                           No_of_parents_plus_children_on_board=paste0("The sum of the number of ",
                                                                       "parents plus the number ",
                                                                       "of children on board"))

#' @title Group the one-hot titanic columns
#' @description Lists the one-hot columns of each categorical feature of the titanic demo data.
#' @details Passed as `cats` to [build_explainer()], it shows `Sex_female`, `Sex_male` and
#'   `Sex_nan` as one feature `Sex`.
#' @format named list: feature name -> its one-hot columns
#' @source The Python 'explainerdashboard' library by Oege Dijk (MIT license),
#'   <https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.
#' @export
#' @examples
#' names(titanic_cats)
#' titanic_cats$Sex
titanic_cats<-list(Sex=c("Sex_female","Sex_male","Sex_nan"),
                   Deck=c("Deck_A","Deck_B","Deck_C","Deck_D","Deck_E","Deck_F","Deck_G","Deck_T",
                          "Deck_Unkown"),
                   Embarked=c("Embarked_Cherbourg","Embarked_Queenstown","Embarked_Southampton",
                              "Embarked_Unknown"))

##########################################################################################
# READ TITANIC TRAIN
##########################################################################################
#' @title Read the titanic training rows
#' @description Reads the training rows of the titanic demo data from the package.
#' @return data frame of 691 passengers: name, survival, fare, age, class, family on board and the
#'   one-hot sex, deck and port columns
#' @importFrom utils read.csv
#' @keywords internal
#' @examples
#' d<-rexplainerdashboard:::read_titanic_train()
#' dim(d)
read_titanic_train<-function() {
  result<-utils::read.csv(system.file("extdata","titanic_train.csv",package="rexplainerdashboard"),
                          stringsAsFactors=FALSE,check.names=FALSE)
  return(result)
}

##########################################################################################
# READ TITANIC TEST
##########################################################################################
#' @title Read the titanic test rows
#' @description Reads the test rows of the titanic demo data from the package.
#' @return data frame of 200 passengers with the columns of the training rows
#' @importFrom utils read.csv
#' @keywords internal
#' @examples
#' d<-rexplainerdashboard:::read_titanic_test()
#' dim(d)
read_titanic_test<-function() {
  result<-utils::read.csv(system.file("extdata","titanic_test.csv",package="rexplainerdashboard"),
                          stringsAsFactors=FALSE,check.names=FALSE)
  return(result)
}

##########################################################################################
# SET PASSENGER INDEX
##########################################################################################
#' @title Set the passenger names as row names
#' @description Sets the passenger names as the row names of a data frame, made unique.
#' @param X data frame with one row per passenger
#' @param names passenger names, one per row; a repeated name gets a number
#' @return `X` with the names as row names
#' @keywords internal
#' @examples
#' X<-data.frame(Age=c(22,38,22))
#' rexplainerdashboard:::set_passenger_index(X=X,names=c("Ann","Bob","Ann"))
set_passenger_index<-function(X,names) {
  rownames(X)<-make.unique(names)
  return(X)
}

##########################################################################################
# GET TITANIC SURVIVAL
##########################################################################################
#' @title Get the titanic survival data
#' @description Gets the titanic demo data with survival as a binary outcome.
#' @return list with `X_train`, `y_train`, `X_test` and `y_test`; `y` is 1 for a passenger who
#'   survived and 0 otherwise
#' @source The Python 'explainerdashboard' library by Oege Dijk (MIT license),
#'   <https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.
#' @export
#' @examples
#' d<-get_titanic_survival()
#' dim(d$X_train)
#' table(d$y_train)
get_titanic_survival<-function() {
  d_train<-read_titanic_train()
  d_test<-read_titanic_test()
  X_train<-set_passenger_index(d_train[,!(names(d_train)%in%c("Survival","Name"))],d_train$Name)
  y_train<-d_train$Survival
  X_test<-set_passenger_index(d_test[,!(names(d_test)%in%c("Survival","Name"))],d_test$Name)
  y_test<-d_test$Survival
  result<-list(X_train=X_train,y_train=y_train,X_test=X_test,y_test=y_test)
  return(result)
}

##########################################################################################
# GET TITANIC FARE
##########################################################################################
#' @title Get the titanic fare data
#' @description Gets the titanic demo data with the fare as a numeric outcome.
#' @return list with `X_train`, `y_train`, `X_test` and `y_test`
#' @source The Python 'explainerdashboard' library by Oege Dijk (MIT license),
#'   <https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.
#' @export
#' @examples
#' d<-get_titanic_fare()
#' summary(d$y_train)
get_titanic_fare<-function() {
  d_train<-read_titanic_train()
  d_test<-read_titanic_test()
  X_train<-set_passenger_index(d_train[,!(names(d_train)%in%c("Fare","Name"))],d_train$Name)
  y_train<-d_train$Fare
  X_test<-set_passenger_index(d_test[,!(names(d_test)%in%c("Fare","Name"))],d_test$Name)
  y_test<-d_test$Fare
  result<-list(X_train=X_train,y_train=y_train,X_test=X_test,y_test=y_test)
  return(result)
}

##########################################################################################
# GET TITANIC EMBARKED
##########################################################################################
#' @title Get the titanic port data
#' @description Gets the titanic demo data with the port of embarkation as a multiclass outcome.
#' @return list with `X_train`, `y_train`, `X_test` and `y_test`; `y` is 0 for Queenstown, 1 for
#'   Southampton, 2 for Cherbourg and 3 for unknown
#' @source The Python 'explainerdashboard' library by Oege Dijk (MIT license),
#'   <https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.
#' @export
#' @examples
#' d<-get_titanic_embarked()
#' table(d$y_train)
get_titanic_embarked<-function() {
  d_train<-read_titanic_train()
  d_train<-d_train[d_train$Embarked_Unknown==0,]
  d_test<-read_titanic_test()

  drop_cols<-c("Embarked_Cherbourg","Embarked_Queenstown","Embarked_Southampton","Embarked_Unknown",
               "Name")
  X_train<-set_passenger_index(d_train[,!(names(d_train)%in%drop_cols)],d_train$Name)
  y_train<-ifelse(d_train$Embarked_Queenstown==1,0,
                  ifelse(d_train$Embarked_Southampton==1,1,
                         ifelse(d_train$Embarked_Cherbourg==1,2,3)))
  X_test<-set_passenger_index(d_test[,!(names(d_test)%in%drop_cols)],d_test$Name)
  y_test<-ifelse(d_test$Embarked_Queenstown==1,0,
                 ifelse(d_test$Embarked_Southampton==1,1,ifelse(d_test$Embarked_Cherbourg==1,2,3)))
  result<-list(X_train=X_train,y_train=y_train,X_test=X_test,y_test=y_test)
  return(result)
}

##########################################################################################
# GET TITANIC NAMES
##########################################################################################
#' @title Get the titanic passenger names
#' @description Gets the passenger names of the titanic demo data.
#' @param train_only only the names of the training rows
#' @param test_only only the names of the test rows
#' @return character vector of names, or a list with `train` and `test`
#' @source The Python 'explainerdashboard' library by Oege Dijk (MIT license),
#'   <https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.
#' @export
#' @examples
#' passengers<-get_titanic_names(test_only=TRUE)
#' head(passengers)
get_titanic_names<-function(train_only=FALSE,test_only=FALSE) {
  if(train_only)
    return(read_titanic_train()$Name)
  if(test_only)
    return(read_titanic_test()$Name)
  result<-list(train=read_titanic_train()$Name,test=read_titanic_test()$Name)
  return(result)
}

##########################################################################################
# BUILD DEMO EXPLAINER
##########################################################################################
#' @title Build a demo explainer
#' @description Builds a small explainer of the titanic data for examples and tests.
#' @details The model is fitted on the training rows with six features, and the explainer holds
#'   the first `n` test rows. `Sex_female` and `Sex_male` form one feature `Sex`. The linear
#'   models need no other package; a tree model needs its package.
#' @param type "classifier" (survival) or "regression" (fare)
#' @param model "linear" (`glm()` or `lm()`), "xgboost", "lightgbm", "ranger" or "randomForest"
#' @param n number of test rows in the explainer
#' @return a `ClassifierExplainer` or `RegressionExplainer`
#' @importFrom utils head
#' @export
#' @examples
#' explainer<-build_demo_explainer(type="classifier",model="linear")
#' explainer
#' explainer$get_importances_df(kind="shap")
build_demo_explainer<-function(type=c("classifier","regression"),
                               model=c("linear","xgboost","lightgbm","ranger","randomForest"),
                               n=80) {
  type<-match.arg(type)
  model<-match.arg(model)
  if(!identical(model,"linear")&&!requireNamespace(model,quietly=TRUE))
    stop("model = \"",model,"\" needs the package ",model,call.=FALSE)
  is_clf<-identical(type,"classifier")
  d<-if(is_clf) get_titanic_survival() else get_titanic_fare()
  cols<-c("Age","PassengerClass","No_of_siblings_plus_spouses_on_board","Sex_female","Sex_male",
          if(is_clf) "Fare" else "No_of_parents_plus_children_on_board")
  fit<-fit_demo_model(X=d$X_train[,cols],y=d$y_train,type=type,model=model)
  labels<-if(is_clf) c("Not survived","Survived") else NULL
  result<-build_explainer(model=fit,X=utils::head(d$X_test[,cols],n),y=utils::head(d$y_test,n),
                          type=type,labels=labels,cats=list(Sex=c("Sex_female","Sex_male")),
                          descriptions=feature_descriptions,
                          target=if(is_clf) "Survival" else "Fare",units=if(is_clf) "" else "$",
                          index_name="Passenger")
  return(result)
}

##########################################################################################
# FIT DEMO MODEL
##########################################################################################
#' @title Fit a demo model
#' @description Fits a small model of one of the supported kinds to the titanic training rows.
#' @param X data frame of encoded features
#' @param y outcome: 0 or 1 for a classifier, numbers for regression
#' @param type "classifier" or "regression"
#' @param model "linear", "xgboost", "lightgbm", "ranger" or "randomForest"
#' @return the fitted model
#' @importFrom stats binomial glm lm
#' @keywords internal
#' @examples
#' d<-get_titanic_survival()
#' X<-d$X_train[,c("Age","Fare","Sex_female","Sex_male")]
#' model<-rexplainerdashboard:::fit_demo_model(X=X,y=d$y_train,type="classifier",model="linear")
#' stats::coef(model)
fit_demo_model<-function(X,y,type,model) {
  is_clf<-identical(type,"classifier")
  if(identical(model,"linear")) {
    # Sex_male is left out: with Sex_female and the intercept it would be redundant
    data<-cbind(X[setdiff(names(X),"Sex_male")],y=y)
    if(is_clf)
      return(stats::glm(y~.,data=data,family=stats::binomial()))
    return(stats::lm(y~.,data=data))
  }
  if(identical(model,"xgboost")) {
    params<-list(objective=if(is_clf) "binary:logistic" else "reg:squarederror",max_depth=3,eta=0.3,
                 nthread=1)
    dtrain<-xgboost::xgb.DMatrix(data=as.matrix(X),label=y)
    return(xgboost::xgb.train(params=params,data=dtrain,nrounds=20))
  }
  if(identical(model,"lightgbm")) {
    params<-list(objective=if(is_clf) "binary" else "regression",num_leaves=8,learning_rate=0.3,
                 min_data_in_leaf=10,num_threads=1,verbose=-1)
    dtrain<-lightgbm::lgb.Dataset(data=as.matrix(X),label=y)
    return(lightgbm::lgb.train(params=params,data=dtrain,nrounds=20,verbose=-1))
  }
  if(identical(model,"ranger")) {
    return(ranger::ranger(x=X,y=if(is_clf) factor(y) else y,probability=is_clf,num.trees=20,
                          max.depth=4,seed=1,num.threads=1))
  }
  result<-run_with_seed(seed=1,
                        code=randomForest::randomForest(x=X,y=if(is_clf) factor(y) else y,ntree=20,
                                                        maxnodes=16))
  return(result)
}
