# Explaining a model with rexplainerdashboard

This vignette explains one classifier step by step with the explainer’s
methods. Everything shown here is also in the dashboard; the methods are
for when you want the numbers, or a plot in a report. The code of the
plots is shown but not run here, to keep this page small: run it in R to
see them.

## A model and an explainer

The bundled titanic data is one-hot encoded: `Sex_female`, `Sex_male`, …
. `cats` turns each group of columns back into one feature for the
explanation.

[`library`](https://rdrr.io/r/base/library.html)`(`[`rexplainerdashboard`](https://sedzinfo.github.io/rexplainerdashboard/)`)`` `[`library`](https://rdrr.io/r/base/library.html)`(`[`xgboost`](https://github.com/dmlc/xgboost)`)`` `` ``d`` ``<-`` `[`get_titanic_survival`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_titanic_survival.md)`(``)`` ``model`` ``<-`` `[`xgb.train`](https://rdrr.io/pkg/xgboost/man/xgb.train.html)`(`` `` params ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(``objective ``=`` ``"binary:logistic"``, max_depth ``=`` ``3``, eta ``=`` ``0.3``, nthread ``=`` ``1``)``,`` `` data ``=`` `[`xgb.DMatrix`](https://rdrr.io/pkg/xgboost/man/xgb.DMatrix.html)`(``data ``=`` `[`as.matrix`](https://rdrr.io/r/base/matrix.html)`(``d``$``X_train``)``, label ``=`` ``d``$``y_train``)``, nrounds ``=`` ``50`` ``)`` ``explainer`` ``<-`` `[`build_explainer`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md)`(`` `` model ``=`` ``model``, X ``=`` ``d``$``X_test``, y ``=`` ``d``$``y_test``, type ``=`` ``"classifier"``,`` `` labels ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Not survived"``, ``"Survived"``)``, cats ``=`` `[`c`](https://rdrr.io/r/base/c.html)`(``"Sex"``, ``"Deck"``, ``"Embarked"``)``,`` `` descriptions ``=`` ``feature_descriptions``, target ``=`` ``"Survival"``,`` `` index_name ``=`` ``"Passenger"`` ``)`` ``explainer`` ``#> <ClassifierExplainer> n = 200, features = 8, SHAP: xgboost (logodds)`

The SHAP values of an xgboost model are on the log-odds scale; for
probability-scale values build the explainer with `shap = "kernel"`
(slower).

## How good is the model?

`explainer``$``report_metrics``(``cutoff ``=`` ``0.5``)`` ``#> Metric Value Description`` ``#> 1 accuracy 0.820 Fraction of predictions that were correct`` ``#> 2 precision 0.776 Of the predicted positives, the fraction actually positive`` ``#> 3 recall 0.712 Of the actual positives, the fraction correctly predicted`` ``#> 4 f1 0.743 Harmonic mean of precision and recall`` ``#> 5 roc_auc 0.830 Area under the ROC curve`` ``#> 6 pr_auc 0.808 Area under the Precision-Recall curve`` ``#> 7 log_loss 0.470 Negative log-likelihood of the predicted probabilities`` ``explainer``$``compute_confusion_matrix``(``cutoff ``=`` ``0.5``)`` ``#> Actual`` ``#> Predicted Not survived Survived`` ``#> Not survived 112 21`` ``#> Survived 15 52`

`explainer``$``plot_roc_auc``(``cutoff ``=`` ``0.5``)`` ``explainer``$``plot_lift_curve``(``cutoff ``=`` ``0.5``)`

## What drives the predictions?

Mean absolute SHAP value and permutation importance (the drop in ROC AUC
when a feature is shuffled):

`explainer``$``get_importances_df``(``kind ``=`` ``"shap"``, topx ``=`` ``5``)`` ``#> Feature MeanAbsShap`` ``#> 1 Sex 1.1592245`` ``#> 2 Fare 0.5242076`` ``#> 3 PassengerClass 0.4492810`` ``#> 4 Age 0.4340129`` ``#> 5 Deck 0.3171343`` ``explainer``$``get_importances_df``(``kind ``=`` ``"permutation"``, topx ``=`` ``5``)`` ``#> Feature Importance`` ``#> 1 Sex 0.224517312`` ``#> 2 PassengerClass 0.091705318`` ``#> 3 Fare 0.065462194`` ``#> 4 Deck 0.023406321`` ``#> 5 No_of_parents_plus_children_on_board 0.006773811`

`explainer``$``plot_shap_summary``(``topx ``=`` ``8``)`` ``explainer``$``plot_dependence``(``col ``=`` ``"Age"``, color_col ``=`` ``"Sex"``)`` ``explainer``$``plot_interactions``(``col ``=`` ``"Sex"``)`

## One passenger

The contributions start at the average prediction and add up to this
passenger’s prediction (log-odds):

`passenger`` ``<-`` ``"Palsson, Master. Gosta Leonard"`` ``explainer``$``get_prediction_result_df``(``index ``=`` ``passenger``)`` ``#> Label Probability Observed`` ``#> 1 Not survived 0.941 *`` ``#> 2 Survived 0.059`` ``explainer``$``get_contrib_summary_df``(``index ``=`` ``passenger``, topx ``=`` ``5``)`` ``#> Reason Effect`` ``#> 1 Average of population -0.493`` ``#> 2 No_of_siblings_plus_spouses_on_board = 3 -2.517`` ``#> 3 Age = 2 +0.927`` ``#> 4 Sex = male -0.749`` ``#> 5 No_of_parents_plus_children_on_board = 1 +0.547`` ``#> 6 Deck = Unkown -0.250`` ``#> 7 Other features combined (3) -0.243`` ``#> 8 Final prediction -2.777`

The same passenger explained for the other class, without changing the
explainer: every contribution changes sign.

`explainer``$``get_contrib_summary_df``(``index ``=`` ``passenger``, topx ``=`` ``3``, pos_label ``=`` ``"Not survived"``)`` ``#> Reason Effect`` ``#> 1 Average of population 0.493`` ``#> 2 No_of_siblings_plus_spouses_on_board = 3 +2.517`` ``#> 3 Age = 2 -0.927`` ``#> 4 Sex = male +0.749`` ``#> 5 Other features combined (5) -0.053`` ``#> 6 Final prediction 2.777`

## What if?

Change the encoded row and explain it again: here the boy travels first
class. Compare the prediction and the contributions with those above.

`row`` ``<-`` ``explainer``$``get_X_row``(``index ``=`` ``passenger``)`` ``row``$``PassengerClass`` ``<-`` ``1`` ``explainer``$``get_prediction_result_df``(``X_row ``=`` ``row``)`` ``#> Label Probability Observed`` ``#> 1 Not survived 0.937 `` ``#> 2 Survived 0.063`` ``explainer``$``get_contrib_summary_df``(``X_row ``=`` ``row``, topx ``=`` ``3``)`` ``#> Reason Effect`` ``#> 1 Average of population -0.493`` ``#> 2 No_of_siblings_plus_spouses_on_board = 3 -2.488`` ``#> 3 Sex = male -1.110`` ``#> 4 Age = 2 +0.903`` ``#> 5 Other features combined (5) +0.496`` ``#> 6 Final prediction -2.692`

Partial dependence: the average prediction when every passenger gets the
same age.

`pdp`` ``<-`` ``explainer``$``compute_pdp_df``(``col ``=`` ``"Age"``, n_grid_points ``=`` ``6``)`` `[`data.frame`](https://rdrr.io/r/base/data.frame.html)`(``Age ``=`` ``pdp``$``grid``, average ``=`` `[`round`](https://rdrr.io/r/base/Round.html)`(``x ``=`` `[`unname`](https://rdrr.io/r/base/unname.html)`(``pdp``$``pdp``)``, digits ``=`` ``3``)``)`` ``#> Age average`` ``#> 1 0.42 0.448`` ``#> 2 18.00 0.372`` ``#> 3 24.00 0.365`` ``#> 4 32.00 0.416`` ``#> 5 41.00 0.277`` ``#> 6 63.00 0.258`

## Inside the trees

[`get_decisionpath_summary_df`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_decisionpath_summary_df.md)`(``explainer ``=`` ``explainer``, tree_idx ``=`` ``1``, index ``=`` ``passenger``)`` ``#> Step Description`` ``#> 1 1 Sex_female = 0 < 1`` ``#> 2 2 Deck_Unkown = 1 >= 1`` ``#> 3 3 Fare = 21.08 < 52.5542`` ``#> 4 4 Leaf: value added = -0.3191`

## The dashboard and a report

[`run_app`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)`(``explainer ``=`` ``explainer``, title ``=`` ``"Titanic survival"``)`` `[`run_app`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)`(``explainer ``=`` ``explainer``, simple ``=`` ``TRUE``)`` `[`save_dashboard_html`](https://sedzinfo.github.io/rexplainerdashboard/reference/save_dashboard_html.md)`(``explainer ``=`` ``explainer``, file ``=`` ``"titanic-report.html"``)`

The Download menu of the dashboard saves the tabs, with the current
selections, as one HTML file;
[`save_dashboard_html()`](https://sedzinfo.github.io/rexplainerdashboard/reference/save_dashboard_html.md)
writes the same report from R. The options of the tabs go to
[`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)
by name, and `logins` asks for a username and a password first:

[`run_app`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)`(`` `` explainer ``=`` ``explainer``, cutoff ``=`` ``0.4``, hide_features ``=`` ``"Deck"``,`` `` logins ``=`` `[`list`](https://rdrr.io/r/base/list.html)`(`[`c`](https://rdrr.io/r/base/c.html)`(``"ann"``, ``"a-long-password"``)``)`` ``)`

A regression model works the same way, with `type = "regression"`; see
[`get_titanic_fare()`](https://sedzinfo.github.io/rexplainerdashboard/reference/get_titanic_fare.md)
and
`shiny::runApp(system.file("examples", "regression", package = "rexplainerdashboard"))`.
