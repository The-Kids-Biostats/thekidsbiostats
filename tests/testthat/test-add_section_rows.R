library(testthat)

# Generic table-making function for use in tests
make_table <- function() {
  df <- data.frame(
    variable = c("Age", "Sex", "Weight", "Height"),
    value = c("12", "Male", "40", "150")
  )
  thekids_table(df)
}

# Retrieve style value for one cell's padding / border, read from the table's stored styles
pad_at <- function(x, row, side) {
  unname(x$body$styles$pars[[paste0("padding.", side)]]$data[row, 1])
}
border_at <- function(x, row, side) {
  unname(x$body$styles$cells[[paste0("border.color.", side)]]$data[row, 1])
}


# Basic insertion ---------------------------------------------------------

test_that("add_section_rows inserts a label row before the selected row", {
  x <- add_section_rows(make_table(), labels = "Demographics", before = "Age")
  expect_s3_class(x, "flextable")
  expect_equal(nrow(x$body$dataset), 5)
  expect_equal(x$body$dataset$variable[1], "Demographics")
  expect_equal(x$body$dataset$variable[2], "Age")
})

test_that("add_section_rows inserts after a label or row number", {
  x <- add_section_rows(make_table(), labels = "S", after = "Sex")
  expect_equal(x$body$dataset$variable, c("Age", "Sex", "S", "Weight", "Height"))

  y <- add_section_rows(make_table(), labels = "S", after = 2)
  expect_equal(y$body$dataset$variable, c("Age", "Sex", "S", "Weight", "Height"))
})

test_that("add_section_rows inserts above numeric row positions", {
  x <- add_section_rows(make_table(), labels = c("A", "B"), before = c(1, 3))
  expect_equal(x$body$dataset$variable, c("A", "Age", "Sex", "B", "Weight", "Height"))
})

test_that("add_section_rows recycles a single label", {
  x <- add_section_rows(make_table(), labels = "S", before = c("Age", "Weight"))
  expect_equal(sum(x$body$dataset$variable == "S"), 2)
})

test_that("add_section_rows merges section rows across all columns", {
  x <- add_section_rows(make_table(), labels = "S", before = "Age")
  # flextable records a merged row as a span of 2 followed by a 0 for the covered cell
  expect_equal(unname(x$body$spans$rows[1, ]), c(2, 0))
})

test_that("add_section_rows sets section label bold by default and not otherwise", {
  x <- add_section_rows(make_table(), labels = "S", before = "Age")
  expect_true(x$body$styles$text$bold$data[1, 1])
  y <- add_section_rows(make_table(), labels = "S", before = "Age", bold = FALSE)
  expect_false(y$body$styles$text$bold$data[1, 1])
})

test_that("add_section_rows applies background colour and text colour", {
  x <- add_section_rows(make_table(), labels = "S", before = "Age",
                        background_colour = "red", colour = "blue")
  expect_equal(unname(x$body$styles$cells$background.color$data[1, 1]), colour_to_hex("red"))
  expect_equal(unname(x$body$styles$text$color$data[1, 1]), colour_to_hex("blue"))
})

test_that("add_section_rows accepts the American spelling of colour arguments", {
  x <- add_section_rows(make_table(), labels = "S", before = "Age", color = "blue")
  expect_equal(unname(x$body$styles$text$color$data[1, 1]), colour_to_hex("blue"))
})


# Keep with next ----------------------------------------------------------

test_that("section rows keep with the next row and body rows do not", {
  x <- add_section_rows(make_table(), labels = "S", before = c("Age", "Weight"))
  keep <- x$body$styles$pars$keep_with_next$data[, 1]
  expect_true(all(keep[c(1, 4)]))
  expect_false(any(keep[c(2, 3, 5, 6)]))
})


# Target column -----------------------------------------------------------

