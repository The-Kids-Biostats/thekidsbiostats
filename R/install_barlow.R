#' Barlow font helpers
#'
#' `install_barlow()` downloads the Barlow font from Google Fonts into the
#' package's per-user data folder and registers it for the current session.
#' It only needs to be run once per computer. `barlow_available()` checks
#' whether Barlow is already installed or downloaded, without touching the
#' internet.
#'
#' @param dir Folder to store the downloaded font files. Defaults to a
#'   per-user data folder for `thekidsbiostats`.
#'
#' @return `install_barlow()` returns `TRUE` invisibly on success and `FALSE`
#'   otherwise. `barlow_available()` returns `TRUE` or `FALSE`.
#' @export
#' @examples
#' \dontrun{
#' install_barlow()
#' }
install_barlow <- function(dir = barlow_dir()) {
  if (barlow_installed()) {
    message("Barlow is already installed.")
    return(invisible(TRUE))
  }

  ok <- systemfonts::get_from_google_fonts("Barlow", dir = dir)

  if (isTRUE(ok)) {
    message("Barlow installed. Restart R to use it in all plots and tables.")
  } else {
    warning(
      "Could not download Barlow. Check your internet connection, or install ",
      "it manually from https://fonts.google.com/specimen/Barlow",
      call. = FALSE
    )
  }
  invisible(isTRUE(ok))
}

#' @rdname install_barlow
#' @export
barlow_available <- function() {
  barlow_installed() || length(barlow_files()) > 0
}

# Internal helpers ----

# Folder where install_barlow() stores font files
barlow_dir <- function() {
  file.path(tools::R_user_dir("thekidsbiostats", "data"), "fonts")
}

# Font files previously downloaded by install_barlow()
barlow_files <- function() {
  list.files(
    barlow_dir(),
    pattern = "\\.ttf$",
    ignore.case = TRUE,
    full.names = TRUE
  )
}

# TRUE if Barlow is installed system-wide or for the current user
barlow_installed <- function() {
  "Barlow" %in% systemfonts::system_fonts()$family
}

# Register previously downloaded Barlow files with systemfonts (no network)
barlow_register <- function() {
  files <- barlow_files()
  if (length(files) > 0 && !barlow_installed()) {
    try(systemfonts::register_font(files), silent = TRUE)
  }
  invisible(files)
}

# Register Barlow with sysfonts so showtext can draw it in plots and reports.
# Uses the local file (no download) once Barlow is installed or downloaded.
barlow_sysfont <- function() {
  if ("Barlow" %in% sysfonts::font_families()) {
    return(invisible(TRUE))
  }

  if (!barlow_available() && !isTRUE(install_barlow())) {
    return(invisible(FALSE))
  }

  sf <- systemfonts::system_fonts()
  sf <- sf[sf$family == "Barlow" & !sf$italic, , drop = FALSE]
  regular <- sf$path[sf$style == "Regular"][1]
  bold <- sf$path[sf$style == "Bold"][1]

  if (is.na(regular)) {
    regular <- grep("Barlow-regular\\.ttf$", barlow_files(), value = TRUE)[1]
    bold <- grep("Barlow-700\\.ttf$", barlow_files(), value = TRUE)[1]
  }
  if (is.na(regular)) {
    return(invisible(FALSE))
  }

  sysfonts::font_add(
    family = "Barlow",
    regular = regular,
    bold = if (is.na(bold)) NULL else bold
  )
  invisible(TRUE)
}
