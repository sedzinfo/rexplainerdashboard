# Restyle R files to the user's compact hand style:
#   - no spaces around <- = operators, none after commas; if( for( while(
#   - "x < -1" keeps its space (else it would become an assignment)
#   - a one-statement if without else: no braces, statement on the next line
#   - a 90-character #### banner with the name in capitals above each top-level function
# Then checks that every file still parses to the same code (if-braces aside).
# Usage: Rscript compact_style.R out_dir file1.R file2.R ...   (writes restyled copies)

args <- commandArgs(trailingOnly = TRUE)
out_dir <- args[1]
files <- args[-1]

compact <- c(
  "LEFT_ASSIGN", "RIGHT_ASSIGN", "EQ_ASSIGN", "EQ_SUB", "EQ_FORMALS", "'+'", "'-'", "'*'", "'/'",
  "'^'", "GT", "GE", "LT", "LE", "EQ", "NE", "AND", "AND2", "OR", "OR2", "'!'", "'~'", "':'", "SPECIAL",
  "PIPE", "','", "'?'", "'$'", "'@'", "NS_GET", "NS_GET_INT"
)

token_text <- function(lines, t) {
  if (t$line1 == t$line2) {
    return(substr(lines[t$line1], t$col1, t$col2))
  }
  parts <- c(
    substring(lines[t$line1], t$col1), if (t$line2 - t$line1 > 1) lines[(t$line1 + 1):(t$line2 - 1)],
    substr(lines[t$line2], 1, t$col2)
  )
  paste(parts, collapse = "\n")
}

new_gap <- function(a, b, gap) {
  if (a == "COMMENT" || b == "COMMENT") {
    return(max(1, gap))
  }
  if (a %in% c("ELSE", "IN") || b %in% c("ELSE", "IN")) {
    return(1)
  }
  if (a == "FOR" && b == "'('") {
    return(1)
  }
  if (a %in% c("IF", "WHILE") && b == "'('") {
    return(0)
  }
  if (b == "'{'") {
    return(if (a == "','") 0 else if (a %in% c("')'", "REPEAT")) 1 else gap)
  }
  if (a %in% compact || b %in% compact) {
    if (a == "LT" && b == "'-'") {
      return(1)
    }
    return(0)
  }
  gap
}

restyle_spacing <- function(lines) {
  pd <- utils::getParseData(parse(text = lines, keep.source = TRUE))
  tk <- pd[pd$terminal, ]
  tk <- tk[order(tk$line1, tk$col1), ]
  out <- character(0)
  prev <- NULL
  for (i in seq_len(nrow(tk))) {
    t <- tk[i, ]
    txt <- token_text(lines, t)
    if (is.null(prev)) {
      out <- c(out, rep("\n", t$line1 - 1), substr(lines[t$line1], 1, t$col1 - 1), txt)
    } else if (t$line1 > prev$line2) {
      out <- c(out, rep("\n", t$line1 - prev$line2), substr(lines[t$line1], 1, t$col1 - 1), txt)
    } else {
      out <- c(out, strrep(" ", new_gap(prev$token, t$token, t$col1 - prev$col2 - 1)), txt)
    }
    prev <- t
  }
  strsplit(paste0(paste(out, collapse = ""), "\n"), "\n", fixed = TRUE)[[1]]
}

