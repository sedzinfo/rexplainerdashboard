# Development tools

## Restyling

Since 2026-12-12 the code of this package follows `styler::tidyverse_style()`. Restyle the files
you changed in this order, then run `devtools::test()`:

1. `Rscript dev/add_returns.R R/file.R` - an explicit `return()` at the end of every named
   function (in place).
2. `styler::style_file(path = "R/file.R", style = styler::tidyverse_style)` - spacing, line
   breaks and indentation.

## Preview card of the site

`Rscript dev/card.R` draws `pkgdown/assets/card.png`, the picture that link previews show for the
pages of the site: the name, the tagline and a screenshot of the Dependence tab of the classifier
demo, in the layout of the cards of the other sedzinfo sites. Run it from the root of the package
after a change to the look of the dashboard. It needs Chrome and the packages listed at its top.
