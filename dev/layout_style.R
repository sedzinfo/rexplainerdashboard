# Lay out compact R code as styling.md asks: lines of at most 100 characters, continued
# lines under their opening bracket, after an argument on several lines the next starts a
# new line (unless short and last), %>% chains one step to a line indented by two, blocks
# indented by two. The layout must not change the parse tree (checked at the end).
# Usage: Rscript layout_style.R out_dir file.R ...

WIDTH <- 100
SHORT <- 30
st <- new.env()

gap_compact <- c(
  "LEFT_ASSIGN", "RIGHT_ASSIGN", "EQ_ASSIGN", "EQ_SUB", "EQ_FORMALS", "'+'", "'-'", "'*'", "'/'",
  "'^'", "GT", "GE", "LT", "LE", "EQ", "NE", "AND", "AND2", "OR", "OR2", "'!'", "'~'", "':'", "SPECIAL",
  "PIPE", "','", "'?'", "'$'", "'@'", "NS_GET", "NS_GET_INT"
)
binary_ops <- c(
  "LEFT_ASSIGN", "RIGHT_ASSIGN", "EQ_ASSIGN", "'+'", "'-'", "'*'", "'/'", "'^'", "GT", "GE", "LT", "LE",
  "EQ", "NE", "AND", "AND2", "OR", "OR2", "'~'", "':'", "SPECIAL", "PIPE"
)

load_code <- function(lines) {
  pd <- utils::getParseData(parse(text = lines, keep.source = TRUE))
  pd <- pd[order(pd$line1, pd$col1, -pd$line2, -pd$col2, pd$terminal), ]
  st$pd <- pd
  st$lines <- lines
  st$kids <- split(pd$id, factor(pd$parent, levels = unique(pd$parent)))
  st$term <- pd[pd$terminal, ]
  st$comments <- pd[pd$token == "COMMENT", ]
}

node <- function(id) st$pd[st$pd$id == id, ]
kids <- function(id) {
  k <- st$kids[[as.character(id)]]
  if (is.null(k)) {
    return(integer(0))
  }
  k <- k[st$pd$token[match(k, st$pd$id)] != "COMMENT"]
  return(k)
}
tok <- function(id) st$pd$token[match(id, st$pd$id)]

token_text <- function(t) {
  if (t$line1 == t$line2) {
    return(substr(st$lines[t$line1], t$col1, t$col2))
  }
  parts <- c(
    substring(st$lines[t$line1], t$col1),
    if (t$line2 - t$line1 > 1) st$lines[(t$line1 + 1):(t$line2 - 1)], substr(st$lines[t$line2], 1, t$col2)
  )
  return(paste(parts, collapse = "\n"))
}

inside <- function(t, n) {
  after_start <- t$line1 > n$line1 | (t$line1 == n$line1 & t$col1 >= n$col1)
  before_end <- t$line2 < n$line2 | (t$line2 == n$line2 & t$col2 <= n$col2)
  return(after_start & before_end)
}

terms_of <- function(id) {
  n <- node(id)
  t <- st$term
  return(t[inside(t, n), ])
}

gap <- function(a, b) {
  if (a %in% c("ELSE", "IN") || b %in% c("ELSE", "IN")) {
    return(" ")
  }
  if (a == "FOR" && b == "'('") {
    return(" ")
  }
  if (a %in% c("IF", "WHILE") && b == "'('") {
    return("")
  }
  if (b == "'{'") {
    return(if (a == "','") "" else " ")
  }
  if (a == "SPECIAL" || b == "SPECIAL") {
    return("")
  }
  if (a %in% gap_compact || b %in% gap_compact) {
    return(if (a == "LT" && b == "'-'") " " else "")
  }
  if (a == "')'" && b %in% c("SYMBOL", "SYMBOL_FUNCTION_CALL", "NUM_CONST", "STR_CONST", "NULL_CONST", "expr")) {
    return(" ")
  }
  return(" ")
}

# can the node be written on one line? (no braces, comments, multi-line strings or %>% chains)
flatable <- function(id) {
  t <- terms_of(id)
  if (any(t$token %in% c("'{'", "COMMENT"))) {
    return(FALSE)
  }
  if (any(t$line1 != t$line2)) {
    return(FALSE)
  }
  if (any(t$token == "SPECIAL" & t$text == "%>%") || any(t$token == "PIPE")) {
    return(FALSE)
  }
  return(TRUE)
}

