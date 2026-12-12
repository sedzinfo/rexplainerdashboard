# Add an explicit return() at the end of every named function (top-level functions and the
# methods of R6 classes), as styling.md asks: `result<-...` then `return(result)`, or
# `return(x)` for a variable returned as it is. Functions that end in stop() are left as they
# are; a value that was invisible stays invisible.
# Usage: Rscript add_returns.R file.R ...   (edits the files in place, prints what it did)

quiet_calls <- c("saveRDS", "writeLines", "cat", "message", "assign", "rm", "close", "invisible_null")

pd_of <- function(lines) {
  pd <- utils::getParseData(parse(text = lines, keep.source = TRUE))
  return(pd[order(pd$line1, pd$col1, -pd$line2, -pd$col2), ])
}

kids_of <- function(pd, id) {
  k <- pd[pd$parent == id & pd$token != "COMMENT", ]
  return(k[order(k$line1, k$col1), ])
}

text_of <- function(lines, n) {
  if (n$line1 == n$line2) {
    return(substr(lines[n$line1], n$col1, n$col2))
  }
  parts <- c(
    substring(lines[n$line1], n$col1), if (n$line2 - n$line1 > 1) lines[(n$line1 + 1):(n$line2 - 1)],
    substr(lines[n$line2], 1, n$col2)
  )
  return(paste(parts, collapse = "\n"))
}

call_name <- function(pd, lines, e) {
  k <- kids_of(pd, e$id)
  if (nrow(k) < 2 || k$token[2] != "'('") {
    return("")
  }
  f <- pd[pd$parent == k$id[1], ]
  return(if (nrow(f) > 0) f$text[nrow(f)] else "")
}

# the named functions: FUNCTION exprs that are the value of `name<-` at top level, or of
# `name=` inside list() given to R6::R6Class()
named_functions <- function(pd, lines) {
  out <- list()
  for (fid in pd$parent[pd$token == "FUNCTION"]) {
    f <- pd[pd$id == fid, ]
    p <- pd[pd$id == f$parent, ]
    if (nrow(p) == 0) next
    pk <- kids_of(pd, p$id)
    if (any(pk$token == "LEFT_ASSIGN") && p$parent == 0) {
      out[[length(out) + 1]] <- list(id = fid, name = pk$text[1])
      next
    }
    # an argument of list(): parent p is the list() call
    if (call_name(pd, lines, p) == "list") {
      gp <- pd[pd$id == p$parent, ]
      if (nrow(gp) > 0 && call_name(pd, lines, gp) == "R6Class") {
        i <- which(pk$id == fid)
        nm <- if (i > 2 && pk$token[i - 1] == "EQ_SUB") pk$text[i - 2] else ""
        out[[length(out) + 1]] <- list(id = fid, name = nm)
      }
    }
  }
  return(out)
}

# edits for the last statement `s` of a block (or the one-line body when block=FALSE)
edits_for <- function(pd, lines, s, fname, block) {
  k <- kids_of(pd, s$id)
  first <- if (nrow(k) > 0) k$token[1] else s$token
  cname <- call_name(pd, lines, s)
  txt <- text_of(lines, s)
  if (cname == "return" || cname == "stop") {
    return(list())
  }
  if (fname == "initialize") {
    return(list(list(at = s, type = "after", text = "return(invisible(self))")))
  }
  if (s$token == "SYMBOL" || (nrow(k) == 1 && k$token[1] == "SYMBOL")) {
    return(list(list(at = s, type = "replace", text = paste0("return(", txt, ")"), block = block)))
  }
  if (cname == "invisible") {
    return(list(list(at = s, type = "replace", text = paste0("return(", txt, ")"), block = block)))
  }
  if (any(k$token %in% c("LEFT_ASSIGN", "EQ_ASSIGN"))) {
    lhs <- text_of(lines, k[1, ])
    return(list(list(at = s, type = "after", text = paste0("return(invisible(", lhs, "))"), block = block)))
  }
  if (first %in% c("FOR", "WHILE", "REPEAT") || (first == "IF" && !any(k$token == "ELSE")) || cname %in% quiet_calls) {
    return(list(list(at = s, type = "after", text = "return(invisible(NULL))", block = block)))
  }
  if (first == "IF" && any(k$token == "ELSE")) {
    # if/else with { } branches: a return at the end of each branch
    bodies <- k[k$token == "expr", ]
    b1 <- bodies[2, ]
    b2 <- bodies[3, ]
    kb1 <- kids_of(pd, b1$id)
    kb2 <- kids_of(pd, b2$id)
    if (nrow(kb1) > 0 && kb1$token[1] == "'{'" && nrow(kb2) > 0 && kb2$token[1] == "'{'") {
      e <- list()
      for (b in list(kb1, kb2)) {
        st <- b[b$token == "expr", ]
        if (nrow(st) > 0) e <- c(e, edits_for(pd, lines, st[nrow(st), ], fname, TRUE))
      }
      return(e)
    }
  }
  return(list(list(at = s, type = "result", text = txt, block = block)))
}

offset_of <- function(lines, line, col) sum(nchar(lines[seq_len(line - 1)]) + 1) + col

apply_edits <- function(lines, edits) {
  code <- paste(lines, collapse = "\n")
  starts <- vapply(edits, function(e) offset_of(lines, e$at$line1, e$at$col1), numeric(1))
  for (i in order(-starts)) {
    e <- edits[[i]]
    a <- offset_of(lines, e$at$line1, e$at$col1)
    b <- offset_of(lines, e$at$line2, e$at$col2)
    old <- substr(code, a, b)
    new <- switch(e$type,
      replace = e$text,
      after = paste0(old, "\n", e$text),
      result = paste0("result<-", old, "\nreturn(result)")
    )
    if (!isTRUE(e$block) && e$type != "replace") new <- paste0("{\n", new, "\n}")
    code <- paste0(substr(code, 1, a - 1), new, substring(code, b + 1))
  }
  return(strsplit(code, "\n", fixed = TRUE)[[1]])
}

for (f in commandArgs(trailingOnly = TRUE)) {
  lines <- readLines(f, warn = FALSE)
  pd <- pd_of(lines)
  edits <- list()
  for (fn in named_functions(pd, lines)) {
    k <- kids_of(pd, fn$id)
    body <- k[nrow(k), ]
    bk <- kids_of(pd, body$id)
    if (nrow(bk) > 0 && bk$token[1] == "'{'") {
      st <- bk[bk$token == "expr", ]
      if (nrow(st) == 0) next
      edits <- c(edits, edits_for(pd, lines, st[nrow(st), ], fn$name, TRUE))
    } else {
      edits <- c(edits, edits_for(pd, lines, body, fn$name, FALSE))
    }
  }
  new <- apply_edits(lines, edits)
  invisible(parse(text = new))
  writeLines(new, f)
  cat(sprintf("%-28s %3d returns added\n", basename(f), length(edits)))
}
