# Restyling tools

The code of this package follows the compact style of styling.md (rwf, Illustrations).
These scripts put new code into that style; run them in this order on the files you
changed, then `devtools::test()`:

1. `Rscript dev/compact_style.R out R/file.R` - spacing (`x<-f(a,b=1)`, `if(`), one-statement
   `if` without braces, a `####` banner above each function. Writes to `out/`; checks
   that the code is unchanged.
2. `Rscript dev/add_returns.R R/file.R` - an explicit `return()` at the end of every named
   function (in place).
3. `Rscript dev/layout_style.R out R/file.R` - lines of at most 100 characters, continued
   lines under their bracket, `%>%` chains one step to a line. Writes to `out/`; checks
   that the code is unchanged (`|>` written as `%>%` aside).

Lines still over 100 characters (long strings, deep nesting) are reported and fixed by
hand: cut strings at a full stop, name a repeated or nested expression once.