wordy <- c(
  "SYMBOL", "SYMBOL_FUNCTION_CALL", "NUM_CONST", "STR_CONST", "NULL_CONST", "FUNCTION", "IF", "FOR",
  "WHILE", "REPEAT", "NEXT", "BREAK", "SYMBOL_PACKAGE", "'!'", "'-'", "'('"
)
flat <- function(id) {
  t <- terms_of(id)
  out <- character(nrow(t))
  for (i in seq_len(nrow(t))) {
    txt <- token_text(t[i, ])
    if (i == 1) {
      out[i] <- txt
    } else if (t$line1[i] == t$line2[i - 1]) {
      # same line: keep the (already compact) spacing of the source
      out[i] <- paste0(substr(st$lines[t$line1[i]], t$col2[i - 1] + 1, t$col1[i] - 1), txt)
    } else {
      sep <- if (t$token[i - 1] %in% c("ELSE", "IN", "REPEAT") || t$token[i] %in% c("ELSE", "IN")) " " else if (t$token[i - 1] == "')'" && t$token[i] %in% wordy) " " else ""
      out[i] <- paste0(sep, txt)
    }
  }
  return(paste(out, collapse = ""))
}

put <- function(x) st$cur <- paste0(st$cur, x)
newline <- function(ind) {
  st$out <- c(st$out, sub("\\s+$", "", st$cur))
  st$cur <- strrep(" ", ind)
}
cur_col <- function() nchar(st$cur)
cur_ind <- function() nchar(st$cur) - nchar(sub("^\\s+", "", st$cur))
fits <- function(w, tail = 0) nchar(st$cur) + w + tail <= WIDTH

# comments inside the node but outside all of its children
loose_comments <- function(id) {
  n <- node(id)
  cm <- st$comments[inside(st$comments, n), ]
  for (k in kids(id)) {
    kn <- node(k)
    cm <- cm[!inside(cm, kn), ]
  }
  return(cm)
}

# arguments of a call: list of child-id vectors, split at the commas between the brackets
call_args <- function(ch, open_at, close_at) {
  inner <- ch[seq_len(length(ch)) > open_at & seq_len(length(ch)) < close_at]
  args <- list()
  cur <- integer(0)
  for (k in inner) {
    if (tok(k) == "','") {
      args[[length(args) + 1]] <- cur
      cur <- integer(0)
    } else {
      cur <- c(cur, k)
    }
  }
  args[[length(args) + 1]] <- cur
  return(args)
}

arg_value <- function(a) a[length(a)]
arg_is_named <- function(a) length(a) >= 2 && tok(a[2]) %in% c("EQ_SUB", "EQ_FORMALS")
arg_flat <- function(a) {
  if (length(a) == 0) {
    return("")
  }
  if (length(a) == 1) {
    return(if (tok(a) == "expr") flat(a) else token_text(node(a)))
  }
  name <- token_text(node(a[1]))
  if (length(a) == 2) {
    return(paste0(name, "="))
  }
  return(paste0(name, "=", if (tok(a[3]) == "expr") flat(a[3]) else token_text(node(a[3]))))
}
arg_flatable <- function(a) {
  v <- a[length(a)]
  if (length(a) == 0) {
    return(TRUE)
  }
  if (tok(v) != "expr") {
    return(TRUE)
  }
  return(flatable(v))
}
arg_has_block_fun <- function(a) {
  if (length(a) == 0) {
    return(FALSE)
  }
  v <- a[length(a)]
  if (tok(v) != "expr") {
    return(FALSE)
  }
  t <- terms_of(v)
  return(any(t$token == "FUNCTION") && any(t$token == "'{'"))
}
# does the argument open a block on its first line (a function with a { body, or a { block)?
arg_opens_block <- function(a) {
  if (length(a) == 0) {
    return(FALSE)
  }
  v <- a[length(a)]
  if (tok(v) != "expr") {
    return(FALSE)
  }
  k <- kids(v)
  if (tok(k[1]) == "'{'") {
    return(TRUE)
  }
  if (tok(k[1]) == "FUNCTION") {
    return(tok(kids(k[length(k)])[1]) == "'{'")
  }
  return(FALSE)
}
ends_with_brace <- function(a) {
  if (length(a) == 0) {
    return(FALSE)
  }
  v <- a[length(a)]
  t <- terms_of(v)
  return(nrow(t) > 0 && t$token[nrow(t)] == "'}'")
}

layout_arg <- function(a, tail) {
  if (length(a) == 0) {
    return(invisible())
  }
  if (arg_is_named(a)) {
    put(paste0(token_text(node(a[1])), "="))
    if (length(a) >= 3) layout_node(a[3], tail)
  } else if (tok(a[1]) == "expr") {
    layout_node(a[1], tail)
  } else {
    put(token_text(node(a[1])))
  }
}

