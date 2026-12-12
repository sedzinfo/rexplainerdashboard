# Restyling tools

Since 2026-12-12 the code of this package follows `styler::tidyverse_style()`. Restyle the files
you changed in this order, then run `devtools::test()`:

1. `Rscript dev/add_returns.R R/file.R` - an explicit `return()` at the end of every named
   function (in place).
2. `styler::style_file(path = "R/file.R", style = styler::tidyverse_style)` - spacing, line
   breaks and indentation.

## Old compact style

Before 2026-12-12 the code followed the compact style of styling.md (rwf, Illustrations). These
two scripts put code into that style, so running them now undoes the tidyverse style:

- `Rscript dev/compact_style.R out R/file.R` - spacing (`x<-f(a,b=1)`, `if(`), one-statement
  `if` without braces, a `####` banner above each function. Writes to `out/`; checks that the
  code is unchanged.
- `Rscript dev/layout_style.R out R/file.R` - lines of at most 100 characters, continued lines
  under their bracket, `%>%` chains one step to a line. Writes to `out/`; checks that the code
  is unchanged (`|>` written as `%>%` aside).

Lines still over 100 characters (long strings, deep nesting) are reported and fixed by
hand: cut strings at a full stop, name a repeated or nested expression once.
