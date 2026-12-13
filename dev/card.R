##########################################################################################
# PREVIEW CARD OF THE PKGDOWN SITE
##########################################################################################
# Draws pkgdown/assets/card.png (1200 x 630 px), the picture that LinkedIn, Bluesky, Mastodon,
# Slack and others show when a page of the site is shared (_pkgdown.yml, template: opengraph:).
# It has the layout of the cards of the other sedzinfo sites: the name, the tagline and the
# address on the left, a screenshot on the right. The screenshot is the Dependence tab of the
# classifier demo (inst/examples/classifier), run from the code in this folder and opened in
# headless Chrome.
# Run from the root of the package, after a change to the look of the dashboard:
#   Rscript dev/card.R
# Needs callr, chromote (and Chrome), curl, later, pkgload, magick, ragg and systemfonts.
##########################################################################################
name <- "rexplainerdashboard"
tagline <- "Interactive Model Explanation Dashboards"
url <- "sedzinfo.github.io/rexplainerdashboard"
port <- 8791
shot <- tempfile(fileext = ".png")
##########################################################################################
# WAIT IDLE
##########################################################################################
# runs the event loop of chromote for a while
settle <- function(secs) {
  t0 <- Sys.time()
  while (difftime(Sys.time(), t0, units = "secs") < secs) {
    later::run_now(0.1)
  }
  return(invisible(NULL))
}
# runs JavaScript in the page and returns its value
js_eval <- function(b, expr) {
  result <- b$Runtime$evaluate(expr, returnByValue = TRUE)$result$value
  return(result)
}
# waits until Shiny is done with the open tab (outputs of hidden tabs stay "recalculating")
wait_idle <- function(b, timeout = 60) {
  settle(1.5)
  t0 <- Sys.time()
  quiet <- 0
  while (quiet < 6 && difftime(Sys.time(), t0, units = "secs") < timeout) {
    busy <- js_eval(b, paste0(
      "document.documentElement.classList.contains('shiny-busy')||",
      "document.querySelectorAll('.tab-pane.active .recalculating').length>0"
    ))
    quiet <- if (isFALSE(busy)) quiet + 1 else 0
    settle(0.25)
  }
  return(invisible(quiet >= 6))
}
##########################################################################################
# SCREENSHOT
##########################################################################################
# the classifier demo, from the code in this folder, in a background R process
app <- callr::r_bg(function(root, port) {
  suppressMessages(pkgload::load_all(root, quiet = TRUE))
  app <- source(file.path(root, "inst", "examples", "classifier", "app.R"))$value
  shiny::runApp(app, port = port, launch.browser = FALSE)
}, args = list(root = getwd(), port = port))
address <- paste0("http://127.0.0.1:", port, "/")
t0 <- Sys.time()
up <- FALSE
while (!up && app$is_alive() && difftime(Sys.time(), t0, units = "secs") < 120) {
  up <- tryCatch(
    {
      curl::curl_fetch_memory(address)
      TRUE
    },
    error = function(e) FALSE
  )
  Sys.sleep(0.5)
}
if (!up) {
  stop("the demo did not start on port ", port, call. = FALSE)
}
# 1344 px wide, twice the 672 px of the card, at double density for sharp text
width <- 1344
b <- chromote::ChromoteSession$new(width = width, height = 900)
invisible(b$Emulation$setDeviceMetricsOverride(width = width, height = 900, deviceScaleFactor = 2, mobile = FALSE))
loaded <- b$Page$loadEventFired(wait_ = FALSE)
invisible(b$Page$navigate(address, wait_ = FALSE))
invisible(b$wait_for(loaded))
wait_idle(b)
invisible(js_eval(b, paste0(
  "Array.from(document.querySelectorAll('.navbar .nav-link'))",
  ".find(function(a){return a.innerText.trim()==='Dependence'}).click()"
)))
wait_idle(b)
# the detailed SHAP summary, and Age colored by Sex, as in the README
invisible(js_eval(b, paste0(
  "(function(){var pane=document.querySelector('.tab-pane.active');",
  "function set(suffix,value){var el=Array.from(pane.querySelectorAll('select'))",
  ".find(function(s){return s.id.endsWith(suffix)});el.selectize.setValue(value);}",
  "set('summary_type','detailed');set('-col','Age');set('color_col','Sex');})()"
)))
wait_idle(b)
# no plotly toolbars, and the window ends below the tab
invisible(js_eval(b, paste0(
  "var st=document.createElement('style');",
  "st.innerHTML='.modebar-container{display:none !important}';document.head.appendChild(st)"
)))
bottom <- js_eval(b, "Math.ceil(document.querySelector('.tab-pane.active').getBoundingClientRect().bottom)")
invisible(b$Emulation$setDeviceMetricsOverride(
  width = width, height = bottom + 16, deviceScaleFactor = 2, mobile = FALSE
))
wait_idle(b)
writeBin(jsonlite::base64_dec(b$Page$captureScreenshot(format = "png")$data), shot)
invisible(b$close())
invisible(app$kill())
##########################################################################################
# CARD
##########################################################################################
# the colors of Flatly, the theme of the sites
navy <- "#2C3E50"
teal <- "#18BC9C"
white <- "#ECF0F1"
gray <- "#D6DDE3"
font <- "Segoe UI"
if (!font %in% systemfonts::system_fonts()$family) {
  font <- "sans"
}
# the screenshot, 672 px wide, centered on y = 307 at x = 479, with a soft shadow below
picture <- magick::image_resize(magick::image_read(shot), "672x", filter = "Lanczos")
height <- magick::image_info(picture)$height
top <- round(307.5 - height / 2)
pad <- 60
shadow <- magick::image_blank(672, height, "black")
shadow <- magick::image_border(shadow, "none", paste0(pad, "x", pad))
shadow <- magick::image_blur(shadow, radius = 0, sigma = 16)
shadow <- magick::image_fx(shadow, expression = "a*0.6", channel = "alpha")
card <- magick::image_blank(1200, 630, navy)
card <- magick::image_composite(card, shadow, offset = sprintf("+%d+%d", 479 - pad, top - pad + 12))
# the navbar of the dashboard has the color of the card: a thin lighter frame keeps its edge visible
picture <- magick::image_border(picture, "#4A6178", "1x1")
card <- magick::image_composite(card, picture, offset = sprintf("+%d+%d", 478, top - 1))
# the name shrinks until it fits beside the screenshot; the tagline wraps at 400 px
size <- 46
while (systemfonts::string_width(name, family = font, weight = "bold", size = size, res = 72) > 405) {
  size <- size - 1
}
lines <- character()
for (word in strsplit(tagline, " ")[[1]]) {
  n <- length(lines)
  longer <- if (n == 0) word else paste(lines[n], word)
  if (n > 0 && systemfonts::string_width(longer, family = font, size = 29, res = 72) <= 400) {
    lines[n] <- longer
  } else {
    lines <- c(lines, word)
  }
}
# at 72 dpi a point is a pixel; y is measured from the top, at the baseline of the text
from_top <- function(y) {
  return(grid::unit(630 - y, "points"))
}
file <- file.path("pkgdown", "assets", "card.png")
dir.create(dirname(file), showWarnings = FALSE, recursive = TRUE)
ragg::agg_png(file, width = 1200, height = 630, units = "px", res = 72, background = navy)
grid::grid.newpage()
grid::grid.raster(as.raster(card), interpolate = FALSE)
grid::grid.rect(
  x = grid::unit(49, "points"), y = from_top(65), width = grid::unit(73, "points"),
  height = grid::unit(7, "points"), just = c("left", "top"), gp = grid::gpar(fill = teal, col = NA)
)
grid::grid.text(
  name,
  x = grid::unit(48, "points"), y = from_top(132), just = c("left", "bottom"),
  gp = grid::gpar(fontfamily = font, fontface = "bold", fontsize = size, col = white)
)
for (k in seq_along(lines)) {
  grid::grid.text(
    lines[k],
    x = grid::unit(49, "points"), y = from_top(201 + 42.5 * (k - 1)), just = c("left", "bottom"),
    gp = grid::gpar(fontfamily = font, fontsize = 29, col = gray)
  )
}
grid::grid.text(
  url,
  x = grid::unit(49, "points"), y = from_top(567), just = c("left", "bottom"),
  gp = grid::gpar(fontfamily = font, fontsize = 24, col = teal)
)
invisible(grDevices::dev.off())
cat(file, "written: name", size, "px, screenshot", magick::image_info(picture)$width, "x", height, "px\n")
