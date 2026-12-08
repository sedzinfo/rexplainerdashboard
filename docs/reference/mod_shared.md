# Low-level shared Shiny modules

These replace the Python library's `PosLabelSelector`/`IndexSelector`
plus the `Connector` classes: instead of N Dash element ids kept in sync
via a broadcast callback, each composite owns one reactive for
cross-cutting state (index/cutoff/pos_label/highlight) and every module
that needs it receives it as an explicit reactive argument. Modules pass
the positive class on to the explainer's methods; they never change the
explainer, so one explainer can serve several sessions.

## Usage

``` r
mod_pos_label_ui(id, explainer)

mod_pos_label_server(id, explainer)

mod_random_index_ui(id, explainer, label = NULL)

mod_random_index_server(id, explainer)

mod_cutoff_ui(id, value = 0.5)

mod_cutoff_server(id)
```

## Arguments

- id:

  module id

- explainer:

  a ClassifierExplainer or RegressionExplainer

- label:

  label of the index dropdown

- value:

  starting cutoff

## Functions

- `mod_pos_label_ui()`: UI: positive-class dropdown (classifier only)

- `mod_pos_label_server()`: server: returns a reactive positive-class
  label (or NULL for regression)

- `mod_random_index_ui()`: UI: index dropdown + "Random" button, with
  optional filter controls (label multiselect for classifiers, y-range
  for regression)

- `mod_random_index_server()`: server: returns a reactive selected index
  string

- `mod_cutoff_ui()`: UI: cutoff slider (classifier metrics/plots)

- `mod_cutoff_server()`: server: returns a reactive cutoff value
