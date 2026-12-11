#' @importFrom rlang %||%
NULL

.onLoad <- function(libname, pkgname) {
  # Vector of packages to attach
  pkgs <- c("tidyverse", "gtsummary", "flextable")

  # Attach packages quietly
  suppressPackageStartupMessages(
    lapply(pkgs, function(p) library(p, character.only = TRUE))
  )

  # Re-register any Barlow files already downloaded (quick, no network)
  barlow_register()

  # Check for Barlow without downloading anything; prompt the user if missing
  if (!barlow_available()) {
    packageStartupMessage(
      "The Barlow font is not installed. To install it once, run:\n",
      "  thekidsbiostats::install_barlow()"
    )
  }
}
