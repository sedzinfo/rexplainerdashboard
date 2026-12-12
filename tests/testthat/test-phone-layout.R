# Long feature names on phones: item 7 of TODO.md ("Phones"). The bar charts wrap their tick
# labels, and the tables may break a long name after each "_".

test_that("long labels break into lines of at most width characters", {
  x <- c(
    "Age", "No_of_siblings_plus_spouses_on_board", "No_of_siblings_plus_spouses_on_board = 1",
    "averylongnamewithoutanybreakpointsatall_x", NA
  )
  w <- wrap_labels(x = x, width = 20)
  expect_identical(w[1], "Age")
  expect_identical(w[2], "No_of_siblings_plus_<br>spouses_on_board")
  expect_identical(w[3], "No_of_siblings_plus_<br>spouses_on_board = 1")
  expect_true(all(nchar(strsplit(w[4], "<br>", fixed = TRUE)[[1]]) <= 20))
  expect_identical(gsub("<br>", "", w[2:4], fixed = TRUE), x[2:4])
  expect_true(is.na(w[5]))
})

test_that("the bar charts wrap long names in the ticks and keep them in the data", {
  ex <- build_demo_explainer(type = "classifier")
  long <- "No_of_siblings_plus_spouses_on_board"
  fig <- plotly::plotly_build(ex$plot_importances(kind = "shap"))$x
  expect_true("No_of_siblings_plus_<br>spouses_on_board" %in% fig$layout$yaxis$ticktext)
  expect_true(long %in% fig$layout$yaxis$tickvals)
  expect_true(long %in% unlist(fig$data[[1]]$customdata))
  idx <- ex$get_index(idx = 1)
  for (orientation in c("horizontal", "vertical")) {
    fig <- plotly::plotly_build(ex$plot_contributions(
      index = idx, topx = NULL,
      orientation = orientation
    ))$x
    axis <- if (orientation == "horizontal") fig$layout$yaxis else fig$layout$xaxis
    labels <- unlist(axis$tickvals)
    shown <- unlist(axis$ticktext)
    i <- grep(long, labels, fixed = TRUE)
    expect_length(i, 1)
    expect_match(shown[i], "<br>", fixed = TRUE)
    expect_identical(gsub("<br>", "", shown, fixed = TRUE), labels)
  }
  fig <- plotly::plotly_build(plot_shap_summary(
    X_cats = ex$X_cats,
    shap_df = ex$get_shap_values_df_cats()
  ))$x
  expect_true("No_of_siblings_plus_<br>spouses_on_board" %in% fig$layout$yaxis$ticktext)
})

test_that("the feature descriptions table lets long names break and escapes the text", {
  ex <- build_demo_explainer(type = "classifier")
  ex$descriptions$Age <- "age in <years> & months"
  shiny::testServer(mod_feature_descriptions_server, args = list(explainer = ex), {
    session$setInputs(sort = "alphabet")
    html <- output$table
    expect_match(html, "No_<wbr>of_<wbr>siblings_<wbr>plus", fixed = TRUE)
    expect_match(html, "age in &lt;years&gt; &amp; months", fixed = TRUE)
  })
})

test_that("the tables of the report let long names break and escape the text", {
  html <- as.character(generate_html_table(df = data.frame(Feature = c("No_of_x", "a<b"), Value = c(1.5, 2))))
  expect_match(html, "No_<wbr>of_<wbr>x", fixed = TRUE)
  expect_match(html, "a&lt;b", fixed = TRUE)
  expect_match(html, "<td>1.5</td>", fixed = TRUE)
})

test_that("other dashboard tables still escape their text", {
  shiny::testServer(function(input, output, session) {
    output$table <- render_table(data.frame(Text = "<b>bold</b>"))
  }, {
    expect_match(output$table, "&lt;b&gt;bold&lt;/b&gt;", fixed = TRUE)
  })
})