test_that("target selects the matching column by name or position", {
  x <- add_section_rows(make_table(), labels = "S", after = "Sex", target = "variable")
  expect_equal(x$body$dataset$variable[3], "S")
  y <- add_section_rows(make_table(), labels = "S", after = "Sex", target = 1)
  expect_equal(y$body$dataset$variable[3], "S")
  expect_equal(x, y)
})

test_that("target must be an existing column", {
  expect_error(
    add_section_rows(make_table(), labels = "S", before = "Age", target = "nope"),
    "`target` must be a single column name or position"
  )
})

test_that("before and after selectors must match exactly one row", {
  expect_error(
    add_section_rows(make_table(), labels = "S", before = "Missing"),
    "matched 0 rows"
  )
})


# Input validation --------------------------------------------------------

test_that("add_section_rows requires a flextable", {
  expect_error(add_section_rows(data.frame(a = 1), "S", before = 1),
               "`x` must be a flextable object")
})

test_that("add_section_rows requires exactly one of before and after", {
  expect_error(add_section_rows(make_table(), "S"),
               "Supply exactly one of")
  expect_error(add_section_rows(make_table(), "S", before = "Age", after = "Sex"),
               "Supply exactly one of")
})

test_that("add_section_rows checks label and position lengths", {
  expect_error(add_section_rows(make_table(), c("A", "B", "C"), before = c(1, 2)),
               "`labels` must have length 1 or the same length")
  expect_error(add_section_rows(make_table(), "S", before = 10),
               "Row positions must be between 1 and 5")
})

test_that("add_section_rows rejects unknown arguments and suggests close matches", {
  expect_error(add_section_rows(make_table(), "S", before = "Age", sise = 9),
               "Unknown argument\\(s\\) to add_section_rows\\(\\): `sise` \\(did you mean `size`\\?\\)")
  expect_error(add_section_rows(make_table(), "S", before = "Age", hline_botom = "red"),
               "did you mean `hline_bottom`")
  expect_error(add_section_rows(make_table(), "S", before = "Age", zzzzzz = 1),
               "Unknown argument\\(s\\) to add_section_rows\\(\\): `zzzzzz`")
})


# Height ------------------------------------------------------------------

test_that("section rows keep the row above's height and rule when height is NULL", {
  base <- make_table()
  x <- add_section_rows(base, labels = "S", before = "Age")
  expect_equal(x$body$hrule[1], base$body$hrule[1])
  expect_equal(x$body$rowheights[1], base$body$rowheights[1])
})

test_that("a non-NULL height sets the section row height and an atleast rule", {
  x <- add_section_rows(make_table(), labels = "S", before = c("Age", "Weight"), height = 0.6)
  expect_equal(x$body$rowheights[c(1, 4)], c(0.6, 0.6))
  expect_equal(x$body$hrule[c(1, 4)], c("atleast", "atleast"))
  # body rows are untouched
  expect_equal(x$body$hrule[c(2, 3, 5, 6)], rep("auto", 4))
})


# Padding -----------------------------------------------------------------

test_that("by default section rows match the row above top and bottom", {
  base <- make_table()
  x <- add_section_rows(base, labels = "S", before = "Age")
  expect_equal(pad_at(x, 1, "top"), pad_at(base, 1, "top"))
  expect_equal(pad_at(x, 1, "bottom"), pad_at(base, 1, "bottom"))
})

test_that("by default section rows take the lowest left padding in the first column", {
  base <- flextable::padding(make_table(), i = c(1, 3, 4), j = 1, padding.left = 8)
  base <- flextable::padding(base, i = 2, j = 1, padding.left = 3)
  x <- add_section_rows(base, labels = "S", before = "Age")
  expect_equal(pad_at(x, 1, "left"), 3)
})

test_that("merged rows do not set the default left padding of later section rows", {
  base <- flextable::padding(make_table(), j = 1, padding.left = 6)
  x1 <- add_section_rows(base, labels = "A", before = "Age", padding_left = 0)
  x2 <- add_section_rows(x1, labels = "B", before = "Sex")
  expect_equal(x2$body$dataset$variable[3], "B")
  expect_equal(pad_at(x2, 3, "left"), 6)
})

