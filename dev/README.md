# Restyling tools

Since 2026-12-12 the code of this package follows `styler::tidyverse_style()`. Restyle the files
you changed in this order, then run `devtools::test()`:

1. `Rscript dev/add_returns.R R/file.R` - an explicit `return()` at the end of every named
   function (in place).
2. `styler::style_file(path = "R/file.R", style = styler::tidyverse_style)` - spacing, line
   breaks and indentation.
