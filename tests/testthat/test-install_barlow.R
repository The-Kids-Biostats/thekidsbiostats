library(testthat)
library(mockery)

test_that("barlow_available is TRUE when Barlow is installed system-wide", {
  stub(barlow_available, "barlow_installed", function() TRUE)
  stub(barlow_available, "barlow_files", function() character(0))

  expect_true(barlow_available())
})

test_that("barlow_available is TRUE when downloaded files exist but Barlow is not registered", {
  stub(barlow_available, "barlow_installed", function() FALSE)
  stub(barlow_available, "barlow_files", function() "Barlow-regular.ttf")

  expect_true(barlow_available())
})

test_that("barlow_available is FALSE when Barlow is missing", {
  stub(barlow_available, "barlow_installed", function() FALSE)
  stub(barlow_available, "barlow_files", function() character(0))

  expect_false(barlow_available())
})

test_that("install_barlow does nothing and skips download when Barlow is already installed", {
  download_mock <- mockery::mock(TRUE)
  stub(install_barlow, "barlow_installed", function() TRUE)
  stub(install_barlow, "systemfonts::get_from_google_fonts", download_mock)

  expect_message(res <- install_barlow(), "already installed")
  expect_true(res)
  expect_called(download_mock, 0)
})

test_that("install_barlow downloads to the given folder when Barlow is missing", {
  download_mock <- mockery::mock(TRUE)
  stub(install_barlow, "barlow_installed", function() FALSE)
  stub(install_barlow, "systemfonts::get_from_google_fonts", download_mock)

  expect_message(res <- install_barlow(dir = "some/dir"), "Barlow installed")
  expect_true(res)
  expect_called(download_mock, 1)
  expect_args(download_mock, 1, "Barlow", dir = "some/dir")
})

test_that("install_barlow warns and returns FALSE when the download fails", {
  stub(install_barlow, "barlow_installed", function() FALSE)
  stub(install_barlow, "systemfonts::get_from_google_fonts", function(...) FALSE)

  expect_warning(
    res <- install_barlow(dir = tempfile()),
    "Could not download Barlow"
  )
  expect_false(res)
})

test_that("barlow_register registers downloaded files when Barlow is not installed", {
  register_mock <- mockery::mock(TRUE)
  stub(barlow_register, "barlow_files", function() "Barlow-regular.ttf")
  stub(barlow_register, "barlow_installed", function() FALSE)
  stub(barlow_register, "systemfonts::register_font", register_mock)

  barlow_register()
  expect_called(register_mock, 1)
})

test_that("barlow_register does nothing when Barlow is already installed", {
  register_mock <- mockery::mock(TRUE)
  stub(barlow_register, "barlow_files", function() "Barlow-regular.ttf")
  stub(barlow_register, "barlow_installed", function() TRUE)
  stub(barlow_register, "systemfonts::register_font", register_mock)

  barlow_register()
  expect_called(register_mock, 0)
})

test_that("barlow_sysfont skips registration when Barlow is already in sysfonts", {
  add_mock <- mockery::mock(TRUE)
  stub(barlow_sysfont, "sysfonts::font_families", function() c("Barlow", "Roboto"))
  stub(barlow_sysfont, "sysfonts::font_add", add_mock)

  expect_true(barlow_sysfont())
  expect_called(add_mock, 0)
})

test_that("barlow_sysfont returns FALSE when Barlow is missing and cannot be installed", {
  add_mock <- mockery::mock(TRUE)
  stub(barlow_sysfont, "sysfonts::font_families", function() character(0))
  stub(barlow_sysfont, "barlow_available", function() FALSE)
  stub(barlow_sysfont, "install_barlow", function(...) FALSE)
  stub(barlow_sysfont, "sysfonts::font_add", add_mock)

  expect_false(suppressWarnings(barlow_sysfont()))
  expect_called(add_mock, 0)
})
