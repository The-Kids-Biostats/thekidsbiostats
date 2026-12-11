library(testthat)

test_that("thekids_table returns a flextable object", {
  df <- data.frame(A = 1:3, B = letters[1:3])
  tbl <- thekids_table(df)
  expect_s3_class(tbl, "flextable")
})

test_that("thekids_table warns if input is already a flextable", {
  df <- data.frame(A = 1:3, B = letters[1:3])
  ft <- flextable::flextable(df)
  expect_warning(thekids_table(ft), "Object of class 'flextable' detected")
})

test_that("thekids_table coerces gtsummary object to flextable", {
  tbl_sum <- tbl_summary(head(mtcars))
  ft <- thekids_table(tbl_sum)
  expect_s3_class(ft, "flextable")
})

test_that("table_coerce converts gt_tbl object to flextable", {
  skip_if_not_installed("gt")

  gt_tbl <- gt::gt(head(mtcars))
  out <- thekids_table(gt_tbl)
  expect_s3_class(out, "flextable")
})

test_that("thekids_table respects font_family argument via check_font_family", {
  # If check_font_family is exported, test the real function;
  # otherwise, mock check_font_family to verify it is called.

  # Here we test that the default font_family is passed and returned as character
  df <- head(mtcars)
  tbl <- thekids_table(df, font_family = "Arial")
  expect_s3_class(tbl, "flextable")

  # Optionally check that font_family is passed to defaults
  defaults <- flextable::get_flextable_defaults()
  expect_true("font.family" %in% names(defaults))
})

test_that("thekids_table converts knitr_kable HTML table to flextable", {
  # Create a valid kable HTML object
  kbl <- knitr::kable(data.frame(A = 1:3, B = letters[1:3]), format = "html")
  expect_s3_class(kbl, "knitr_kable")

  out <- thekids_table(kbl)
  expect_s3_class(out, "flextable")
})

test_that("thekids_table converts knitr_kable HTML table to flextable when kableExtra is used", {
  skip_if_not_installed("kableExtra")
  # Create a valid kable HTML object
  kbl <- kableExtra::kable_styling(knitr::kable(data.frame(A = 1:3, B = letters[1:3]), format = "html"))
  expect_s3_class(kbl, "knitr_kable")

  out <- thekids_table(kbl)
  expect_s3_class(out, "flextable")
})

test_that("thekids_table returns error if 'html' not specified in kable()", {
  # Create a valid kable HTML object
  kbl <- knitr::kable(data.frame(A = 1:3, B = letters[1:3]))
  expect_s3_class(kbl, "knitr_kable")

  expect_error(thekids_table(kbl), "Please ensure `format='html'` is specified")
})


test_that("thekids_table returns error if non-'html' format specified  in kable()", {
  # Create a valid kable HTML object
  kbl <- knitr::kable(data.frame(A = 1:3, B = letters[1:3]), format = "latex")
  expect_s3_class(kbl, "knitr_kable")

  expect_error(thekids_table(kbl), "Please ensure `format='html'` is specified")
})


test_that("thekids_table applies highlight theme when highlight argument is provided", {
  df <- head(mtcars)
  highlight_rows <- 1:3
  tbl <- thekids_table(df, highlight = highlight_rows)
  expect_s3_class(tbl, "flextable")
  # You can also inspect theme_fun in defaults to verify it's table_highlight (not trivial here)
})

test_that("table_highlight errors on invalid highlight vector", {
  df <- head(mtcars)

  expect_error(
    thekids_table(df,
                  highlight = c(-1, 2)),
    "`highlight` must be a vector of positive integers."
  )

  expect_error(
    thekids_table(df,
                  highlight = c(1, 1000)),
    "You are trying to highlight a row"
  )
})

test_that("table_plain_theme applies background colors without highlight", {
  df <- head(mtcars)
  ft2 <- thekids_table(df, header_bg_col = "#0000FF", body_bg_col = "#EEEEEE")
  expect_s3_class(ft2, "flextable")
})

