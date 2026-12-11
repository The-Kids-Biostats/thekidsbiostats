# thekidsbiostats [](https://the-kids-biostats.github.io/thekidsbiostats/)

[![name status
badge](https://the-kids-biostats.r-universe.dev/badges/:name)](https://the-kids-biostats.r-universe.dev/)
[![thekidsbiostats status
badge](https://the-kids-biostats.r-universe.dev/thekidsbiostats/badges/version)](https://the-kids-biostats.r-universe.dev/thekidsbiostats)
![R-CMD-check](https://github.com/The-Kids-Biostats/thekidsbiostats/actions/workflows/R-CMD-check.yaml/badge.svg)[![Codecov
test
coverage](https://codecov.io/gh/The-Kids-Biostats/thekidsbiostats/graph/badge.svg)](https://app.codecov.io/gh/The-Kids-Biostats/thekidsbiostats)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.17240567.svg)](https://doi.org/10.5281/zenodo.17240567)

This package contains formatting templates and a suite of helper
functions used and developed by the Biostatistics team at The Kids
Research Institute Australia.

# Getting started

## Installing the package

The Kids Research Institute Australia biostats package can be installed
from the R-universe with the following:

``` R
install.packages("thekidsbiostats", repos = "https://the-kids-biostats.r-universe.dev", dependencies = TRUE)
```

Alternatively, the package can be installed directly from GitHub via
`remotes`:

``` R
remotes::install_github("The-Kids-Biostats/thekidsbiostats", build_vignettes = TRUE, dependencies = TRUE)
```

## Registering fonts

All templates and themes in this package use the “Barlow” font family
which is not installed by default on many machines. It can be installed
here:

- <https://fonts.google.com/specimen/Barlow>
- <https://fonts.google.com/specimen/Barlow+Semi+Condensed>

Or by running:

``` R
thekidsbiostats::install_barlow()
```

This downloads Barlow from Google Fonts once and stores it on your
computer, so you only need to do it once per machine. You can check
whether it is available with
[`thekidsbiostats::barlow_available()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/install_barlow.md).

- [`thekids_table()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/thekids_table.md)
  requires the font to be installed at a system level, else a default
  font family will be applied (sans).
- [`theme_thekids()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/thekids_theme.md)
  and Quarto reports use the installed font. If it is missing, they will
  download it once automatically.

## Accessing vignettes

At the moment, vignettes exist for:

- Data manipulation functions (`data_manipulations`)
- Cleaning Columns (`cleaning_columns`)
- Model output functions (`model_output`)
- Project workflow functions (`project_workflow`)
- “The Kids” theming functions (`thekids_theming`)
- Miscellaneous functions (`miscellaneous`)

Accessing these vignettes can be done two ways:

1.  Via the [package
    website](https://the-kids-biostats.github.io/thekidsbiostats/).
2.  Using `vignette(package = "thekidsbiostats")`
    - Opens vignette via web browser.
3.  Using `vignette(x, package = "thekidsbiostats")` where x is the
    vignette name
    - Opens the vignette in the “Help” tab of RStudio or Positron.

# Using the package

See
[here](https://the-kids-biostats.github.io/posts/2025-01-23_thekids_package/thekids_package.html)
for a broad walkthrough of the package and its functionalities.

## Workflow creation

To make use of our project structure templates for a new project, follow
the following steps:

1.  Open RStudio or Positron.
2.  Navigate to the “Create New Project” addin, or run
    [`thekidsbiostats::create_project_addin()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/create_project_addin.md).
    - These functionalities contain various parameters to tweak how you
      would like to initialise your project structure which can be read
      in the documentation.
    - Branded Quarto templates can be quickly created within the “Create
      Project” addin, directly via the “Create Report Template” addin or
      by running
      [`thekidsbiostats::create_template_addin()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/create_template_addin.md).
      - Either `.html` or `.docx` templates can be created.

## Theming

Using functions that automatically apply a set of formatting options to
plots and tables saves time, allowing us to focus on the analysis and
interpretation.

- Formatting tables:

`` {r} ... |> `thekids_table()` ``

- Formatting plots:

`` {r} ... `thekids_theme()` + `scale_colour_thekids()` + `scale_fill_thekids()` ``

### The Kids Colours

The Institute’s colours are stored in the `thekids_colours` object. Each
main colour can be accessed by name, and each has a 50% tint (`_50`) and
a 10% tint (`_10`) variant.

``` r

names(thekids_colours)
thekids_colours$teal
thekids_colours$saffron_50
thekids_colours$midnightblue_10
```

The Kids palette can be visualised using the function:
[`thekids_showpalette()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/thekids_showpalette.md)

![The Kids colour palette](reference/figures/thekids_palette.png)

The Kids colour palette

## Helper functions

The helper functions are grouped below by the part of the analysis they
support. The full list, with arguments and examples, is in the [function
reference](https://the-kids-biostats.github.io/thekidsbiostats/reference/index.html).

### Project setup

- [`create_project()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/create_project.md)
  sets up a standard project folder structure, and
- [`create_template()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/create_template.md)
  creates a branded Quarto report template.

### Cleaning and labelling data

- [`make_column_dict()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/make_column_dict.md)
  and
  [`update_columns()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/update_columns.md)
  rename columns and attach labels from a dictionary, and
  [`relabel_columns()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/relabel_columns.md)
  adds labels to columns that already have their names.
- [`fct_case_when()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/fct_case_when.md)
  works like
  [`dplyr::case_when()`](https://dplyr.tidyverse.org/reference/case-and-replace-when.html),
  but returns an ordered factor.
- [`clean_REDCap()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/clean_REDCap.md)
  applies factor levels and column types from a REDCap data dictionary.

### Modelling and reporting results

- [`thekids_model()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/thekids_model.md)
  fits a linear, negative binomial or quantile regression model and
  passes it to
  [`thekids_model_output()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/thekids_model_output.md),
  which produces standard output.
- [`round_vec()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/round_vec.md)
  and
  [`round_df()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/round_df.md)
  round numbers while keeping trailing zeros, so reported values line
  up.

### Plots and tables

- [`theme_thekids()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/thekids_theme.md)
  (or
  [`thekids_theme()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/thekids_theme.md))
  applies the Institute’s theme to ggplot2 plots,

- [`scale_colour_thekids()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/scale_thekids.md)
  and
  [`scale_fill_thekids()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/scale_thekids.md)
  supply its colour palettes.

- `thekids_colours$...` is a named list for accessing The Kids colours.

- [`thekids_save()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/thekids_save.md)
  saves plots at standard sizes.

- [`thekids_table()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/thekids_table.md)
  formats data frames, gtsummary tables and kable output as a flextable.

- [`modify_labels()`](https://the-kids-biostats.github.io/thekidsbiostats/reference/modify_labels.md)
  styles the label cells of a flextable table.

### Addins

Addins for RStudio and Positron insert Quarto callouts, margins and
model tabsets, and open the project and template builders. Access these
from the Rstudio Addins menu or in Positron by opening the Command
Palette (Ctrl+Shift+P on Windows/Linux, Cmd+Shift+P on macOS) and run
**R: Run RStudio Addin**\`.
