#' Modify flextable Labels
#'
#' Apply formatting and styling specifically to the label cells of a \code{flextable} object.
#' Label cells are automatically identified as the cells with the smallest left padding
#' in the \code{target} column. Rows whose \code{target} cell is merged horizontally
#' (for example section rows from \code{add_section_rows()}) are never treated as label rows.
#'
#' @param x A \code{flextable} object.
#' @param target The column used to identify label rows, given as a column name or
#'   position. Defaults to the first column.
#' @param j The column(s) to which the styling is applied, given as names or positions.
#'   Defaults to \code{target}.
#' @param background_colour Background colour of the label cells. A colour name or hex code.
#' @param colour Text colour of the label cells. A colour name or hex code.
#' @param size Font size of the label cells.
#' @param font_family Font family of the label cells.
#' @param bold Logical; make label text bold.
#' @param italic Logical; make label text italic.
#' @param hline Horizontal line above each label row, across the full table width.
#'   Can be an \code{fp_border} object, a colour string (e.g. \code{"red"}), or a logical
#'   value (\code{TRUE} for the default border, \code{FALSE} for no line).
#'   \code{NULL} (default) leaves the borders unchanged.
#' @param align Horizontal alignment of the label text: \code{"left"}, \code{"center"},
#'   \code{"right"} or \code{"justify"}.
#' @param padding Cell padding in points for the label cells. A single value sets
#'   all four sides. A vector or unnamed list of 1 to 4 values follows CSS
#'   shorthand, in the order top, right, bottom, left. A named list
#'   \code{list(top, right, bottom, left)} may be given in any order but needs all four
#'   names. \code{NULL} (default) leaves the padding unchanged.
#' @param padding_top,padding_bottom,padding_left,padding_right Optional padding in
#'   points for one side. These override \code{padding}, and cannot be combined with a
#'   multi-value \code{padding}.
#' @param highlight Character; highlight colour for the label cells.
#' @param rotation Numeric; rotation of label text, can be one of "lrtb", "tbrl", "btlr".
#' @param border,border.top,border.left,border.bottom,border.right Optional \code{fp_border} objects
#'   to set cell borders.
#' @param ... Not used. Any argument not listed above is reported as an error.
#' @param font,fontsize,label_col Deprecated. Use \code{font_family}, \code{size} and
#'   \code{target} instead. They still work but give a warning.
#'
#' @return A \code{flextable} object with the specified modifications applied to the label cells.
#'
#' @details
#' This function identifies label cells by finding the rows in column \code{target} with the
#' smallest left padding, skipping rows where that cell is merged horizontally. It then applies
#' any formatting options specified and leaves unchanged those options that were left unspecified.
#'
#' Aliases are accepted, so \code{color} works as \code{colour} and \code{padding.left} as
#' \code{padding_left}.
#'
#' @examples
#' library(flextable)
#' df <- data.frame(Group = c("A","B","C"), Value = 1:3)
#' ft <- thekids_table(df)  # or flextable(df)
#' ft <- modify_labels(ft, bold = TRUE, hline = "black", size = 12)
#'
#' @export
modify_labels <- function(x, target = 1, j = NULL, background_colour = NULL, colour = NULL,
                          size = NULL, font_family = NULL, bold = NULL, italic = NULL,
                          hline = NULL, align = NULL,
                          padding = NULL, padding_top = NULL, padding_bottom = NULL,
                          padding_left = NULL, padding_right = NULL,
                          highlight = NULL, rotation = NULL,
                          border = NULL, border.top = NULL, border.left = NULL,
                          border.bottom = NULL, border.right = NULL,
                          ...,
                          font = NULL, fontsize = NULL, label_col = NULL) {

  # Standardise argument aliasing
  call <- match.call()
  std_call <- standardise_args(
    call,
    alias_map = c(
      "color" = "colour",
      "padding." = "padding_"
    )
  )

  # Reject arguments the function does not have. Runs after aliasing, so aliases are accepted
  valid_args <- setdiff(names(formals(sys.function())), "...")
  given <- names(as.list(std_call))[-1]
  unknown <- setdiff(given[nzchar(given)], valid_args)
  if (length(unknown) > 0) {
    hints <- vapply(unknown, function(a) {
      d <- adist(a, valid_args)[1, ]
      if (min(d) <= 2) sprintf(" (did you mean `%s`?)", valid_args[which.min(d)]) else ""
    }, character(1))
    stop(sprintf("Unknown argument(s) to modify_labels(): %s",
                 paste0("`", unknown, "`", hints, collapse = ", ")), call. = FALSE)
  }
  if (any(!nzchar(given))) {
    stop("modify_labels() received unnamed arguments it does not use. Name them or remove them.",
         call. = FALSE)
  }

  if (!identical(names(call), names(std_call))) {
    return(eval(std_call, parent.frame()))
  }

  if (!inherits(x, "flextable")) {
    stop("`x` must be a flextable object.", call. = FALSE)
  }

  # Deprecated arguments: warn and pass their value on to the replacement
  if (!is.null(font)) {
    if (!is.null(font_family)) stop("Supply only one of `font_family` and `font`.", call. = FALSE)
    warning("`font` is deprecated; use `font_family` instead.", call. = FALSE)
    font_family <- font
  }
  if (!is.null(fontsize)) {
    if (!is.null(size)) stop("Supply only one of `size` and `fontsize`.", call. = FALSE)
    warning("`fontsize` is deprecated; use `size` instead.", call. = FALSE)
    size <- fontsize
  }
  if (!is.null(label_col)) {
    if (!missing(target)) stop("Supply only one of `target` and `label_col`.", call. = FALSE)
    warning("`label_col` is deprecated; use `target` instead.", call. = FALSE)
    target <- label_col
  }

  dat <- x$body$dataset
  if (is.numeric(target) && length(target) == 1L &&
      target >= 1 && target <= ncol(dat)) {
    target_idx <- as.integer(target)
  } else if (is.character(target) && length(target) == 1L && target %in% names(dat)) {
    target_idx <- match(target, names(dat))
  } else {
    stop("`target` must be a single column name or position in the table.", call. = FALSE)
  }
  if (is.null(j)) j <- target

  # Label rows: smallest left padding in the target column, ignoring horizontally merged cells
  merged <- x$body$spans$rows[, target_idx] > 1
  candidates <- which(!merged)
  if (length(candidates) == 0) {
    warning("No label rows found in `target`; nothing was changed.", call. = FALSE)
    return(x)
  }
  paddings <- x$body$styles$pars$padding.left$data
  pad_candidates <- paddings[candidates, target_idx]
  label_rows <- candidates[pad_candidates == min(pad_candidates, na.rm = TRUE)]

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
    x <- flextable::border(x, i = label_rows, j = seq_len(ncol(dat)), border.top = border_line)
  }

  if (!is.null(background_colour)) {
    x <- flextable::bg(x, i = label_rows, j = j, bg = background_colour)
  }

  if (!is.null(colour)) {
    x <- flextable::color(x, i = label_rows, j = j, color = colour)
  }

  if (!is.null(size)) {
    x <- flextable::fontsize(x, i = label_rows, j = j, size = size)
  }

  if (!is.null(font_family)) {
    x <- flextable::font(x, i = label_rows, j = j, fontname = font_family)
  }

  if (!is.null(bold)) {
    x <- flextable::bold(x, i = label_rows, j = j, bold = bold)
  }

  if (!is.null(italic)) {
    x <- flextable::italic(x, i = label_rows, j = j, italic = italic)
  }

  if (!is.null(align)) {
    x <- flextable::align(x, i = label_rows, j = j, align = align)
  }

  if (!is.null(highlight)) {
    x <- flextable::highlight(x, i = label_rows, j = j, color = highlight)
  }

  if (!is.null(rotation)) {
    x <- flextable::rotate(x, i = label_rows, j = j, rotation = rotation)
  }

  if (any(!sapply(list(border, border.top, border.left, border.bottom, border.right), is.null))) {
    x <- flextable::border(x, i = label_rows, j = j,
                           border = border,
                           border.top = border.top,
                           border.bottom = border.bottom,
                           border.left = border.left,
                           border.right = border.right)
  }

  # Padding: `padding` sets all sides (CSS shorthand), side arguments override it
  pads <- if (is.null(padding)) {
    list(top = padding_top, right = padding_right, bottom = padding_bottom, left = padding_left)
  } else {
    resolve_padding(padding, top = padding_top, right = padding_right,
                    bottom = padding_bottom, left = padding_left)
  }
  if (any(!sapply(pads, is.null))) {
    x <- flextable::padding(x, i = label_rows, j = j,
                            padding.top = pads$top,
                            padding.right = pads$right,
                            padding.bottom = pads$bottom,
                            padding.left = pads$left)
  }

  return(x)
}