layout_call <- function(id, tail) {
  ch <- kids(id)
  toks <- tok(ch)
  open_at <- which(toks %in% c("'('", "'['", "LBB"))[1]
  close_at <- length(ch)
  if (toks[open_at] == "LBB") close_at <- length(ch) - 1
  head <- paste(vapply(ch[seq_len(open_at - 1)], function(k) if (tok(k) == "expr") flat(k) else token_text(node(k)), ""), collapse = "")
  open <- token_text(node(ch[open_at]))
  close <- paste(vapply(ch[close_at:length(ch)], function(k) token_text(node(k)), ""), collapse = "")
  args <- call_args(ch, open_at, close_at)
  put(paste0(head, open))
  if (length(args) == 1 && length(args[[1]]) == 0) {
    put(close)
    return(invisible())
  }
  cm <- loose_comments(id)
  n_block <- sum(vapply(args, arg_has_block_fun, logical(1)))
  if (nrow(cm) > 0 || n_block >= 2) {
    layout_call_hanging(args, close, tail, cm)
    return(invisible())
  }
  argcol <- cur_col()
  force_nl <- FALSE
  for (i in seq_along(args)) {
    a <- args[[i]]
    last <- i == length(args)
    t <- if (last) nchar(close) + tail else 1
    w <- if (arg_flatable(a)) nchar(arg_flat(a)) else Inf
    if (force_nl && !(last && w <= SHORT && fits(w, t))) newline(argcol)
    force_nl <- FALSE
    if (is.finite(w) && fits(w, t)) {
      put(arg_flat(a))
    } else {
      if (cur_col() > argcol && !(i > 1 && ends_with_brace(args[[i - 1]])) && !arg_opens_block(a)) newline(argcol)
      if (is.finite(w) && fits(w, t)) {
        put(arg_flat(a))
      } else {
        layout_arg(a, t)
        force_nl <- !ends_with_brace(a)
      }
    }
    if (!last) put(",")
  }
  put(close)
}

# one argument to a line, indented by two under the line of the call, comments kept on
# their own lines (R6 classes, lists of methods)
layout_call_hanging <- function(args, close, tail, cm) {
  ind <- cur_ind()
  used <- rep(FALSE, nrow(cm))
  for (i in seq_along(args)) {
    a <- args[[i]]
    last <- i == length(args)
    first_line <- if (length(a) > 0) node(a[1])$line1 else NA
    before <- which(!used & !is.na(first_line) & cm$line1 < first_line)
    short_first <- i == 1 && length(before) == 0 && length(a) == 1 && tok(a) == "expr" &&
      tok(kids(a)[1]) == "STR_CONST" && nchar(arg_flat(a)) <= SHORT
    if (!short_first) {
      for (k in before) {
        newline(ind + 2)
        put(cm$text[k])
        used[k] <- TRUE
      }
      newline(ind + 2)
    }
    w <- if (arg_flatable(a)) nchar(arg_flat(a)) else Inf
    if (is.finite(w) && fits(w, 1)) put(arg_flat(a)) else layout_arg(a, 1)
    if (!last) put(",")
    if (length(a) > 0) {
      end_line <- node(a[length(a)])$line2
      same <- which(!used & cm$line1 == end_line)
      for (k in same) {
        put(paste0(" ", cm$text[k]))
        used[k] <- TRUE
      }
    }
  }
  for (k in which(!used)) {
    newline(ind + 2)
    put(cm$text[k])
  }
  newline(ind)
  put(close)
}

layout_function <- function(id, tail) {
  ch <- kids(id)
  toks <- tok(ch)
  open_at <- which(toks == "'('")[1]
  close_at <- max(which(toks == "')'"))
  body <- ch[length(ch)]
  args <- call_args(ch, open_at, close_at)
  ind <- cur_ind()
  put(token_text(node(ch[1])))
  put("(")
  argcol <- cur_col()
  for (i in seq_along(args)) {
    a <- args[[i]]
    last <- i == length(args)
    piece <- arg_flat(a)
    t <- if (last) 3 else 1
    if (!fits(nchar(piece), t) && cur_col() > argcol) newline(argcol)
    put(piece)
    if (!last) put(",")
  }
  put(")")
  if (tok(body) == "expr" && tok(kids(body)[1]) == "'{'") {
    put(" {")
    layout_block_body(body, ind + 2)
    newline(ind)
    put("}")
  } else {
    put(" ")
    layout_node(body, tail)
  }
}

