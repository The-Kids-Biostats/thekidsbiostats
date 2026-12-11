#' The Kids themed table output
#'
#' A function that accepts tabular data, in a range of formats, and outputs an object of class `flextable()` (intended) for display in html and word documents.
#'
#' The purpose of this function is easily coerce many different table structures in a consistent format (look and feel), with The Kids branding applied, that ultimately will look nice in either an html or word output.
#'
#' Default settings produce a relatively compact table, to avoid reports becoming excessively lengthy.
#'
#' The output can be piped (`%>%`) into further `flextable()` functions for advance customisation of the appearance.
#'
#' Currently the function works well with input in the form of data frames, tibbles, dplyr pipes (think `summarise()`), `gtsummary`, and `kable` outputs.
#'
#' @details
#' For a more thorough example, see the [vignette](https://the-kids-biostats.github.io/thekidsbiostats/articles/thekids_theming.html).
#'
#'
#' @note
#' Errors may be encountered if the input to the function (kable/gtsummary/flextable) has already received a lot of processing (merging cells, aesthetic changes). The intention is that these things would occur after running `thekids_table()`.
#'
#' Font family must be installed at a system level, otherwise the default ("sans") will be applied.
#'
#' Pre-specified formatting applied to 'flextable' objects (ahead of `thekids_table()`) may not carry over as expected. Please consider using `thekids_table() `in place of an explicit `flextable()` call, because our function already coerces the table to a flextable object.
#'
#' @param x a table, typically a data.frame, tibble, or output from gtsummary.
#' @param fontsize the font size for text in the body of the table, defaults to 10 (passed through to set_flextable_defaults).
#' @param fontsize_header the font size for text in the header of the table, defaults to 11.
#' @param line_spacing line spacing for the table, defaults to 1 (passed through to set_flextable_defaults).
#'   Values above 1 add space below each line of text (as in Word), so use
#'   `padding` for space around the text in a cell.
#' @param padding cell padding in points, defaults to `c(2, 10)`: 2 above and
#'   below the text in body rows, and 10 on the left and right. A single value
#'   applies to all four sides. As in CSS, 2 to 4 values can be given:
#'   `c(vertical, horizontal)`, `c(top, horizontal, bottom)` or
#'   `c(top, right, bottom, left)`. Left and right padding also apply to the
#'   header, so header text lines up with its column; the header's top and
#'   bottom padding are set by `padding_header`.
#' @param colour a named colour, hex code or one of the colours from The Kids palette, see \link{thekids_colours} for available colour names.
#' @param zebra controls alternating highlighting of rows, logical or integer (defaults to `FALSE`);
#'  if TRUE, alternate each row's background with `colour`;
#'  if an integer, alternate row blocks of this size are highlighted;
#'  if negative, this will invert the sequence of highlighted blocks;
#'  (defaults to `FALSE`)
#' @param highlight A numeric vector indicating which rows to highlight.
#'   Defaults to `NULL`, meaning no rows are highlighted.
#' @param highlight_colour Colour used when highlighting rows for both `highlight` and `zebra`. If `NULL`,
#'   a 50% tint of the main `colour` argument is used.
#' @param font_family string containing the font family to apply to the table. Default "Barlow".
#' @param fallback_font_family fallback font family if `font_family` is does not exist. Default is "sans".
#' @param date_fix re-wraps date objects to strictly occupy one line, instead of splitting (defaults to `TRUE`).
#' @param padding_top,padding_right,padding_bottom,padding_left padding for one
#'   side, overriding that side of `padding` (including the default). Cannot be
#'   combined with a multi-value `padding` that you supply yourself. Top and
#'   bottom apply to body and footer rows (see `padding_header` for the header).
#'   Left padding is added to any indentation already in the input (e.g.
#'   gtsummary level rows). `padding.left` etc. are also accepted.
#' @param padding_header top and bottom padding of the header rows, defaults to 5.
#'   One value for both, or `c(top, bottom)`. `padding.header` is also accepted.
#' @param ... other parameters passed through to \code{\link[flextable]{set_flextable_defaults}}.
#'
#' @return a flextable class object that will display in both html and word output
#'
#' @import tidyverse flextable
#'
#' @examples
#'
#' \dontrun{
#'
#' head(mtcars, 10) %>%
#'   thekids_table(colour = "Saffron")
#'
#'
#' mtcars %>%
#'   select(cyl, mpg, hp, wt, gear) %>%
#'   group_by(cyl, gear) %>%
#'   summarise(mean_mpg = mean(mpg),
#'             mean_hp = mean(hp),
#'             mean_wt = mean(wt)) %>%
#'   thekids_table(colour = "CelestialBlue", highlight = c(4:6),
#'                 padding.left = 20, padding.right = 20)

#' }
#'
#' @export
#'

