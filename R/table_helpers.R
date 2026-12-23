#' Apply base theming to a flextable
#'
#' Internal function for setting header, footer, and body background colors,
#' with optional row highlighting.
#'
#' @param x A flextable object
#' @param header_bg Named vector of background colours for header rows (`odd`, `even`)
#' @param footer_bg Named vector of background colours for footer rows (`odd`, `even`)
#' @param body_bg Named vector of background colours for body rows (`odd`, `even` or `highlight`, `other`)
#' @param highlight Optional integer vector of row indices to highlight
#'
#' @return A styled flextable object
#' @noRd
table_theme <- function(x,
                        header_bg,
                        footer_bg,
                        body_bg,
                        highlight = NULL) {
  stopifnot(inherits(x, "flextable"))

  h_n <- flextable::nrow_part(x, "header")
  f_n <- flextable::nrow_part(x, "footer")
  b_n <- flextable::nrow_part(x, "body")

  x <- flextable::border_remove(x)
  x <- flextable::align(x, align = "center", part = "header")

  # Header formatting
  if (h_n > 0) {
    even <- seq_len(h_n) %% 2 == 0
    odd <- !even
    x <- flextable::bg(x, i = which(odd), bg = header_bg["odd"], part = "header")
    x <- flextable::bg(x, i = which(even), bg = header_bg["even"], part = "header")
    x <- flextable::bold(x, part = "header")
  }

  # Footer formatting
  if (f_n > 0) {
    #even <- seq_len(f_n) %% 2 == 0
    #odd <- !even
    #x <- bg(x, i = which(odd), bg = footer_bg["odd"], part = "footer")
    #x <- bg(x, i = which(even), bg = footer_bg["even"], part = "footer")
    #x <- bold(x, part = "footer")
  }

  # Body formatting
  if (b_n > 0) {
    if (!is.null(highlight)) {
      other <- setdiff(seq_len(b_n), highlight)
      x <- flextable::bg(x, i = highlight, bg = body_bg["highlight"], part = "body")
      x <- flextable::bg(x, i = other, bg = body_bg["other"], part = "body")
    } else {
      even <- seq_len(b_n) %% 2 == 0
      odd <- !even
      x <- flextable::bg(x, i = which(odd), bg = body_bg["odd"], part = "body")
      x <- flextable::bg(x, i = which(even), bg = body_bg["even"], part = "body")
    }
  }

  x <- flextable::align_text_col(x, align = "left", header = TRUE)
  x <- flextable::align_nottext_col(x, align = "right", header = TRUE)
  x
}

#' Zebra-themed table styling
#'
#' Applies alternating body striping to a flextable with Kids palette colours.
#'
#' @param x A flextable object
#' @param colour A valid colour name (including from `thekids_colours`) or hex code, for colouring the header.
#' @param highlight_colour A valid colour name (including from `thekids_colours`) or hex code, for colouring the body highlights
#' @param background_colour A valid colour name (including from `thekids_colours`) or hex code, for colouring the body non-highlights.
#'
#' @return A styled flextable
#' @noRd
table_zebra <- function(x, colour, highlight_colour, background_colour) {
  table_theme(x,
              header_bg = c("odd" = colour,
                            "even" = "transparent"),
              footer_bg = c("odd" = "transparent",
                            "even" = "transparent"),
              body_bg   = c("even" = highlight_colour,
                            "odd" = background_colour))
}


#' Highlight specific rows in a flextable
#'
#' Applies row-specific highlighting to the body of a flextable.
#'
#' @param x A flextable object
#' @param colour A valid colour name (including from `thekids_colours`) or hex code, for colouring the header.
#' @param highlight_colour A valid colour name (including from `thekids_colours`) or hex code, for colouring the body highlights
#' @param background_colour A valid colour name (including from `thekids_colours`) or hex code, for colouring the body non-highlights.
#' @param highlight Integer vector of row indices to highlight
#'
#' @return A styled flextable
#' @noRd
table_highlight <- function(x, colour, highlight, highlight_colour, background_colour) {
  # x must already be converted to a flextable
  stopifnot(inherits(x, "flextable"))

  # Ensure the highlight value is in integer
  if (!is.null(highlight)) {
    if (!is.numeric(highlight) || any(highlight <= 0) || any(highlight != floor(highlight))) {
      stop("`highlight` must be a vector of positive integers.", call. = FALSE)
    }
  }

  b_n <- nrow_part(x, "body")
  if (!is.null(highlight) && length(highlight) > 0) {
    if (any(highlight > b_n)) {
      stop(sprintf(
        "You are trying to highlight a row (%s) beyond the number of rows in the table body (%d).",
        paste(highlight, collapse = ", "), b_n
      ), call. = FALSE)
    }
  }

  table_theme(x,
              header_bg = c("odd" = colour,
                            "even" = "transparent"),
              footer_bg = c("odd" = "transparent",
                            "even" = "transparent"),
              body_bg   = c("highlight" = highlight_colour,
                            "other" = background_colour),
              highlight = highlight)
}