# the indentation of the line where the most recent unclosed block was opened
cur_ind_of_open <- function() st$open_stack[length(st$open_stack)]

layout_block_body <- function(id, ind) {
  st$open_stack <- c(st$open_stack, ind - 2)
  ch <- kids(id)
  stmts <- ch[tok(ch) == "expr"]
  cm <- loose_comments(id)
  layout_sequence(stmts, cm, ind, node(id)$line1)
  st$open_stack <- st$open_stack[-length(st$open_stack)]
}

# statements and comments of a block (or the file) in their order, blank lines kept
layout_sequence <- function(stmts, cm, ind, prev_line, first_inline = FALSE) {
  items <- data.frame(
    kind = c(rep("stmt", length(stmts)), rep("comment", nrow(cm))),
    id = c(stmts, cm$id), line1 = c(st$pd$line1[match(stmts, st$pd$id)], cm$line1),
    line2 = c(st$pd$line2[match(stmts, st$pd$id)], cm$line2),
    col1 = c(st$pd$col1[match(stmts, st$pd$id)], cm$col1), stringsAsFactors = FALSE
  )
  items <- items[order(items$line1, items$col1), ]
  last_end <- prev_line
  for (i in seq_len(nrow(items))) {
    it <- items[i, ]
    if (it$kind == "comment" && it$line1 == last_end && i > 1) {
      put(paste0(" ", token_text(node(it$id))))
      next
    }
    if (!(first_inline && i == 1)) {
      if (it$line1 - last_end > 1 && i > 1) newline(0)
      newline(ind)
    }
    if (it$kind == "comment") put(token_text(node(it$id))) else layout_node(it$id, 0, stmt = TRUE)
    last_end <- it$line2
  }
}

layout_if <- function(id, tail, stmt) {
  ch <- kids(id)
  toks <- tok(ch)
  ind <- cur_ind()
  cond <- ch[3]
  body <- ch[5]
  put("if(")
  layout_node(cond, 1)
  put(")")
  has_else <- length(ch) >= 7
  body_block <- tok(kids(body)[1]) == "'{'"
  if (body_block) {
    put(" {")
    layout_block_body(body, ind + 2)
    newline(ind)
    put("}")
  } else if (stmt && !has_else) {
    newline(ind + 2)
    layout_node(body, tail, stmt = TRUE)
  } else {
    put(" ")
    layout_node(body, if (has_else) 6 else tail)
  }
  if (has_else) {
    body2 <- ch[7]
    put(" else ")
    if (tok(kids(body2)[1]) == "'{'") {
      put("{")
      layout_block_body(body2, ind + 2)
      newline(ind)
      put("}")
    } else {
      layout_node(body2, tail, stmt = stmt)
    }
  }
}

layout_loop <- function(id, tail) {
  ch <- kids(id)
  ind <- cur_ind()
  body <- ch[length(ch)]
  head <- paste(vapply(ch[-length(ch)], function(k) if (tok(k) %in% c("expr", "forcond")) flat(k) else token_text(node(k)), ""), collapse = "")
  head <- sub("^for\\(", "for(", sub("^while\\(", "while(", head))
  if (tok(ch[1]) == "FOR") head <- paste0("for ", flat(ch[2]))
  if (tok(ch[1]) == "REPEAT") head <- "repeat"
  put(head)
  if (tok(kids(body)[1]) == "'{'") {
    put(" {")
    layout_block_body(body, ind + 2)
    newline(ind)
    put("}")
  } else {
    newline(ind + 2)
    layout_node(body, tail, stmt = TRUE)
  }
}

# the steps of a %>% (or |>) chain, left to right
chain_steps <- function(id) {
  ch <- kids(id)
  if (length(ch) == 3 && ((tok(ch[2]) == "SPECIAL" && token_text(node(ch[2])) == "%>%") || tok(ch[2]) == "PIPE")) {
    return(c(chain_steps(ch[1]), ch[3]))
  }
  return(id)
}

layout_chain <- function(id, tail) {
  steps <- chain_steps(id)
  ind <- cur_ind()
  for (i in seq_along(steps)) {
    last <- i == length(steps)
    if (i > 1) {
      put(" %>%")
      newline(ind + 2)
    }
    s <- steps[i]
    w <- if (flatable(s)) nchar(flat(s)) else Inf
    t <- if (last) tail else 4
    if (is.finite(w) && fits(w, t)) put(flat(s)) else layout_node(s, t)
  }
}

