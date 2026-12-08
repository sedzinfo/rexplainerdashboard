# Package index

## All functions

- [`BaseExplainer`](BaseExplainer.md) : BaseExplainer: shared fields and
  methods of the classifier and regression explainers

- [`ClassifierExplainer`](ClassifierExplainer.md) : ClassifierExplainer:
  wraps a fitted classifier for explanation and dashboards

- [`ExplainerDashboard()`](ExplainerDashboard.md) : Build a full
  interactive Shiny dashboard for an explainer

- [`RegressionExplainer`](RegressionExplainer.md) : RegressionExplainer:
  wraps a fitted regression model for explanation and dashboards

- [`build_explainer()`](build_explainer.md) : Build a
  ClassifierExplainer or RegressionExplainer for a fitted model

- [`build_tree_network()`](build_tree_network.md) :

  Full tree structure plus the path one observation takes, as visNetwork
  `nodes`/`edges` data.frames

- [`composite_importances_ui()`](composites.md)
  [`composite_importances_server()`](composites.md)
  [`composite_classifier_stats_ui()`](composites.md)
  [`composite_classifier_stats_server()`](composites.md)
  [`composite_regression_stats_ui()`](composites.md)
  [`composite_regression_stats_server()`](composites.md)
  [`composite_individual_predictions_ui()`](composites.md)
  [`composite_individual_predictions_server()`](composites.md)
  [`composite_whatif_ui()`](composites.md)
  [`composite_whatif_server()`](composites.md)
  [`composite_shap_dependence_ui()`](composites.md)
  [`composite_shap_dependence_server()`](composites.md)
  [`composite_interactions_ui()`](composites.md)
  [`composite_interactions_server()`](composites.md)
  [`composite_decision_trees_ui()`](composites.md)
  [`composite_decision_trees_server()`](composites.md)
  [`composite_simple_ui()`](composites.md)
  [`composite_simple_server()`](composites.md) : Composite (tab-level)
  Shiny modules

- [`compute_shap()`](compute_shap.md) : Compute SHAP values for a fitted
  model, dispatching to the right backend

- [`dashboard_theme()`](dashboard_theme.md) : Look of the dashboard

- [`feature_descriptions`](feature_descriptions.md) : Feature
  descriptions for the bundled titanic demo data

- [`get_decisionpath_df()`](get_decisionpath_df.md) : Decision path: the
  split conditions one observation meets in one tree

- [`get_decisionpath_summary_df()`](get_decisionpath_summary_df.md) :
  Human-readable decision path (one row of text per split)

- [`get_tree_predictions()`](get_tree_predictions.md) : Per-tree
  (forests) or cumulative-after-N-rounds (boosters) predictions for one
  observation: the data of the "individual trees" bar chart

- [`get_tree_table()`](get_tree_table.md) : One tree of the ensemble as
  a table of nodes

- [`mod_classifier_summary_ui()`](mod_classifier.md)
  [`mod_classifier_summary_server()`](mod_classifier.md)
  [`mod_confusion_matrix_ui()`](mod_classifier.md)
  [`mod_confusion_matrix_server()`](mod_classifier.md)
  [`mod_roc_auc_ui()`](mod_classifier.md)
  [`mod_roc_auc_server()`](mod_classifier.md)
  [`mod_pr_auc_ui()`](mod_classifier.md)
  [`mod_pr_auc_server()`](mod_classifier.md)
  [`mod_precision_ui()`](mod_classifier.md)
  [`mod_precision_server()`](mod_classifier.md)
  [`mod_lift_curve_ui()`](mod_classifier.md)
  [`mod_lift_curve_server()`](mod_classifier.md)
  [`mod_cumulative_precision_ui()`](mod_classifier.md)
  [`mod_cumulative_precision_server()`](mod_classifier.md)
  [`mod_classification_ui()`](mod_classifier.md)
  [`mod_classification_server()`](mod_classifier.md)
  [`mod_classifier_prediction_summary_ui()`](mod_classifier.md)
  [`mod_classifier_prediction_summary_server()`](mod_classifier.md) :
  Classifier performance Shiny modules

- [`mod_tree_predictions_ui()`](mod_decisiontree.md)
  [`mod_tree_predictions_server()`](mod_decisiontree.md)
  [`mod_decisionpath_table_ui()`](mod_decisiontree.md)
  [`mod_decisionpath_table_server()`](mod_decisiontree.md)
  [`mod_decisionpath_graph_ui()`](mod_decisiontree.md)
  [`mod_decisionpath_graph_server()`](mod_decisiontree.md) :
  Decision-tree Shiny modules (xgboost, lightgbm, ranger and
  randomForest models)

- [`mod_feature_input_ui()`](mod_feature_input.md)
  [`mod_feature_input_server()`](mod_feature_input.md) : What-if manual
  feature editor module

- [`mod_importances_ui()`](mod_overview.md)
  [`mod_importances_server()`](mod_overview.md)
  [`mod_feature_descriptions_ui()`](mod_overview.md)
  [`mod_feature_descriptions_server()`](mod_overview.md)
  [`mod_pdp_ui()`](mod_overview.md)
  [`mod_pdp_server()`](mod_overview.md) : Overview Shiny modules:
  importances, feature descriptions, partial dependence

