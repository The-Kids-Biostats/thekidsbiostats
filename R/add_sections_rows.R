#' Add section rows to a flextable
#'
#' Inserts section label rows at arbitrary positions in the body of a flextable.
#' Each label is merged across the full width of the table and formatted as a
#' section header. Existing content and formatting are moved with the rows they
#' belong to, so this can be used after other formatting has been applied.
#'
#' Exactly one of `i`, `before` or `after` must be supplied.
#'
#' @param x A flextable object, e.g. from `thekids_table()`.
#' @param labels A character vector of section labels. A single label is recycled
#'   to the number of positions.
#' @param i Integer vector of body row positions. Each section row is inserted
#'   above the body row at that position. Use `nrow(x$body$dataset) + 1` to append
#'   at the end.
#' @param before Rows to insert each section row above. Each element can be a
#'   character label matched against `target_col`, or a row number. Each element
#'   must select exactly one row.
#' @param after Rows to insert each section row below, specified as for `before`.
#' @param target_col The column used to match character labels in `before` and
#'   `after`, given as a column name or position. Defaults to the first column.
#' @param background_colour Background colour of the section rows. A colour name,
#'   hex code or one of the named The Kids colours.
#' @param colour Text colour of the section rows. A colour name, hex code or one of
#'   The Kids colours.
#' @param size Font size of the section rows.
#' @param bold Whether the section row text is bold. Defaults to `TRUE`.
#' @param height_scale Height of the section rows relative to the mean height of
#'   the body rows. Defaults to `1.5`.
#' @param italic,underline Whether the section row text is italic or underlined.
#'   Both default to `FALSE`.
#' @param font_family Font family of the section rows. `NULL` keeps the table font.
#' @param align Horizontal alignment of the section label: `"center"` (default),
#'   `"left"` or `"right"`.
#' @param valign Vertical alignment of the section label: `"center"` (default),
#'   `"top"` or `"bottom"`.
#' @param hline Horizontal line above each section row, across the full table width.
#'   Can be an `fp_border` object, a colour string (e.g. `"red"`), or a logical
#'   value (`TRUE` for the default border, `FALSE` for no line). `NULL` (default)
#'   leaves the borders unchanged.
#' @param padding_top,padding_bottom,padding_left,padding_right Cell padding in
#'   points for the section rows. By default, top and bottom match the body row
#'   above and left is `0`. Right padding is left unchanged unless supplied.
#'
#' @return The flextable with section rows inserted.
#' @export
#' @examples
#' df <- data.frame(
#'   variable = c("Age", "Sex", "Weight", "Height"),
#'   value = c("12", "Male", "40", "150")
#' )
#' thekids_table(df) |>
#'   add_section_rows(
#'     labels = c("Demographics", "Anthropometrics"),
#'     before = c("Age", "Weight"),
#'     background_colour = "saffron_50",
#'     size = 9
#'   )
add_section_rows <- function(x, labels, i = NULL, before = NULL, after = NULL,
                             target_col = NULL, background_colour = NULL,
                             colour = NULL, size = NULL, bold = TRUE,
                             height_scale = 1.5, italic = FALSE, underline = FALSE,
                             font_family = NULL, align = "center", valign = "center",
                             padding_top = NULL, padding_bottom = NULL,
                             padding_left = 0, padding_right = NULL, hline = NULL) {

  if (!inherits(x, "flextable")) {
    stop("`x` must be a flextable object.", call. = FALSE)
  }
  if (sum(!vapply(list(i, before, after), is.null, logical(1))) != 1) {
    stop("Supply exactly one of `i`, `before` or `after`.", call. = FALSE)
  }

  dat <- x$body$dataset
  n <- nrow(dat)
  if (is.null(target_col)) target_col <- 1L
  if (is.numeric(target_col) && length(target_col) == 1L &&
      target_col >= 1 && target_col <= ncol(dat)) {
    target_col <- names(dat)[as.integer(target_col)]
  }
  if (!is.character(target_col) || length(target_col) != 1L || !target_col %in% names(dat)) {
    stop("`target_col` must be a single column name or position in the table.", call. = FALSE)
  }

  # Resolve every selector to a single insertion position: "insert before body row k"
  if (!is.null(i)) {
    pos <- as.integer(i)
  } else {
    sel <- if (!is.null(before)) before else after
    pos <- vapply(as.list(sel), function(s) {
      if (!is.atomic(s) || length(s) != 1L) {
        stop("Each `before`/`after` value must be a single label or row number.", call. = FALSE)
      }
      if (is.numeric(s)) return(as.integer(s))
      hits <- which(as.character(dat[[target_col]]) == as.character(s))
      if (length(hits) != 1) {
        stop(sprintf("Selector '%s' matched %d rows; it must match exactly one.",
                     as.character(s), length(hits)), call. = FALSE)
      }
      as.integer(hits)
    }, integer(1))
    if (!is.null(after)) pos <- pos + 1L
  }

  if (anyNA(pos) || any(pos < 1L | pos > n + 1L)) {
    stop(sprintf("Row positions must be between 1 and %d.", n + 1L), call. = FALSE)
  }

  labels <- as.character(labels)
  if (length(labels) == 1L) labels <- rep(labels, length(pos))
  if (length(labels) != length(pos)) {
    stop("`labels` must have length 1 or the same length as the row positions.", call. = FALSE)
  }

  # Sort positions (stable, so ties keep the order supplied)
  ord <- order(pos)
  pos <- pos[ord]
  labels <- labels[ord]

  # Index bookkeeping: where original rows and section rows land in the new body
  n_new <- n + length(pos)
  keep <- seq_len(n) + findInterval(seq_len(n), pos)
  sec <- pos + seq_along(pos) - 1L
  src <- pmax(pos - 1L, 1L)  # original row above each section row, used to copy row-level settings

  # Re-index a row-indexed matrix or vector to the new body size
  expand <- function(m) {
    if (is.null(dim(m))) {
      out <- m[rep(1L, n_new)]
      out[keep] <- m
    } else {
      out <- m[rep(1L, n_new), , drop = FALSE]
      out[keep, ] <- m
    }
    out
  }

  # Dataset: section label goes in the first (displayed) column, others are NA
  ds <- dat[rep(1L, n_new), , drop = FALSE]
  ds[keep, ] <- dat
  ds[sec, ] <- NA
  if (is.factor(ds[[1]])) levels(ds[[1]]) <- union(levels(ds[[1]]), labels)
  ds[sec, 1] <- labels
  rownames(ds) <- NULL
  x$body$dataset <- ds

  # Content: copy the row above, then write the label into the first column
  ct <- x$body$content
  ct$data <- expand(ct$data)
  ct$data[sec, ] <- ct$data[keep[src], , drop = FALSE]
  for (k in seq_along(sec)) {
    for (j in seq_len(ncol(ct$data))) {
      d <- ct$data[[sec[k], j]][1, , drop = FALSE]
      d$txt <- if (j == 1L) labels[k] else ""
      ct$data[[sec[k], j]] <- d
    }
  }
  ct$nrow <- n_new
  x$body$content <- ct

  # Styles: new cells take the default style, section rows are then formatted below
  st <- x$body$styles
  for (g in names(st)) {
    for (p in names(st[[g]])) {
      s <- st[[g]][[p]]
      s$data <- expand(s$data)
      # Text (font, size, colour) is inherited from the row above; other styles use the default
      s$data[sec, ] <- if (g == "text") s$data[keep[src], , drop = FALSE] else s$default
      s$nrow <- n_new
      st[[g]][[p]] <- s
    }
  }
  x$body$styles <- st

  # Spans: section rows are single cells before merging
  x$body$spans$rows <- expand(x$body$spans$rows)
  x$body$spans$rows[sec, ] <- 1L
  x$body$spans$columns <- expand(x$body$spans$columns)
  x$body$spans$columns[sec, ] <- 1L

  x$body$rowheights <- expand(x$body$rowheights)

  # Row rules: section rows copy the row above
  hr <- x$body$hrule
  x$body$hrule <- expand(hr)
  x$body$hrule[sec] <- hr[src]

  # Row height: section rows are height_scale times the mean body row height
  x <- flextable::height(x, i = sec, height = height_scale * mean(x$body$rowheights[keep]), part = "body")

  # Public flextable calls for merging and formatting the new rows
  for (r in sec) {
    x <- flextable::merge_at(x, i = r, j = seq_along(x$col_keys), part = "body")
  }

  # Padding: top and bottom match the body row above; left defaults to 0
  for (k in seq_along(sec)) {
    x <- flextable::padding(
      x, i = sec[k], j = 1,
      padding.top = if (is.null(padding_top)) x$body$styles$pars$padding.top$data[keep[src[k]], 1] else padding_top,
      padding.bottom = if (is.null(padding_bottom)) x$body$styles$pars$padding.bottom$data[keep[src[k]], 1] else padding_bottom,
      padding.left = padding_left,
      part = "body"
    )
    if (!is.null(padding_right)) {
      x <- flextable::padding(x, i = sec[k], j = 1, padding.right = padding_right, part = "body")
    }
  }
  # Set only the underline flag: flextable::style() with fp_text_lite() writes NA into
  # every unset text property, which would clear the inherited font family and size
  x$body$styles$text$underlined$data[sec, ] <- underline
  if (!is.null(hline)) {
    if (inherits(hline, "fp_border")) {
      border_line <- hline
    } else if (is.character(hline)) {
      border_line <- officer::fp_border(color = hline)
    } else if (is.logical(hline) && length(hline) == 1) {
      border_line <- if (isTRUE(hline)) officer::fp_border() else officer::fp_border(color = "transparent")
    } else {
      stop("Invalid `hline`: expected an fp_border() object, a colour string or a logical value.", call. = FALSE)
    }
    x <- flextable::border(x, i = sec, j = seq_along(x$col_keys), border.top = border_line, part = "body")
  }
  x <- flextable::bold(x, i = sec, bold = bold, part = "body")
  if (!is.null(background_colour)) {
    x <- flextable::bg(x, i = sec, bg = colour_to_hex(background_colour), part = "body")
  }
  if (!is.null(colour)) {
    x <- flextable::color(x, i = sec, color = colour_to_hex(colour), part = "body")
  }
  if (!is.null(size)) {
    x <- flextable::fontsize(x, i = sec, size = size, part = "body")
  }
  x <- flextable::italic(x, i = sec, italic = italic, part = "body")
  if (!is.null(font_family)) {
    x <- flextable::font(x, i = sec, fontname = font_family, part = "body")
  }
  x <- flextable::align(x, i = sec, j = 1, align = align, part = "body")
  x <- flextable::valign(x, i = sec, j = 1, valign = valign, part = "body")

  x
}