layout_node <- function(id, tail = 0, stmt = FALSE) {
  if (tok(id) != "expr" && tok(id) != "forcond") {
    put(token_text(node(id)))
    return(invisible())
  }
  ch <- kids(id)
  toks <- tok(ch)
  # a statement if (without else) or loop puts its statement on the next line
  next_line <- stmt && ((toks[1] == "IF" && !any(toks == "ELSE")) || toks[1] %in% c("FOR", "WHILE"))
  if (flatable(id) && fits(nchar(flat(id)), tail) && !next_line) {
    put(flat(id))
    return(invisible())
  }
  if (length(ch) == 3 && toks[2] %in% binary_ops && ((toks[2] == "SPECIAL" && token_text(node(ch[2])) == "%>%") || toks[2] == "PIPE")) {
    layout_chain(id, tail)
  } else if (toks[1] == "'{'") {
    put("{")
    ind <- cur_ind()
    layout_block_body(id, ind + 2)
    newline(ind)
    put("}")
  } else if (toks[1] == "IF") {
    layout_if(id, tail, stmt)
  } else if (toks[1] %in% c("FOR", "WHILE", "REPEAT")) {
    layout_loop(id, tail)
  } else if (toks[1] == "FUNCTION") {
    layout_function(id, tail)
  } else if (length(ch) >= 3 && toks[2] %in% c("'('", "'['", "LBB") && toks[1] == "expr") {
    layout_call(id, tail)
  } else if (length(ch) == 3 && toks[2] %in% c("LEFT_ASSIGN", "EQ_ASSIGN")) {
    put(paste0(flat(ch[1]), token_text(node(ch[2]))))
    layout_node(ch[3], tail)
  } else if (length(ch) == 3 && toks[2] %in% binary_ops) {
    start <- cur_col()
    layout_node(ch[1], nchar(token_text(node(ch[2]))))
    put(token_text(node(ch[2])))
    w <- if (flatable(ch[3])) nchar(flat(ch[3])) else Inf
    if (!(is.finite(w) && fits(w, tail))) newline(start)
    layout_node(ch[3], tail)
  } else if (toks[1] == "'('") {
    put("(")
    layout_node(ch[2], tail + 1)
    put(")")
  } else if (length(ch) == 2 && toks[1] %in% c("'-'", "'!'", "'~'", "'+'")) {
    put(token_text(node(ch[1])))
    layout_node(ch[2], tail)
  } else {
    # not handled: the node's own text as it is
    put(token_text(node(id)))
  }
}

layout_file <- function(lines) {
  load_code(lines)
  st$out <- character(0)
  st$cur <- ""
  st$open_stack <- integer(0)
  top <- st$pd[st$pd$parent == 0 & st$pd$token == "expr", ]
  cm <- st$comments[st$comments$parent <= 0, ]
  # comments at top level: not inside any top-level expression
  for (k in seq_len(nrow(top))) cm <- cm[!inside(cm, top[k, ]), ]
  layout_sequence(top$id, cm, 0, 1, first_inline = TRUE)
  st$out <- c(st$out, sub("\\s+$", "", st$cur))
  # leading blank lines of the original
  return(st$out)
}

# a %>% f(b) is f(a,b), as a |> f(b) is parsed
unpipe <- function(e) {
  if (!is.call(e)) {
    return(e)
  }
  for (k in seq_along(e)) {
    if (identical(e[[k]], quote(expr = )) || is.null(e[[k]])) next
    e[[k]] <- unpipe(e[[k]])
  }
  if (identical(e[[1]], as.name("%>%"))) {
    rhs <- e[[3]]
    if (is.call(rhs)) {
      return(as.call(c(list(rhs[[1]], e[[2]]), as.list(rhs)[-1])))
    }
    return(as.call(list(rhs, e[[2]])))
  }
  return(e)
}

same_tree <- function(old, new) {
  a <- lapply(parse(text = old, keep.source = FALSE), unpipe)
  b <- lapply(parse(text = new, keep.source = FALSE), unpipe)
  return(identical(a, b))
}

args <- commandArgs(trailingOnly = TRUE)
out_dir <- args[1]
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
for (f in args[-1]) {
  old <- readLines(f, warn = FALSE)
  new <- layout_file(old)
  ok <- same_tree(old, new)
  writeLines(new, file.path(out_dir, basename(f)))
  long <- sum(nchar(new) > WIDTH & !grepl("^\\s*#", new))
  cat(sprintf(
    "%-28s %s  lines %d -> %d  code lines over %d: %d\n", basename(f), if (ok) "same code" else "CODE DIFFERS",
    length(old), length(new), WIDTH, long
  ))
}