test_that("thekids_table restores flextable defaults after execution", {
  df <- head(mtcars)
  old_defaults <- flextable::get_flextable_defaults()
  thekids_table(df)
  new_defaults <- flextable::get_flextable_defaults()
  expect_equal(old_defaults, new_defaults)
})

test_that("check_font_family applies fallback font and warns", {
  missing_font <- "ThisFontDoesNotExist123"
  fallback_font <- "sans"

  # Expect a warning and also check the return value
  expect_warning(
    result <- thekidsbiostats:::check_font_family(
      font_family = missing_font,
      fallback_family = fallback_font
    ),
    regexp = "Font 'ThisFontDoesNotExist123' not found; falling back to 'sans'"
  )

  # Check that the fallback is returned
  expect_equal(result, fallback_font)
})

test_that("check_font_family handles empty string input", {
  expect_warning(
    result <- thekidsbiostats:::check_font_family(
      font_family = "",
      fallback_family = "sans"
    ),
    regexp = "falling back to 'sans'"
  )
  expect_equal(result, "sans")
})

test_that("check_font_family handles NA input", {
  expect_warning(
    result <- thekidsbiostats:::check_font_family(
      font_family = NA,
      fallback_family = "sans"
    ),
    regexp = "falling back to 'sans'"
  )
  expect_equal(result, "sans")
})

test_that("check_font_family handles numeric input by coercion", {
  expect_warning(
    result <- thekidsbiostats:::check_font_family(
      font_family = 123,
      fallback_family = "sans"
    ),
    regexp = "falling back to 'sans'"
  )
  expect_equal(result, "sans")
})

test_that("check_font_family returns requested font if installed", {
  installed_fonts <- unique(systemfonts::system_fonts()$family)
  good_font <- installed_fonts[1]  # guaranteed to exist

  # Should not warn, should return the requested font
  expect_silent(
    result <- thekidsbiostats:::check_font_family(
      font_family = good_font,
      fallback_family = "sans"
    )
  )

  expect_equal(result, good_font)
})

test_that("invalid colour triggers error", {
  expect_error(
    thekids_table(head(mtcars), colour = "notacolour"),
    "Invalid colour"
  )
})

test_that("zebra and highlight together trigger error", {
  expect_error(
    thekids_table(head(mtcars), zebra = TRUE, highlight = c(1, 2)),
    "Cannot use both zebra striping"
  )
})

test_that("zebra=0 triggers error", {
  expect_error(
    thekids_table(head(mtcars), zebra = 0),
    "zebra must be non-zero"
  )
})

test_that("flextable input triggers warning", {
  ft <- flextable(head(mtcars))
  expect_warning(
    thekids_table(ft),
    "Object of class 'flextable' detected"
  )
})

test_that("zebra numeric larger than n_rows triggers warning", {
  x <- head(mtcars)
  expect_warning(
    thekids_table(x, zebra = 10),
    "greater than or equal to the number of body rows"
  )
})

test_that("integer zebra positive/negative handled correctly", {
  x <- head(mtcars)
  # Positive zebra
  res1 <- thekids_table(x, zebra = 2)
  expect_s3_class(res1, "flextable")

  # Negative zebra
  res2 <- thekids_table(x, zebra = -2)
  expect_s3_class(res2, "flextable")
})

test_that("non-standard argument name triggers re-evaluation path", {
  expect_s3_class(
    thekids_table(head(mtcars), color = "Saffron"),
    "flextable"
  )
})

test_that("zebra = TRUE applies zebra theme defaults", {
  res <- thekids_table(head(mtcars), zebra = TRUE, colour = "Saffron")
  expect_s3_class(res, "flextable")
})

test_that("padding_left shifts gtsummary indentation rather than flattening it", {
  tbl <- mtcars |> dplyr::select(mpg, cyl) |> gtsummary::tbl_summary()
  label_pad <- function(ft) {
    pars <- flextable::information_data_paragraph(ft)
    first_col <- levels(pars$.col_id)[1]
    pars$padding.left[pars$.part == "body" & pars$.col_id == first_col]
  }

  pad_default <- label_pad(thekids_table(tbl))  # default left padding is 10
  pad_25      <- label_pad(thekids_table(tbl, padding_left = 25))

  expect_equal(pad_25 - pad_default, rep(25 - 10, length(pad_default)))
  expect_gt(max(pad_25), min(pad_25))  # level rows still indented
})