# if-statements (no else) directly inside a { block whose body is one statement
unbrace_ifs <- function(lines) {
  pd <- utils::getParseData(parse(text = lines, keep.source = TRUE))
  edits <- list()
  ifs <- pd$parent[pd$token == "IF"]
  for (e in ifs) {
    kids <- pd[pd$parent == e, ]
    kids <- kids[order(kids$line1, kids$col1), ]
    if (any(kids$token == "ELSE")) next
    parent <- pd[pd$id == e, "parent"]
    pkids <- pd[pd$parent == parent, ]
    if (parent != 0 && !any(pkids$token == "'{'")) next # only statements of a block (or top level)
    body <- kids[nrow(kids), ]
    head_end <- kids[kids$token == "')'", ][1, ]
    if_tok <- kids[kids$token == "IF", ]
    indent <- sub("^(\\s*).*$", "\\1", lines[if_tok$line1])
    if (!grepl(paste0("^\\s*if\\("), lines[if_tok$line1])) next # the if starts its line
    bkids <- pd[pd$parent == body$id, ]
    if (any(bkids$token == "'{'")) {
      stmts <- bkids[bkids$token == "expr" | bkids$token == "COMMENT", ]
      if (nrow(stmts) != 1 || stmts$token != "expr") next
      if (stmts$line1 != stmts$line2) next # one-line statement only
      open <- bkids[bkids$token == "'{'", ]
      close <- bkids[bkids$token == "'}'", ]
      if (open$line1 != head_end$line2 || stmts$line1 != open$line1 + 1 || close$line1 != stmts$line1 + 1) next
      if (!grepl("^\\s*\\}\\s*$", lines[close$line1])) next
      if (!grepl("\\)\\s*\\{\\s*$", lines[open$line1])) next
      edits[[length(edits) + 1]] <- list(type = "brace", open = open$line1, close = close$line1)
    } else {
      if (body$line1 != head_end$line2 || body$line1 != body$line2) next # body on the if's line
      line <- lines[body$line1]
      end_col <- body$col2
      if (nchar(sub("\\s+$", "", line)) != end_col) next # nothing after the body on that line
      head_text <- substr(line, 1, head_end$col2)
      body_text <- substring(line, body$col1)
      edits[[length(edits) + 1]] <- list(type = "split", line = body$line1, head = head_text, body = paste0(indent, "  ", body_text))
    }
  }
  # apply from the bottom up so line numbers stay valid
  at <- vapply(edits, function(x) if (x$type == "brace") x$open else x$line, numeric(1))
  for (k in order(-at)) {
    x <- edits[[k]]
    if (x$type == "brace") {
      lines[x$open] <- sub("\\s*\\{\\s*$", "", lines[x$open])
      lines <- lines[-x$close]
    } else {
      lines <- append(lines[-x$line], c(x$head, x$body), after = x$line - 1)
    }
  }
  lines
}

banner_name <- function(name) toupper(gsub("_", " ", gsub("([a-z])([A-Z])", "\\1 \\2", sub("^\\.", "", name))))

add_banners <- function(lines) {
  exprs <- parse(text = lines, keep.source = TRUE)
  refs <- attr(exprs, "srcref")
  starts <- integer(0)
  names <- character(0)
  for (i in seq_along(exprs)) {
    e <- exprs[[i]]
    if (!is.call(e) || !identical(e[[1]], as.name("<-")) || !is.name(e[[2]]) || !is.call(e[[3]])) next
    f <- paste(deparse(e[[3]][[1]]), collapse = "")
    if (!f %in% c("function", "R6::R6Class")) next
    first <- refs[[i]][1]
    while (first > 1 && grepl("^\\s*#", lines[first - 1]) && !grepl("^#{20,}\\s*$", lines[first - 1])) first <- first - 1
    if (first > 1 && grepl("^#{20,}\\s*$", lines[first - 1])) next # already has a banner
    starts <- c(starts, first)
    names <- c(names, as.character(e[[2]]))
  }
  bar <- strrep("#", 90)
  for (k in order(-starts)) {
    lines <- append(lines, c(bar, paste("#", banner_name(names[k])), bar), after = starts[k] - 1)
  }
  lines
}

strip_if_braces <- function(e) {
  if (is.call(e)) {
    if (identical(e[[1]], as.name("if")) && length(e) == 3 && is.call(e[[3]]) &&
      identical(e[[3]][[1]], as.name("{")) && length(e[[3]]) == 2) {
      e[[3]] <- e[[3]][[2]]
    }
    for (k in seq_along(e)) {
      if (identical(e[[k]], quote(expr = ))) next
      if (is.null(e[[k]])) next
      e[[k]] <- strip_if_braces(e[[k]])
    }
  }
  e
}

same_code <- function(old, new) {
  a <- lapply(parse(text = old, keep.source = FALSE), strip_if_braces)
  b <- lapply(parse(text = new, keep.source = FALSE), strip_if_braces)
  identical(a, b)
}

dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
for (f in files) {
  old <- readLines(f, warn = FALSE)
  new <- unbrace_ifs(restyle_spacing(old))
  if (!nzchar(Sys.getenv("NO_BANNERS"))) new <- add_banners(new)
  # trailing blank lines: keep exactly one newline at the end
  while (length(new) > 0 && new[length(new)] == "") new <- new[-length(new)]
  ok <- same_code(old, new)
  out <- file.path(out_dir, basename(f))
  writeLines(new, out)
  cat(sprintf(
    "%-28s %s  lines %d -> %d  longest %d\n", basename(f), if (ok) "same code" else "CODE DIFFERS",
    length(old), length(new), max(nchar(new))
  ))
}
