# rexplainerdashboard: what remains to be done

Deleted on 2026-11-29 although AGENTS.md says to list such code instead:
the unused helpers `preds_to_margin()`, `noncat_cols()`, `is_cat_col()`,
`hideable()`, `winsorize()`, `round_df_numeric()` and `.safe_names()`.
They are in the backup tarball
`/mnt/WD4/Dropbox/Documents/workspace/code/explainerdashboard-before-2026-11-29.tar.gz`
(on the Linux disk only, not on the Windows PC); restore them if you
want them back. The `winsor` option of
[`plot_y_vs_feature()`](https://sedzinfo.github.io/rexplainerdashboard/reference/plot_y_vs_feature.md)
now does what `winsorize()` did.

README line of links (live app, Help pages) and the R-universe badge:
neither exists yet, though the Help pages are live and R-universe builds
the package. The README title is `# rexplainerdashboard`, without the “:
what it is” that AGENTS.md’s README layout asks for.

`R CMD check --as-cran` (2026-12-22, as the R-CMD-check workflow runs
it): a NOTE, which does not fail the workflow. “CRAN incoming
feasibility”: two README links redirect (sedzinfo/TODO.md). Without
`--as-cran` the check gives Status OK.

PDF manual (2026-12-26): 41 lines outside the examples run past the
right margin, 10 of them by more than an inch, because LaTeX breaks code
only at a space. The worst are `pr` of
[`plot_pr_auc()`](https://sedzinfo.github.io/rexplainerdashboard/reference/plot_pr_auc.md),
`show_metrics` of `ClassifierExplainer`, the details of
[`build_tab()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_tab.md),
`cats` of
[`build_explainer()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_explainer.md),
the tab options of
[`run_app()`](https://sedzinfo.github.io/rexplainerdashboard/reference/run_app.md)
and `roc` of
[`plot_roc_auc()`](https://sedzinfo.github.io/rexplainerdashboard/reference/plot_roc_auc.md).
Fix: put spaces in the code, such as
`list(Sex = c("Sex_female", "Sex_male"))`, and write “the method
`compute_pr_auc_curve()`” for
`ClassifierExplainer$compute_pr_auc_curve()`.

The repository has been public since 2026-12-08, but the README still
says “While the repository is private, this needs a GitHub token”:
remove that paragraph. The README code is still in the old compact style
(`d<-get_titanic_survival()`), not in
[`styler::tidyverse_style()`](https://styler.r-lib.org/reference/tidyverse_style.html).

Due now that the repository is public: the README line of links (Help
pages), installing from R-universe and from the release tarball
(`pak::pak("url::...")`, now that `build-tarball.yml` makes one). Then
deploy the titanic demo next to the golem apps and add it to the CV and
to the list of apps in the profile README (`sedzinfo/README.md`). The
repository’s About box has the site link but, unlike the other packages,
no description and no topics.

DESCRIPTION gives `dimitrios.zacharatos@evalion.gr`; the other packages
give the Hotmail address. The repository, and so the email, has been
public since 2026-12-08, and the site’s TODO page (`docs/TODO.html`, a
copy of this file) has shown it since 2026-12-22: the user decides
whether this is their own repository or Evalion’s (sedzinfo/TODO.md).

The help pages show the code of 48 figures but not the figures: their
examples end with `if (interactive()) fig` (18 function pages and 30 R6
method examples), which pkgdown does not run. Showing them makes the
reference pages heavier (plotly). The user’s call.

The demo of
[`mod_feature_input_ui()`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_feature_input_ui.md)
shows the first passenger in “Load values from observation” but default
values in the inputs until Load is clicked. In the dashboard the values
follow the chosen passenger.

The home pages of the other sites carry JSON-LD
(`pkgdown/templates/content-home.html`, SoftwareSourceCode in rsnp);
this site has none. Add it before going public.

138 functions are internal (`@keywords internal`), 118 exported. Since
2026-12-14 AGENTS.md asks to export every function, so users can run
every documented function once they load the package (its `@noRd`
exception is gone). Most internal ones are in `R/export.R` (22),
`R/explainer_dashboard.R` (15), `R/utils.R` and `R/mod_shared.R` (14
each). Before going public is the cheap moment, as it was for the
rename. `%||%` is better left internal: base R has its own since 4.4,
and exporting it would mask that one.

The license changed from MIT to GPL-3 on 2026-12-22, and the README
acknowledgment now names the code too. The built files show the old ones
until `generate_package.R` runs again: `docs/` (the live site’s license
line and license page, and the home page), the PDF manual and the
tarball. Once that is pushed, `build-tarball.yml` replaces the files of
the `latest` release.

The reference page of the site lists all exported functions in one
alphabetical list: `_pkgdown.yml` has no `reference:` section. Groups
would help: explainers, dashboard, charts, tab modules, modules and demo
data. Exporting the 138 internal functions (above) would double the
list.

No help page has a formula, and AGENTS.md asks for them in `@details`
(rwf has 117 lines of `\eqn{}` and `\deqn{}`). Start with the SHAP
values, the permutation importances, the partial dependence and the
performance metrics.

## Articles

`vignettes/rexplainerdashboard.Rmd` has no `description` in its front
matter (lines 1-8), so the articles index lists it with an empty
description and the page has no search snippet of its own.

`vignettes/rexplainerdashboard.Rmd` line 21: “`Sex_female`, `Sex_male`,
… .” has a stray ” .” after the ellipsis, which the page shows as
“Sex_male, … .”.

## Ideas

Models from tidymodels, caret and mlr3 need a hand-written `predict_fn`
today. Ready-made adapters would widen who can use the package; the
factor-column work of 2026-12-12 was the groundwork.

Dark mode: AGENTS.md gives every app link colors for dark mode, but the
dashboard has no dark mode.
[`bslib::input_dark_mode()`](https://rstudio.github.io/bslib/reference/input_dark_mode.html)
adds the switch. The shared stylesheet (`shared_css()`) suits the
deployed demo, not the package: dashboards that others run on their own
models should not load a stylesheet from your site.
