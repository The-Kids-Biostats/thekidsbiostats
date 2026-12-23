#' Add section rows to a flextable
#'
#' Inserts section label rows at arbitrary positions in the body of a flextable.
#' Each label is merged across the full width of the table and formatted as a
#' section header. Existing content and formatting are moved with the rows they
#' belong to, so this can be used after other formatting has been applied.
#'
#' Exactly one of `before` or `after` must be supplied.
#'
#' @param x A flextable object, e.g. from `thekids_table()`.
#' @param labels A character vector of section labels. A single label is recycled
#'   to the number of positions.
#' @param before Rows to insert each section row above. Each element can be a
#'   character label matched against `target`, or a row number. Each element
#'   must select exactly one row. Use `nrow(x$body$dataset) + 1` as a row number to
#'   append at the end.
#' @param after Rows to insert each section row below, specified as for `before`.
#' @param target The column used to match character labels in `before` and
#'   `after`, given as a column name or position. Defaults to the first column.
#' @param background_colour Background colour of the section rows. A colour name,
#'   hex code or one of the named The Kids colours.
#' @param colour Text colour of the section rows. A colour name, hex code or one of
#'   The Kids colours.
#' @param size Font size of the section rows.
#' @param bold Whether the section row text is bold. Defaults to `TRUE`.
#' @param height Height of the section rows in inches. `NULL` (default) keeps the
#'   height and row rule of the body row above. A non-`NULL` value also sets the
#'   row rule of the section rows to `"atleast"`, because flextable ignores row
#'   heights when the rule is `"auto"`.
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
#' @param hline_bottom Horizontal line below each section row, across the full table
#'   width. Accepts the same values as `hline`. `NULL` (default) leaves the borders
#'   unchanged.
#' @param padding Cell padding in points for the section rows. A single value sets
#'   all four sides. A vector or unnamed list of 1 to 4 values follows CSS
#'   shorthand, in the order top, right, bottom, left. A named list
#'   `list(top, right, bottom, left)` may be given in any order but needs all four
#'   names. `NULL` (default) leaves the padding at the defaults below.
#' @param padding_top,padding_bottom,padding_left,padding_right Optional padding in
#'   points for one side. These override `padding`, and cannot be combined with a
#'   multi-value `padding`. By default, top and bottom match the body row above,
#'   left matches the lowest left padding in the first column (ignoring merged
#'   cells), and right is unchanged.
#'
#' @param ... Not used. Any argument not listed above is reported as an error.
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
add_section_rows <- function(x, labels, before = NULL, after = NULL, target = NULL, 
                             background_colour = NULL, colour = NULL, size = NULL, font_family = NULL, 
                             bold = TRUE, italic = FALSE, underline = FALSE, hline = NULL, hline_bottom = NULL, 
                             align = "center", valign = "center", height = NULL, padding = NULL, 
                             padding_top = NULL, padding_bottom = NULL, padding_left = NULL, padding_right = NULL,
                             ...) {
  
  # Standardise argument aliasing
  call <- match.call()
  std_call <- standardise_args(
    call,
    alias_map = c(
      "color" = "colour",
      "padding." = "padding_",
      "bg" = "background_colour"
    )
  )
  # Reject arguments the function does not have.
  valid_args <- setdiff(names(formals(sys.function())), "...")
  given <- names(as.list(std_call))[-1]
  unknown <- setdiff(given[nzchar(given)], valid_args)
  if (length(unknown) > 0) {
    hints <- vapply(unknown, function(a) {
      d <- adist(a, valid_args)[1, ]
      if (min(d) <= 2) sprintf(" (did you mean `%s`?)", valid_args[which.min(d)]) else ""
    }, character(1))
    stop(sprintf("Unknown argument(s) to add_section_rows(): %s",
                 paste0("`", unknown, "`", hints, collapse = ", ")), call. = FALSE)
  }
  if (any(!nzchar(given))) {
    stop("add_section_rows() received unnamed arguments it does not use. Name them or remove them.",
         call. = FALSE)
  }

  if (!identical(names(call), names(std_call))) {
    return(eval(std_call, parent.frame()))
  }
  
  if (!inherits(x, "flextable")) {
    stop("`x` must be a flextable object.", call. = FALSE)
  }
  if (is.null(before) == is.null(after)) {
    stop("Supply exactly one of `before` or `after`.", call. = FALSE)
  }

  dat <- x$body$dataset
  n <- nrow(dat)

  # Default left padding of section rows: the lowest left padding in the first column,
  # ignoring horizontally merged cells (such as earlier section rows)
  left_pads <- x$body$styles$pars$padding.left$data[, 1]
  unmerged <- x$body$spans$rows[, 1] <= 1
  default_left <- if (any(unmerged)) min(left_pads[unmerged], na.rm = TRUE) else 0
  if (is.null(target)) target <- 1L
  if (is.numeric(target) && length(target) == 1L &&
      target >= 1 && target <= ncol(dat)) {
    target <- names(dat)[as.integer(target)]
  }
  if (!is.character(target) || length(target) != 1L || !target %in% names(dat)) {
    stop("`target` must be a single column name or position in the table.", call. = FALSE)
  }

  # Resolve every selector to a single insertion position: "insert before body row k"
  sel <- if (!is.null(before)) before else after
  pos <- vapply(as.list(sel), function(s) {
    if (!is.atomic(s) || length(s) != 1L) {
      stop("Each `before`/`after` value must be a single label or row number.", call. = FALSE)
    }
    if (is.numeric(s)) return(as.integer(s))
    hits <- which(as.character(dat[[target]]) == as.character(s))
    if (length(hits) != 1) {
      stop(sprintf("Selector '%s' matched %d rows; it must match exactly one.",
                   as.character(s), length(hits)), call. = FALSE)
    }
    as.integer(hits)
  }, integer(1))
  if (!is.null(after)) pos <- pos + 1L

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

  # Row heights and rules: section rows copy the row above
  rh <- x$body$rowheights
  x$body$rowheights <- expand(rh)
  x$body$rowheights[sec] <- rh[src]
  hr <- x$body$hrule
  x$body$hrule <- expand(hr)
  x$body$hrule[sec] <- hr[src]

  # Row height: an explicit height (inches) needs a row rule other than "auto",
  # which ignores row heights
  if (!is.null(height)) {
    x <- flextable::height(x, i = sec, height = height, part = "body")
    x <- flextable::hrule(x, i = sec, rule = "atleast", part = "body")
  }

  # Public flextable calls for merging and formatting the new rows
  for (r in sec) {
    x <- flextable::merge_at(x, i = r, j = seq_along(x$col_keys), part = "body")
  }

  # Padding: `padding` sets all sides (CSS shorthand), side arguments override it.
  # Without `padding`, top and bottom match the body row above, left matches the lowest
  # left padding in the first column, and right is unchanged.
  pads <- if (is.null(padding)) {
    NULL
  } else {
    resolve_padding(padding, top = padding_top, right = padding_right,
                    bottom = padding_bottom, left = padding_left)
  }
  pad_top_above <- x$body$styles$pars$padding.top$data[keep[src], 1]
  pad_bottom_above <- x$body$styles$pars$padding.bottom$data[keep[src], 1]
  for (k in seq_along(sec)) {
    p <- if (is.null(pads)) {
      list(
        top = if (is.null(padding_top)) pad_top_above[k] else padding_top,
        right = padding_right,
        bottom = if (is.null(padding_bottom)) pad_bottom_above[k] else padding_bottom,
        left = if (is.null(padding_left)) default_left else padding_left
      )
    } else {
      pads
    }
    x <- flextable::padding(
      x, i = sec[k], j = 1,
      padding.top = p$top, padding.right = p$right,
      padding.bottom = p$bottom, padding.left = p$left,
      part = "body"
    )
  }
  # Set only the underline flag: flextable::style() with fp_text_lite() writes NA into
  # every unset text property, which would clear the inherited font family and size
  x$body$styles$text$underlined$data[sec, ] <- underline
  for (side in c("top", "bottom")) {
    arg <- if (side == "top") "hline" else "hline_bottom"
    line <- if (side == "top") hline else hline_bottom
    if (is.null(line)) next
    if (inherits(line, "fp_border")) {
      border_line <- line
    } else if (is.character(line)) {
      border_line <- officer::fp_border(color = line)
    } else if (is.logical(line) && length(line) == 1) {
      border_line <- if (isTRUE(line)) officer::fp_border() else officer::fp_border(color = "transparent")
    } else {
      stop(sprintf("Invalid `%s`: expected an fp_border() object, a colour string or a logical value.", arg),
           call. = FALSE)
    }
    border_args <- list(x = x, i = sec, j = seq_along(x$col_keys), part = "body")
    border_args[[paste0("border.", side)]] <- border_line
    x <- do.call(flextable::border, border_args)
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
  # Keep each section label on the same page as the row below it
  x <- flextable::keep_with_next(x, i = sec, part = "body")

  x
}
