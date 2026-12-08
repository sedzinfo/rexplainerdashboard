#' Feature descriptions for the bundled titanic demo data
#' @source The Python 'explainerdashboard' library by Oege Dijk (MIT license),
#'   <https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.
#' @export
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

#' Onehot-encoded categorical groups in the titanic demo data
#' @source The Python 'explainerdashboard' library by Oege Dijk (MIT license),
#'   <https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.
#'
#' Passed as the `cats` argument to [build_explainer()] so that e.g.
#' `Sex_female`/`Sex_male`/`Sex_nan` are treated (and displayed) as one
#' categorical feature `Sex`.
#' @export
titanic_cats<-list(Sex=c("Sex_female","Sex_male","Sex_nan"),
                   Deck=c("Deck_A","Deck_B","Deck_C","Deck_D","Deck_E","Deck_F","Deck_G","Deck_T",
                          "Deck_Unkown"),
                   Embarked=c("Embarked_Cherbourg","Embarked_Queenstown","Embarked_Southampton",
                              "Embarked_Unknown"))

##########################################################################################
# TITANIC TRAIN
##########################################################################################
.titanic_train<-function() {
  result<-utils::read.csv(system.file("extdata","titanic_train.csv",package="rexplainerdashboard"),
                          stringsAsFactors=FALSE,check.names=FALSE)
  return(result)
}

##########################################################################################
# TITANIC TEST
##########################################################################################
.titanic_test<-function() {
  result<-utils::read.csv(system.file("extdata","titanic_test.csv",package="rexplainerdashboard"),
                          stringsAsFactors=FALSE,check.names=FALSE)
  return(result)
}

##########################################################################################
# SET PASSENGER INDEX
##########################################################################################
.set_passenger_index<-function(X,names) {
  rownames(X)<-make.unique(names)
  return(X)
}

##########################################################################################
# TITANIC SURVIVE
##########################################################################################
#' Titanic survival demo data (binary classification)
#' @source The Python 'explainerdashboard' library by Oege Dijk (MIT license),
#'   <https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.
#'
#' @return a list with `X_train`, `y_train`, `X_test`, `y_test`
#' @export
titanic_survive<-function() {
  d_train<-.titanic_train()
  d_test<-.titanic_test()
  X_train<-.set_passenger_index(d_train[,!(names(d_train)%in%c("Survival","Name"))],d_train$Name)
  y_train<-d_train$Survival
  X_test<-.set_passenger_index(d_test[,!(names(d_test)%in%c("Survival","Name"))],d_test$Name)
  y_test<-d_test$Survival
  result<-list(X_train=X_train,y_train=y_train,X_test=X_test,y_test=y_test)
  return(result)
}

##########################################################################################
# TITANIC FARE
##########################################################################################
#' Titanic fare demo data (regression)
#' @source The Python 'explainerdashboard' library by Oege Dijk (MIT license),
#'   <https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.
#'
#' @return a list with `X_train`, `y_train`, `X_test`, `y_test`
#' @export
titanic_fare<-function() {
  d_train<-.titanic_train()
  d_test<-.titanic_test()
  X_train<-.set_passenger_index(d_train[,!(names(d_train)%in%c("Fare","Name"))],d_train$Name)
  y_train<-d_train$Fare
  X_test<-.set_passenger_index(d_test[,!(names(d_test)%in%c("Fare","Name"))],d_test$Name)
  y_test<-d_test$Fare
  result<-list(X_train=X_train,y_train=y_train,X_test=X_test,y_test=y_test)
  return(result)
}

##########################################################################################
# TITANIC EMBARKED
##########################################################################################
#' Titanic embarkation port demo data (multiclass classification)
#' @source The Python 'explainerdashboard' library by Oege Dijk (MIT license),
#'   <https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.
#'
#' @return a list with `X_train`, `y_train`, `X_test`, `y_test`
#' @export
titanic_embarked<-function() {
  d_train<-.titanic_train()
  d_train<-d_train[d_train$Embarked_Unknown==0,]
  d_test<-.titanic_test()

  drop_cols<-c("Embarked_Cherbourg","Embarked_Queenstown","Embarked_Southampton","Embarked_Unknown",
               "Name")
  X_train<-.set_passenger_index(d_train[,!(names(d_train)%in%drop_cols)],d_train$Name)
  y_train<-ifelse(d_train$Embarked_Queenstown==1,0,
                  ifelse(d_train$Embarked_Southampton==1,1,
                         ifelse(d_train$Embarked_Cherbourg==1,2,3)))
  X_test<-.set_passenger_index(d_test[,!(names(d_test)%in%drop_cols)],d_test$Name)
  y_test<-ifelse(d_test$Embarked_Queenstown==1,0,
                 ifelse(d_test$Embarked_Southampton==1,1,ifelse(d_test$Embarked_Cherbourg==1,2,3)))
  result<-list(X_train=X_train,y_train=y_train,X_test=X_test,y_test=y_test)
  return(result)
}

##########################################################################################
# TITANIC NAMES
##########################################################################################
#' Passenger names for the titanic demo data
#' @source The Python 'explainerdashboard' library by Oege Dijk (MIT license),
#'   <https://github.com/oegedijk/explainerdashboard>; see `inst/COPYRIGHTS`.
#' @param train_only return only the training names
#' @param test_only return only the test names
#' @export
titanic_names<-function(train_only=FALSE,test_only=FALSE) {
  if(train_only)
    return(.titanic_train()$Name)
  if(test_only)
    return(.titanic_test()$Name)
  result<-list(train=.titanic_train()$Name,test=.titanic_test()$Name)
  return(result)
}
