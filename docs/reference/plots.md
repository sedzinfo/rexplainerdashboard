# Plotting functions for rexplainerdashboard

Every function here is a pure `data -> plotly figure` transformation
with no reference to an R6 explainer object, mirroring the Python
library's `explainer_plots.py` design (kept deliberately decoupled so
these are reusable/testable outside of Shiny). The explainers'
`plot_*()` methods call them with the right data.