#' Plain non-zebra table styling
#'
#' Applies header colour but no body striping or highlighting.
#'
#' @param x A flextable object
#' @param colour A valid colour name (including from `thekids_colours`) or hex code, for colouring the header.
#' @param background_colour A valid colour name (including from `thekids_colours`) or hex code, for colouring the body background.
#'
#' @return A styled flextable
#' @noRd
table_non_zebra <- function(x, colour, background_colour) {
  table_theme(x,
              header_bg = c("odd" = colour,
                            "even" = "transparent"),
              footer_bg = c("odd" = "transparent",
                            "even" = "transparent"),
              body_bg   = c("odd" = background_colour,
                            "even" = background_colour))
}


#' Coerce various table types to a flextable
#'
#' Converts gtsummary, gt_tbl, tinytable, knitr kable, or data.frame objects into a flextable.
#'
#' @param x A table-like object
#'
#' @return A flextable object
#' @noRd
table_coerce <- function(x, date_fix) {
  if(any(class(x) %in% c("flextable"))){
    table_out <- x
  } else if(any(class(x) %in% c("gtsummary"))){
    table_out <- x %>%
      date_format(date_fix = date_fix) %>%
      gtsummary::as_flex_table()
  } else if(any(class(x) %in% c("tinytable"))){
    table_out <- x %>%
      tinytable::save_tt("html") %>%
      rvest::read_html() %>%
      rvest::html_element("table") %>%
      rvest::html_table() %>%
      date_format(date_fix = date_fix) %>%
      flextable::flextable()
  } else if(any(class(x) %in% c("gt_tbl"))){
    table_out <- x %>%
      data.frame %>%
      date_format(date_fix = date_fix) %>%
      flextable::flextable()
  } else if (any(class(x) %in% c("knitr_kable"))){
    if (length(as.character(x)) > 1){
      stop("Please ensure `format='html'` is specified inside `kable()` call to proceed.")
    } else {
      if (substr(as.character(x), start = 1, stop = 6) != "<table"){
        stop("Please ensure `format='html'` is specified inside `kable()` call to proceed.")
      }
    }
    table_out <- x %>%
      as.character() %>%
      rvest::read_html() %>%
      rvest::html_node("table") %>%
      rvest::html_table(fill = TRUE) %>%
      kable_colnames() %>%
      tidyr::as_tibble() %>%
      date_format(date_fix = date_fix) %>%
      flextable::flextable()
  } else {
    table_out <- x %>%
      date_format(date_fix = date_fix) %>%
      flextable::flextable()
  }
}

#' Convert empty column names/rownames to unique column names in `knitr::kable()`
#'
#' In `knitr::kable()` tables, any rownames are preserved in the kable.
#' This returns an empty column name, which cannot be coerced to a tibble_object.
#'
#' This function applies unique column names (with a warning) to such cases.
#'
#' @param x A partially coerced html_table converted from a `knitr::kable`.
#'
#' @return A formatted dataframe
#' @noRd
kable_colnames <- function(x, prefix = "col") {
  if (!is.data.frame(x)) {
    stop("`fix_empty_colnames()` expects a data frame.")
  }

  if (is.null(names(x))) {
    names(x) <- paste0(prefix, seq_len(ncol(x)))
    warning("All column names were missing and have been replaced with: ",
            paste(names(x), collapse = ", "))
  } else if (any(names(x) == "")) {
    new_names <- names(x)
    empty_idx <- which(new_names == "")
    for (i in seq_along(empty_idx)) {
      col_pos <- empty_idx[i]
      new_name <- make.unique(c(new_names, paste0(prefix, col_pos)))[length(new_names) + 1]
      warning(paste0(sprintf("Row names have been detected in column %d and have been renamed to '%s'.", col_pos, new_name),
                     "\n\nTo silence this warning, please consider applying `tibble::rownames_to_column()` ahead of `knitr::kable()` coersion."))
      new_names[col_pos] <- new_name
    }
    names(x) <- new_names
  }

  x
}