- [`mod_regression_summary_ui()`](mod_regression.md)
  [`mod_regression_summary_server()`](mod_regression.md)
  [`mod_predicted_vs_actual_ui()`](mod_regression.md)
  [`mod_predicted_vs_actual_server()`](mod_regression.md)
  [`mod_residuals_ui()`](mod_regression.md)
  [`mod_residuals_server()`](mod_regression.md)
  [`mod_regression_vs_col_ui()`](mod_regression.md)
  [`mod_regression_vs_col_server()`](mod_regression.md)
  [`mod_regression_prediction_summary_ui()`](mod_regression.md)
  [`mod_regression_prediction_summary_server()`](mod_regression.md) :
  Regression performance Shiny modules

- [`mod_shap_summary_ui()`](mod_shap.md)
  [`mod_shap_summary_server()`](mod_shap.md)
  [`mod_shap_dependence_ui()`](mod_shap.md)
  [`mod_shap_dependence_server()`](mod_shap.md)
  [`mod_contributions_graph_ui()`](mod_shap.md)
  [`mod_contributions_graph_server()`](mod_shap.md)
  [`mod_contributions_table_ui()`](mod_shap.md)
  [`mod_contributions_table_server()`](mod_shap.md)
  [`mod_interaction_summary_ui()`](mod_shap.md)
  [`mod_interaction_summary_server()`](mod_shap.md)
  [`mod_interaction_dependence_ui()`](mod_shap.md)
  [`mod_interaction_dependence_server()`](mod_shap.md) : SHAP Shiny
  modules: summary, dependence, contributions

- [`mod_pos_label_ui()`](mod_shared.md)
  [`mod_pos_label_server()`](mod_shared.md)
  [`mod_random_index_ui()`](mod_shared.md)
  [`mod_random_index_server()`](mod_shared.md)
  [`mod_cutoff_ui()`](mod_shared.md)
  [`mod_cutoff_server()`](mod_shared.md) : Low-level shared Shiny
  modules

- [`n_trees()`](n_trees.md) : Number of trees of a forest, or of
  boosting rounds of a booster

- [`plotly_classification_plot()`](plotly_classification_plot.md) :
  Classification bar chart (observed classes below/above the cutoff)

- [`plotly_confusion_matrix()`](plotly_confusion_matrix.md) : Confusion
  matrix heatmap

- [`plotly_contribution_plot()`](plotly_contribution_plot.md) : SHAP
  contribution waterfall plot for one prediction

- [`plotly_cumulative_precision_plot()`](plotly_cumulative_precision_plot.md)
  : Cumulative precision plot (precision as you sample the top-N%
  highest-scored)

- [`plotly_dependence_plot()`](plotly_dependence_plot.md) : SHAP
  dependence plot: one feature's value vs its shap value

- [`plotly_importances_plot()`](plotly_importances_plot.md) : Horizontal
  bar chart of feature importances

- [`plotly_lift_curve()`](plotly_lift_curve.md) : Lift curve (cumulative
  gains)

- [`plotly_pdp()`](plotly_pdp.md) :

  Partial dependence plot (ICE lines + average), from `$pdp_df()`'s
  output

- [`plotly_pr_auc_curve()`](plotly_pr_auc_curve.md) : Precision-Recall
  curve

- [`plotly_precision_plot()`](plotly_precision_plot.md) :
  Predicted-probability calibration plot

- [`plotly_predicted_vs_actual()`](plotly_predicted_vs_actual.md) :
  Predicted vs actual scatter (regression)

- [`plotly_residuals_plot()`](plotly_residuals_plot.md) : Residuals
  scatter (regression)

- [`plotly_roc_auc_curve()`](plotly_roc_auc_curve.md) : ROC curve

- [`plotly_shap_scatter_plot()`](plotly_shap_scatter_plot.md) : Full
  SHAP "summary"/beeswarm plot across all features

- [`plotly_tree_predictions()`](plotly_tree_predictions.md) : Bar chart
  of individual-tree predictions for one observation

- [`plotly_y_vs_feature()`](plotly_y_vs_feature.md) :
  Actual/Predicted/Residuals vs an arbitrary feature

- [`plots`](plots.md) : Plotting functions for rexplainerdashboard

- [`predict_model()`](predict_model.md) : Default prediction function of
  an explainer

- [`save_dashboard_html()`](save_dashboard_html.md) : Save a static HTML
  report of an explainer

- [`titanic_cats`](titanic_cats.md) : Onehot-encoded categorical groups
  in the titanic demo data

- [`titanic_embarked()`](titanic_embarked.md) : Titanic embarkation port
  demo data (multiclass classification)

- [`titanic_fare()`](titanic_fare.md) : Titanic fare demo data
  (regression)

- [`titanic_names()`](titanic_names.md) : Passenger names for the
  titanic demo data

- [`titanic_survive()`](titanic_survive.md) : Titanic survival demo data
  (binary classification)
