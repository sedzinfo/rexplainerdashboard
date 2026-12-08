# Classifier performance Shiny modules

Classifier performance Shiny modules

## Usage

``` r
mod_classifier_summary_ui(id)

mod_classifier_summary_server(id, explainer, cutoff, pos_label = NULL)

mod_confusion_matrix_ui(id, explainer = NULL)

mod_confusion_matrix_server(id, explainer, cutoff, pos_label = NULL)

mod_roc_auc_ui(id)

mod_roc_auc_server(id, explainer, cutoff, pos_label = NULL)

mod_pr_auc_ui(id)

mod_pr_auc_server(id, explainer, cutoff, pos_label = NULL)

mod_precision_ui(id)

mod_precision_server(id, explainer, cutoff, pos_label = NULL)

mod_lift_curve_ui(id)

mod_lift_curve_server(id, explainer, cutoff = NULL, pos_label = NULL)

mod_cumulative_precision_ui(id)

mod_cumulative_precision_server(id, explainer, cutoff, pos_label = NULL)

mod_classification_ui(id)

mod_classification_server(id, explainer, cutoff, pos_label = NULL)

mod_classifier_prediction_summary_ui(id)

mod_classifier_prediction_summary_server(
  id,
  explainer,
  index = NULL,
  X_row = NULL,
  pos_label = NULL
)
```

## Arguments

- id:

  module id

- explainer:

  a ClassifierExplainer

- cutoff:

  reactive() of the probability cutoff

- pos_label:

  reactive() of the positive class, or NULL

- index:

  reactive() of a stored index (mutually exclusive with `X_row`)

- X_row:

  reactive() of a 1-row encoded data.frame

## Functions

- `mod_classifier_summary_ui()`: UI: metrics table with cutoff-dependent
  values

- `mod_classifier_summary_server()`: server

- `mod_confusion_matrix_ui()`: UI: confusion matrix + controls (given
  the explainer of a multiclass model, an "All classes" checkbox
  switches to the k x k matrix)

- `mod_confusion_matrix_server()`: server

- `mod_roc_auc_ui()`: UI: ROC AUC curve

- `mod_roc_auc_server()`: server

- `mod_pr_auc_ui()`: UI: Precision-Recall curve

- `mod_pr_auc_server()`: server

- `mod_precision_ui()`: UI: precision (calibration) plot + controls

- `mod_precision_server()`: server

- `mod_lift_curve_ui()`: UI: lift curve

- `mod_lift_curve_server()`: server

- `mod_cumulative_precision_ui()`: UI: cumulative precision plot

- `mod_cumulative_precision_server()`: server

- `mod_classification_ui()`: UI: label-distribution bar chart

- `mod_classification_server()`: server

- `mod_classifier_prediction_summary_ui()`: UI: predicted probability of
  the positive class, large, and a table of all classes

- `mod_classifier_prediction_summary_server()`: server