#' Re-wrap date-like variables to show on one line
#'
#' For any "date" object in a dataframe, replace "-" with "\u2011"
#'
#' @param x A tibble or dataframe.
#' @param date_fix Logical denoting whether to reformulate date object or not.
#'
#' @return A formatted dataframe
#' @noRd
date_format <- function(x, date_fix, rep_char = "\u2011"){
  if (date_fix == TRUE){
    if (any(class(x) %in% c("data.frame"))){
      x %>%
        dplyr::mutate(dplyr::across(tidyselect::where(~is.character(.) || inherits(., "Date")),
                                    ~gsub("-", rep_char, as.character(.))))
    } else if (any(class(x) %in% c("gtsummary"))){
      x %>%
        gtsummary::modify_table_body(~dplyr::mutate(.x,
                                                    dplyr::across(dplyr::starts_with("stat_"),
                                                                  ~ gsub("-", rep_char, .x))))
    }
  } else if (date_fix == FALSE){
    x
  }
}


#' Get number of body rows for various table types
#'
#' @param x A table-like object
#'
#' @return Number of rows in table body
#' @noRd
get_num_body_rows <- function(x) {
  # first, coerce table to standard flextable
  x <- table_coerce(x, date_fix=FALSE)
  return(nrow(x$body$dataset))
}


#' Validate and fallback font family
#'
#' Checks whether the specified font is available on the system. If not,
#' returns a fallback font ("sans").
#'
#' @param font_family A character string specifying a font name
#' @param fallback_family Fallback font in case specified font not available on the system (default "sans").
#'
#' @return A character string of the validated or fallback font
#' @noRd
check_font_family <- function(font_family, fallback_family) {
  # Get all available system font families
  installed <- unique(systemfonts::system_fonts()$family)

  if (font_family %in% installed) {
    return(font_family)
  } else {
    warning(sprintf("Font '%s' not found; falling back to '%s'.", font_family, fallback_family))
    return(fallback_family)
  }
}


#' Convert any colour input into a standard hex code
#'
#' Returns the equivalent hex code for any valid colour represented by a character in any format.
#'
#' @param colour A colour represented by any of the following formats:
#' \itemize{
#'   \item Named colours: "red", "skyblue" (including The Kids colours, e.g. "saffron")
#'   \item Hex codes: "#FF0000" or "#ff0000"
#'   \item Possibly factors: factor("Red")
#'   \item Possibly mixed-case strings: "Red", "SkyBlue"
#' }
#'
#' @return An rgb hex code
#' @noRd
colour_to_hex <- function(colour) {

  if (is.null(colour)) colour <- 'transparent'
  colour <- as.character(colour)

  if (tolower(colour) %in% tolower(names(thekidsbiostats::thekids_colours))) {
    colour <- thekidsbiostats::thekids_colours[[tolower(colour)]]
  }

  tryCatch({
    rgb_matrix <- grDevices::col2rgb(colour)  # returns 3 x n matrix
    hex_code <- grDevices::rgb(
      rgb_matrix[1, ],
      rgb_matrix[2, ],
      rgb_matrix[3, ],
      maxColorValue = 255
    )
  }, error = function(e) {
    stop(
      sprintf("Invalid colour value: '%s'.\nPlease provide a valid colour name, hex code or choose from the following:\n %s",
              colour, paste(shQuote(tolower(names(thekidsbiostats::thekids_palettes$primary))), collapse = ", ")),
      call. = FALSE
    )
  })

  return(hex_code)
}


#' Determines if text colour should be light or dark.
#'
#' Based on the relative luminance of the background colour, returns either
#' white or black as the most appropriate text colour.
#'
#' @param bg Character or Hex code representing the background colour
#'
#' @return An rgb hex code colour of either 'black' or 'white'
#' @noRd
get_text_colour <- function(bg) {
  rgb <- grDevices::col2rgb(bg)
  brightness <- (rgb[1, ] * 299 + rgb[2, ] * 587 + rgb[3, ] * 114) / 1000
  unname(ifelse(brightness > 128, "#000000", "#FFFFFF"))
}