thekids_table <- function(x,
                          fontsize = 10,
                          fontsize_header = 11,
                          line_spacing = 1,
                          padding = c(2, 10),
                          colour = "midnightblue",
                          highlight = NULL,
                          highlight_colour = NULL,
                          zebra = FALSE,
                          font_family = "Barlow",
                          fallback_font_family = "sans",
                          date_fix = TRUE,
                          padding_top = NULL,
                          padding_right = NULL,
                          padding_bottom = NULL,
                          padding_left = NULL,
                          padding_header = 5,
                          ...) {

  args <- list(...)

  # Deprecation checks
  if ("line.spacing" %in% names(args)) {
    lifecycle::deprecate_warn(
      when="2.0.0", what="thekids_table(line.spacing)",
      details = "`line.spacing` will be replaced with `line_spacing` to match flextable::set_flextable_defaults()."
    )
  }
  
  # Check font family availability
  font_family <- check_font_family(font_family = font_family,
                                   fallback_family = fallback_font_family)

  # Standardise argument aliasing
  call <- match.call()
  std_call <- standardise_args(
    call, 
    alias_map = c(
      "color" = "colour",
      "gray" = "grey",
      "background.color" = "background_colour",
      "background.colour" = "background_colour",
      "font.size" = "fontsize",
      "font.size.header" = "fontsize_header",
      "fontsize.header" = "fontsize_header",
      "line.spacing" = "line_spacing",
      "padding." = "padding_"
    )
  )

  if (!identical(names(call), names(std_call))) {
    return(eval(std_call, parent.frame()))
  }
  
  # Standardise the colour inputs
  colour <- colour_to_hex(colour)
  
  background_colour <- args$background_colour
  args$background_colour <- NULL
  background_colour <- colour_to_hex(background_colour)
  
  if (is.null(highlight_colour)) {  # Get the highlight colour if not given
    rgb_colour <- grDevices::col2rgb(colour)
    rgb_tinted <- (1 - 0.5) * rgb_colour + 0.5 * grDevices::col2rgb('white')
    highlight_colour <- grDevices::rgb(
      rgb_tinted[1, ],
      rgb_tinted[2, ],
      rgb_tinted[3, ],
      maxColorValue = 255
    )
  } else {
    highlight_colour <- colour_to_hex(highlight_colour)
  }

  # Check zebra vs highlight
  if (zebra && !is.null(highlight)) {
    stop("Cannot use both zebra striping and highlight rows. Choose one.")
  }

  # Resolve padding into its four sides (before any defaults are changed)
  pads <- resolve_padding(padding,
                          top      = padding_top,
                          right    = padding_right,
                          bottom   = padding_bottom,
                          left     = padding_left,
                          supplied = !missing(padding))
  header_pads <- resolve_header_padding(padding_header)

  # Check if x is already class flextable
  if (inherits(x, "flextable")) {
    warning("Object of class 'flextable' detected. Please note that some flextable formatting may not carry over as expected.\n\nPlease consider applying `thekids_table()` in place of `flextable()` call in your workflow.")
  }

  # Save *existing* flextable defaults so they can be restored at the end
  old_defaults <- flextable::get_flextable_defaults()

  # Ensure these existing defaults are reset on any exit
  #on.exit(flextable::init_flextable_defaults(), add = TRUE) ## This works! But resets to package default options on exit
  on.exit(do.call(flextable::set_flextable_defaults, old_defaults),
          add = TRUE)

  # Rows to highlight when zebra is given as a block size
  if (is.numeric(zebra) && zebra == as.integer(zebra)) {
    if (zebra == 0) {
      stop("zebra must be non-zero.")
    }
    pattern <- if (zebra > 0) c(FALSE, TRUE) else c(TRUE, FALSE)
    n_rows <- get_num_body_rows(x)
    if (abs(zebra) >= n_rows) {
      warning("The 'zebra' value is greater than or equal to the number of body rows; highlighting may not work as intended.")
    }
    highlight <- which(rep(rep(pattern, each = abs(zebra)), length.out = n_rows))
  }

  # Pick the theme
  theme_fun <- if (isTRUE(zebra)) {
    function(y) {
      table_zebra(y,
                  colour = colour,
                  highlight_colour = highlight_colour,
                  background_colour = background_colour)
    }
  } else if (!is.null(highlight)) {
    function(y) {
      table_highlight(y,
                      colour = colour,
                      highlight = highlight,
                      highlight_colour = highlight_colour,
                      background_colour = background_colour)
    }
  } else {
    function(y) {
      table_non_zebra(y,
                      colour = colour,
                      background_colour = background_colour)
    }
  }

  # NOW set the flextable defaults (restored on exit).
  # Padding is 0 here and applied after coercion (see apply_padding()), so
  # indentation added during coercion (e.g. gtsummary level rows) is kept.
  # Values supplied through `...` override these.
  defaults <- list(font.family  = font_family,
                   font.size    = fontsize,
                   theme_fun    = theme_fun,
                   line_spacing = line_spacing,
                   padding      = 0,
                   big.mark     = "",
                   table.layout = "autofit")
  if (length(args) > 0) {
    defaults[names(args)] <- args
  }
  do.call(flextable::set_flextable_defaults, defaults)

  # Coerce x to flextable
  ## amended flextable defaults will be applied within function environment
  table_out <- table_coerce(x, date_fix = date_fix)

  # Apply padding. Left padding is added to any indentation created during
  # coercion; flextable inputs keep their own padding.
  if (!inherits(x, "flextable")) {
    table_out <- apply_padding(table_out, pads, header = header_pads)
  }

  table_out <- table_out %>%
    flextable::fontsize(size = fontsize_header, part = "header") %>%
    flextable::color(color = get_text_colour(colour), part = "header") %>%
    flextable::color(color = "#111921", part = "body") %>%
    flextable::hline_top(part = "all") %>%
    flextable::hline_bottom() %>%
    flextable::autofit()

  return(table_out)

}