test_that("padding_header sets header top/bottom, overriding gtsummary's fixed 2", {
  tbl <- mtcars |> dplyr::select(mpg, cyl) |> gtsummary::tbl_summary()
  hdr <- function(ft) {
    pars <- flextable::information_data_paragraph(ft)
    pars[pars$.part == "header", ]
  }

  h_default <- hdr(thekids_table(tbl))
  expect_true(all(h_default$padding.top == 5))
  expect_true(all(h_default$padding.bottom == 5))

  h_one <- hdr(thekids_table(tbl, padding_header = 8))
  expect_true(all(h_one$padding.top == 8))
  expect_true(all(h_one$padding.bottom == 8))

  h_two <- hdr(thekids_table(tbl, padding_header = c(3, 6)))
  expect_true(all(h_two$padding.top == 3))
  expect_true(all(h_two$padding.bottom == 6))
})

test_that("invalid padding_header errors", {
  expect_error(thekids_table(head(mtcars), padding_header = c(1, 2, 3)),
               "`padding_header` must be")
  expect_error(thekids_table(head(mtcars), padding_header = -1),
               "`padding_header` must be")
})

test_that("padding accepts CSS-style vectors", {
  pars <- flextable::information_data_paragraph(
    thekids_table(head(mtcars, 3), padding = c(1, 2, 3, 4))
  )
  body <- pars[pars$.part == "body", ]
  expect_true(all(body$padding.top == 1))
  expect_true(all(body$padding.bottom == 3))
  # left/right apply to every part, so the header lines up with the body
  expect_true(all(pars$padding.right == 2))
  expect_true(all(pars$padding.left == 4))
})

test_that("multi-value padding with a side-specific value errors", {
  expect_error(
    thekids_table(head(mtcars), padding = c(0, 10), padding_left = 5),
    "already sets every side"
  )
})

test_that("dotted padding names are aliased", {
  df <- head(mtcars, 3)
  pad <- function(ft) {
    flextable::information_data_paragraph(ft)[, c(".part", "padding.top", "padding.right",
                                                  "padding.bottom", "padding.left")]
  }
  dotted <- pad(thekids_table(df, padding.left = 12, padding.top = 1, padding.header = 7))
  snake  <- pad(thekids_table(df, padding_left = 12, padding_top = 1, padding_header = 7))

  expect_equal(dotted, snake)
  expect_true(all(dotted$padding.left == 12))
  expect_true(all(dotted$padding.top[dotted$.part == "body"] == 1))
  expect_true(all(dotted$padding.top[dotted$.part == "header"] == 7))
})

test_that("default padding: 2 top/bottom in the body, 5 in the header, 10 left/right", {
  pars <- flextable::information_data_paragraph(thekids_table(head(mtcars, 3)))
  body <- pars[pars$.part != "header", ]
  hdr  <- pars[pars$.part == "header", ]
  expect_true(all(body$padding.top == 2))
  expect_true(all(body$padding.bottom == 2))
  expect_true(all(hdr$padding.top == 5))
  expect_true(all(hdr$padding.bottom == 5))
  expect_true(all(pars$padding.left == 10))
  expect_true(all(pars$padding.right == 10))
})

test_that("side-specific padding works with the default padding", {
  pars <- flextable::information_data_paragraph(
    thekids_table(head(mtcars, 3), padding_left = 4, padding.right = 8, padding_top = 1)
  )
  body <- pars[pars$.part != "header", ]
  hdr  <- pars[pars$.part == "header", ]
  expect_true(all(pars$padding.left == 4))
  expect_true(all(pars$padding.right == 8))
  expect_true(all(body$padding.top == 1))
  expect_true(all(body$padding.bottom == 2))
  expect_true(all(hdr$padding.top == 5))  # header keeps padding_header
})

test_that("default line spacing is 1", {
  pars <- flextable::information_data_paragraph(thekids_table(head(mtcars, 3)))
  expect_true(all(pars$line_spacing == 1))
})