#' Resolve padding into its four sides
#'
#' `padding` follows CSS shorthand: 1 value = all sides; 2 = vertical,
#' horizontal; 3 = top, horizontal, bottom; 4 = top, right, bottom, left.
#' A side-specific value overrides that side of `padding`. It is an error only
#' when the user supplied a multi-value `padding` themselves; a multi-value
#' default can be overridden one side at a time.
#'
#' @param padding Numeric vector of length 1 to 4, or a list of such values. An unnamed
#'   list is read in CSS order. A named list must name top, right, bottom and left,
#'   in any order.
#' @param top,right,bottom,left Optional single values for one side
#' @param supplied Whether the user supplied `padding` (rather than the default)
#'
#' @return A named list: top, right, bottom, left
#' @noRd
resolve_padding <- function(padding, top = NULL, right = NULL,
                            bottom = NULL, left = NULL, supplied = TRUE) {
  if (is.list(padding)) {
    if (!is.null(names(padding)) && any(nzchar(names(padding)))) {
      sides <- c("top", "right", "bottom", "left")
      if (length(padding) != 4 || !setequal(names(padding), sides)) {
        stop("A named `padding` list must have exactly the names top, right, bottom and left.",
             call. = FALSE)
      }
      padding <- padding[sides]
    }
    padding <- unlist(padding, use.names = FALSE)
  }
  if (!is.numeric(padding) || !length(padding) %in% 1:4 ||
      anyNA(padding) || any(padding < 0)) {
    stop("`padding` must be 1 to 4 non-negative numbers ",
         "(top, right, bottom, left).", call. = FALSE)
  }

  # Which supplied value each side takes, by number of values (CSS rules)
  idx <- switch(length(padding),
                c(1, 1, 1, 1),
                c(1, 2, 1, 2),
                c(1, 2, 3, 2),
                c(1, 2, 3, 4))
  sides <- as.list(padding[idx])
  names(sides) <- c("top", "right", "bottom", "left")

  overrides <- Filter(Negate(is.null),
                      list(top = top, right = right, bottom = bottom, left = left))

  if (supplied && length(overrides) > 0 && length(padding) > 1) {
    stop("`padding` has ", length(padding), " values, so it already sets every side. ",
         "Remove ", paste0("`padding_", names(overrides), "`", collapse = ", "),
         " or give `padding` a single value.", call. = FALSE)
  }

  for (side in names(overrides)) {
    v <- overrides[[side]]
    if (!is.numeric(v) || length(v) != 1 || is.na(v) || v < 0) {
      stop("`padding_", side, "` must be a single non-negative number.",
           call. = FALSE)
    }
    sides[[side]] <- v
  }

  sides
}


#' Resolve header padding into top and bottom
#'
#' @param padding_header Numeric vector: one value for top and bottom, or
#'   `c(top, bottom)`
#'
#' @return A named list: top, bottom
#' @noRd
resolve_header_padding <- function(padding_header) {
  if (!is.numeric(padding_header) || !length(padding_header) %in% 1:2 ||
      anyNA(padding_header) || any(padding_header < 0)) {
    stop("`padding_header` must be 1 or 2 non-negative numbers (top, bottom).",
         call. = FALSE)
  }
  list(top = padding_header[1], bottom = padding_header[length(padding_header)])
}


#' Apply cell padding after coercion
#'
#' Left padding is added to each cell's existing value, so indentation created
#' during coercion (e.g. gtsummary level rows) is kept. Right, top and bottom
#' padding carry no structure, so they are set on every cell. If `header` is
#' given, its top and bottom then replace those of the header rows.
#'
#' @param ft A flextable
#' @param pads Named list from resolve_padding()
#' @param header Optional named list from resolve_header_padding()
#'
#' @return A flextable
#' @noRd
apply_padding <- function(ft, pads, header = NULL) {
  ft <- flextable::padding(ft,
                           padding.top    = pads$top,
                           padding.right  = pads$right,
                           padding.bottom = pads$bottom,
                           part = "all")
  if (!is.null(header)) {
    ft <- flextable::padding(ft,
                             padding.top    = header$top,
                             padding.bottom = header$bottom,
                             part = "header")
  }
  shift_padding_left(ft, pads$left)
}


#' Add a constant to the left padding of every cell
#'
#' Shifts all cells by the same amount, so any relative indentation already
#' in the table (e.g. gtsummary level rows) is preserved.
#'
#' @param ft A flextable
#' @param shift Amount (pt) to add to each cell's left padding
#'
#' @return A flextable
#' @noRd
shift_padding_left <- function(ft, shift) {
  if (is.null(shift) || shift == 0) return(ft)

  pars <- flextable::information_data_paragraph(ft)
  groups <- unique(pars[, c(".part", ".col_id", "padding.left")])

  for (k in seq_len(nrow(groups))) {
    g <- groups[k, ]
    rows <- pars$.row_id[pars$.part == g$.part &
                         pars$.col_id == g$.col_id &
                         pars$padding.left == g$padding.left]
    ft <- flextable::padding(ft,
                             i = rows,
                             j = as.character(g$.col_id),
                             padding.left = g$padding.left + shift,
                             part = as.character(g$.part))
  }
  ft
}
