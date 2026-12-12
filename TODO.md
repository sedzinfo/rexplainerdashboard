# rexplainerdashboard: what remains to be done

- [ ] Deleted on 2026-11-29 although AGENTS.md says to list such code instead:
  the unused helpers `preds_to_margin()`, `noncat_cols()`, `is_cat_col()`,
  `hideable()`, `winsorize()`, `round_df_numeric()` and `.safe_names()`. They are in
  the backup tarball
  `/mnt/WD4/Dropbox/Documents/workspace/code/explainerdashboard-before-2026-11-29.tar.gz`
  (on the Linux disk only, not on the Windows PC); restore them if you want them back.
  The `winsor` option of `plot_y_vs_feature()` now does what `winsorize()` did.
- [ ] README line of links (live app, Help pages) and the R-universe, Workflow
  Status and R-CMD-check badges: none of these exists yet (the repository is
  private, so it has no GitHub Pages site and no R-universe build).
- [ ] No `R-CMD-check.yaml` workflow (Ubuntu and Windows, as the other packages have):
  private repositories use up Actions minutes, so add it, with its badge, when the
  repository goes public (the user's choice, 2026-12-12). `build-tarball.yml` is there.