test_that("a single padding value sets all four sides", {
  x <- add_section_rows(make_table(), labels = "S", before = "Age", padding = 4)
  expect_equal(c(pad_at(x, 1, "top"), pad_at(x, 1, "right"),
                 pad_at(x, 1, "bottom"), pad_at(x, 1, "left")), rep(4, 4))
})

test_that("a vector of 1 to 4 padding values follows CSS shorthand", {
  two <- add_section_rows(make_table(), labels = "S", before = "Age", padding = c(1, 2))
  expect_equal(c(pad_at(two, 1, "top"), pad_at(two, 1, "right"),
                 pad_at(two, 1, "bottom"), pad_at(two, 1, "left")), c(1, 2, 1, 2))

  three <- add_section_rows(make_table(), labels = "S", before = "Age", padding = c(1, 2, 3))
  expect_equal(c(pad_at(three, 1, "top"), pad_at(three, 1, "right"),
                 pad_at(three, 1, "bottom"), pad_at(three, 1, "left")), c(1, 2, 3, 2))

  four <- add_section_rows(make_table(), labels = "S", before = "Age", padding = c(1, 2, 3, 4))
  expect_equal(c(pad_at(four, 1, "top"), pad_at(four, 1, "right"),
                 pad_at(four, 1, "bottom"), pad_at(four, 1, "left")), c(1, 2, 3, 4))
})

test_that("an unnamed list of four padding values is read in top, right, bottom, left order", {
  x <- add_section_rows(make_table(), labels = "S", before = "Age", padding = list(1, 2, 3, 4))
  expect_equal(c(pad_at(x, 1, "top"), pad_at(x, 1, "right"),
                 pad_at(x, 1, "bottom"), pad_at(x, 1, "left")), c(1, 2, 3, 4))
})

test_that("a named list of padding is matched by side name in any order", {
  x <- add_section_rows(make_table(), labels = "S", before = "Age",
                        padding = list(left = 4, top = 1, bottom = 3, right = 2))
  expect_equal(c(pad_at(x, 1, "top"), pad_at(x, 1, "right"),
                 pad_at(x, 1, "bottom"), pad_at(x, 1, "left")), c(1, 2, 3, 4))
})

test_that("a named padding list must name all four sides", {
  expect_error(add_section_rows(make_table(), labels = "S", before = "Age",
                                padding = list(top = 1, left = 2)),
               "must have exactly the names top, right, bottom and left")
})

test_that("side arguments override padding", {
  x <- add_section_rows(make_table(), labels = "S", before = "Age",
                        padding = 3, padding_top = 7)
  expect_equal(c(pad_at(x, 1, "top"), pad_at(x, 1, "right"),
                 pad_at(x, 1, "bottom"), pad_at(x, 1, "left")), c(7, 3, 3, 3))
})

test_that("side arguments alone change only their side", {
  x <- add_section_rows(make_table(), labels = "S", before = "Age", padding_left = 9)
  expect_equal(pad_at(x, 1, "left"), 9)
  expect_equal(pad_at(x, 1, "top"), pad_at(make_table(), 1, "top"))
})

test_that("side arguments cannot be combined with a multi-value padding", {
  expect_error(
    add_section_rows(make_table(), labels = "S", before = "Age", padding = c(1, 2), padding_left = 9),
    "`padding` has 2 values"
  )
})


# Horizontal lines --------------------------------------------------------

test_that("hline sets the top border of section rows only", {
  x <- add_section_rows(make_table(), labels = "S", before = "Age", hline = "red")
  expect_equal(border_at(x, 1, "top"), "red")
  expect_equal(border_at(x, 2, "top"), "black")
})

test_that("hline_bottom sets the bottom border of section rows only", {
  x <- add_section_rows(make_table(), labels = "S", before = "Age", hline_bottom = "blue")
  expect_equal(border_at(x, 1, "bottom"), "blue")
  expect_equal(border_at(x, 2, "bottom"), "black")
})

