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

README line of links (live app, Help pages) and the R-universe, Workflow
Status and R-CMD-check badges: none of these exists yet (the repository
is private, so it has no GitHub Pages site and no R-universe build).

`R CMD check --as-cran` (2026-12-12, commit 7ee0447): 1 NOTE, “Rd line
widths”: 21 help pages have example lines wider than 100 characters
(styler does not break long lines), for example
[`build_report_header()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_report_header.md)
and
[`build_report_importances()`](https://sedzinfo.github.io/rexplainerdashboard/reference/build_report_importances.md).
Break those lines in the roxygen examples. Without `--as-cran` the check
gives Status OK.

Before going public: README says “While the repository is private, this
needs a GitHub token”: remove that paragraph. The README code is still
in the old compact style (`d<-get_titanic_survival()`), not in
[`styler::tidyverse_style()`](https://styler.r-lib.org/reference/tidyverse_style.html).

After going public: the README line of links (Help pages), installing
from R-universe and from the release tarball (`pak::pak("url::...")`,
now that `build-tarball.yml` makes one), GitHub Pages for `docs/`, and
the R-universe registry entry.

DESCRIPTION gives `dimitrios.zacharatos@evalion.gr`; the other packages
give the yahoo.com address. The email becomes public with the
repository: the user decides.

No `R-CMD-check.yaml` workflow (Ubuntu and Windows, as the other
packages have): private repositories use up Actions minutes, so add it,
with its badge, when the repository goes public (the user’s choice,
2026-12-12). `build-tarball.yml` is there.

The help pages show the code of 48 figures but not the figures: their
examples end with `if (interactive()) fig` (18 function pages and 30 R6
method examples), which pkgdown does not run. Showing them makes the
reference pages heavier (plotly). The user’s call.

The demo of
[`mod_feature_input_ui()`](https://sedzinfo.github.io/rexplainerdashboard/reference/mod_feature_input_ui.md)
shows the first passenger in “Load values from observation” but default
values in the inputs until Load is clicked. In the dashboard the values
follow the chosen passenger.

`docs/` was built at 16:18 on 2026-12-12, before the restyle, 0.2.0, the
factor-column work and the new tagline, preview card, navbar and footer:
rebuild it (`generate_package.R`).

The home pages of the other sites carry JSON-LD
(`pkgdown/templates/content-home.html`, SoftwareSourceCode in rsnp);
this site has none. Add it before going public.
