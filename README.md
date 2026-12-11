<!-- README.md is generated from README.Rmd. Please edit that file -->

# thekidsbiostats <a href="https://the-kids-biostats.github.io/thekidsbiostats/"></a>

[![name status
badge](https://the-kids-biostats.r-universe.dev/badges/:name)](https://the-kids-biostats.r-universe.dev/)
[![thekidsbiostats status
badge](https://the-kids-biostats.r-universe.dev/thekidsbiostats/badges/version)](https://the-kids-biostats.r-universe.dev/thekidsbiostats)
![R-CMD-check](https://github.com/The-Kids-Biostats/thekidsbiostats/actions/workflows/R-CMD-check.yaml/badge.svg)
[![Codecov test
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

    install.packages("thekidsbiostats", repos = "https://the-kids-biostats.r-universe.dev", dependencies = TRUE)

Alternatively, the package can be installed directly from GitHub via `remotes`:

    remotes::install_github("The-Kids-Biostats/thekidsbiostats", build_vignettes = TRUE, dependencies = TRUE)

## Registering fonts

All templates and themes in this package use the “Barlow” font family
which is not installed by default on many machines. It can be installed
here:

- [https://fonts.google.com/specimen/Barlow](https://fonts.google.com/specimen/Barlow)
- [https://fonts.google.com/specimen/Barlow+Semi+Condensed](https://fonts.google.com/specimen/Barlow+Semi+Condensed)

Or by running:

    thekidsbiostats::install_barlow()

This downloads Barlow from Google Fonts once and stores it on your
computer, so you only need to do it once per machine. You can check
whether it is available with `thekidsbiostats::barlow_available()`.

- `thekids_table()` requires the font to be installed at a system level,
  else a default font family will be applied (sans).
- `theme_thekids()` and Quarto reports use the installed font. If it is
  missing, they will download it once automatically.

## Accessing vignettes

At the moment, vignettes exist for:

- Data manipulation functions (`data_manipulations`)
- Cleaning Columns (`cleaning_columns`)
- Model output functions (`model_output`)
- Project workflow functions (`project_workflow`)
- “The Kids” theming functions (`thekids_theming`)
- Miscellaneous functions (`miscellaneous`)

Accessing these vignettes can be done two ways:

1) Via the [package
   website](https://the-kids-biostats.github.io/thekidsbiostats/).
2) Using `vignette(package = "thekidsbiostats")`
   - Opens vignette via web browser.
3) Using `vignette(x, package = "thekidsbiostats")` where x is the
   vignette name
   - Opens the vignette in the “Help” tab of RStudio or Positron.

# Using the package

See
[here](https://the-kids-biostats.github.io/posts/2025-01-23_thekids_package/thekids_package.html)
for a broad walkthrough of the package and its functionalities.

## Workflow creation

To make use of our project structure templates for a new project, follow
the following steps:

1. Open RStudio or Positron.
2. Navigate to the “Create New Project” addin, or run
   `thekidsbiostats::create_project_addin()`.
   - These functionalities contain various parameters to tweak how you
     would like to initialise your project structure which can be read in
     the documentation.
   - Branded Quarto templates can be quickly created within the “Create
     Project” addin, directly via the “Create Report Template” addin or
     by running `thekidsbiostats::create_template_addin()`.
     - Either `.html` or `.docx` templates can be created.

## Theming

Using functions that automatically apply a set of formatting options to
plots and tables saves time, allowing us to focus on the analysis and
interpretation.

- Formatting tables:

```{r}
...
   |> `thekids_table()`
```

- Formatting plots:

```{r}
...
    `thekids_theme()` +
    `scale_colour_thekids()` +
    `scale_fill_thekids()`
```

### The Kids Colours

The Institute's colours are stored in the `thekids_colours` object. Each main colour can be accessed by name, and each has a 50% tint (`_50`) and a 10% tint (`_10`) variant.

```r
names(thekids_colours)
thekids_colours$teal
thekids_colours$saffron_50
thekids_colours$midnightblue_10

```

The Kids palette can be visualised using the function: `thekids_showpalette()`

![The Kids colour palette](man/figures/thekids_palette.png)

## Helper functions

The helper functions are grouped below by the part of the analysis they support. The full list, with arguments and examples, is in the [function reference](https://the-kids-biostats.github.io/thekidsbiostats/reference/index.html).

### Project setup

- `create_project()` sets up a standard project folder structure, and
- `create_template()` creates a branded Quarto report template.

### Cleaning and labelling data

- `make_column_dict()` and `update_columns()` rename columns and attach labels from a dictionary, and `relabel_columns()` adds labels to columns that already have their names.
- `fct_case_when()` works like `dplyr::case_when()`, but returns an ordered factor.
- `clean_REDCap()` applies factor levels and column types from a REDCap data dictionary.

### Modelling and reporting results

- `thekids_model()` fits a linear, negative binomial or quantile regression model and passes it to `thekids_model_output()`, which produces standard output.
- `round_vec()` and `round_df()` round numbers while keeping trailing zeros, so reported values line up.

### Plots and tables

- `theme_thekids()` (or `thekids_theme()`) applies the Institute's theme to ggplot2 plots,
- `scale_colour_thekids()` and `scale_fill_thekids()` supply its colour palettes.
- `thekids_colours$...` is a named list for accessing The Kids colours.
- `thekids_save()` saves plots at standard sizes.

+ `thekids_table()` formats data frames, gtsummary tables and kable output as a flextable.
+ `modify_labels()` styles the label cells of a flextable table.

### Addins

Addins for RStudio and Positron insert Quarto callouts, margins and model tabsets, and open the project and template builders. Access these from the Rstudio Addins menu or in Positron by opening the Command Palette (Ctrl+Shift+P on Windows/Linux, Cmd+Shift+P on macOS) and run **R: Run RStudio Addin**`.