test_that("hline and hline_bottom accept an fp_border object", {
  b <- officer::fp_border(color = "green")
  x <- add_section_rows(make_table(), labels = "S", before = "Age", hline = b, hline_bottom = b)
  expect_equal(border_at(x, 1, "top"), "green")
  expect_equal(border_at(x, 1, "bottom"), "green")
})

test_that("hline and hline_bottom accept logical values", {
  x <- add_section_rows(make_table(), labels = "S", before = "Age", hline = TRUE, hline_bottom = FALSE)
  expect_equal(border_at(x, 1, "top"), "black")
  expect_equal(border_at(x, 1, "bottom"), "transparent")
})

test_that("hline and hline_bottom reject invalid values with the argument name", {
  expect_error(add_section_rows(make_table(), "S", before = "Age", hline = 5),
               "Invalid `hline`")
  expect_error(add_section_rows(make_table(), "S", before = "Age", hline_bottom = 5),
               "Invalid `hline_bottom`")
})


# gtsummary tables --------------------------------------------------------

# Compare everything except the inserted row to the original table
expect_rows_preserved <- function(new, old, inserted) {
  new_ds <- new$body$dataset[-inserted, , drop = FALSE]
  rownames(new_ds) <- NULL
  old_ds <- old$body$dataset
  rownames(old_ds) <- NULL
  expect_equal(new_ds, old_ds)
}

test_that("add_section_rows works on a tbl_summary table", {
  tbl <- thekids_table(gtsummary::tbl_summary(mtcars[, c("mpg", "cyl", "am")], by = am))
  x <- add_section_rows(tbl, labels = "Section", before = "cyl", target = "label")
  expect_s3_class(x, "flextable")
  expect_equal(nrow(x$body$dataset), nrow(tbl$body$dataset) + 1)
  expect_equal(x$body$dataset$label[2], "Section")
  expect_equal(x$body$dataset$label[3], "cyl")
  expect_rows_preserved(x, tbl, inserted = 2)
  # The indented level rows keep their original left padding
  expect_equal(pad_at(x, 4, "left"), pad_at(tbl, 3, "left"))
  expect_equal(x$body$spans$rows[2, 1], ncol(tbl$body$dataset))
})

test_that("add_section_rows works on a tbl_regression table", {
  tbl <- thekids_table(gtsummary::tbl_regression(lm(mpg ~ wt + factor(cyl), data = mtcars)))
  x <- add_section_rows(tbl, labels = "Predictors", before = "factor(cyl)", target = "label")
  expect_s3_class(x, "flextable")
  expect_equal(nrow(x$body$dataset), nrow(tbl$body$dataset) + 1)
  expect_equal(x$body$dataset$label[2], "Predictors")
  expect_equal(x$body$dataset$label[3], "factor(cyl)")
  expect_rows_preserved(x, tbl, inserted = 2)
  expect_equal(x$body$spans$rows[2, 1], ncol(tbl$body$dataset))
})

test_that("add_section_rows works on a tbl_uvregression table", {
  # thekids_table() currently fails on tbl_uvregression, because date_format() converts
  # the integer stat_n column to character, so this test coerces with gtsummary directly
  tbl <- gtsummary::as_flex_table(
    gtsummary::tbl_uvregression(mtcars[, c("mpg", "wt", "hp")], method = lm, y = mpg)
  )
  x <- add_section_rows(tbl, labels = "Predictors", before = 1, target = "label")
  expect_s3_class(x, "flextable")
  expect_equal(nrow(x$body$dataset), nrow(tbl$body$dataset) + 1)
  expect_equal(x$body$dataset$label[1], "Predictors")
  expect_rows_preserved(x, tbl, inserted = 1)
  expect_equal(x$body$spans$rows[1, 1], ncol(tbl$body$dataset))
})
