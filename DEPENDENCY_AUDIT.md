# thekidsbiostats: dependency audit

Date: 2026-12-11
Package version audited: 1.10.1 (DESCRIPTION)

## Scope and method

The audit covered DESCRIPTION, NAMESPACE, every file in R/, the bundled Quarto templates and extension scripts (inst/), the targets scaffold (inst/ext_proj/), tests/, vignettes/, testing/ and data-raw/.

Methods:

- Parse-tree scan of every `pkg::` and `pkg:::` reference in R/.
- `codetools::findGlobals()` on every package function, with each unqualified global resolved against the installed packages that export it.
- Text search across the whole repository for package names, `library()` and `requireNamespace()` calls.
- Installed metadata checks: gtsummary 2.6.1 Imports, tidyverse exports and attached packages, ggfortify exports, and the base `%||%` availability.

No files other than this one were changed. Tests, `R CMD check` and the addins were not run.

## Key findings

1. The package's working dependencies are hidden. `.onLoad()` in R/zzz.R attaches tidyverse, gtsummary, flextable and extrafont. Several core functions call ggplot2, stringr and readr functions without qualifying them, so they only work because of that attach.
2. `import(tidyverse)` in NAMESPACE imports just six meta-functions (`tidyverse_packages`, `tidyverse_deps`, and so on). It supplies none of the functions the code uses.
3. About 20 declared packages have no references in the code, tests or vignettes and can be removed.
4. The shiny stack (shiny, shinyjs, shinyFiles, shinyTree) is used only by the addins and can move to Suggests.
5. Four base packages are used but undeclared: stats, utils, grDevices and tools.
6. Three Suggests packages are used without a guard: readr, openxlsx and rvest.
7. `%||%` is used without an import. Base R provides it only from R 4.4, but the package declares R >= 4.3.
8. `ggfortify:::autoplot.lm` uses an unexported function through `:::`.

## Part 1: Declared dependencies and recommended classification

### Imports

| Package | Current | Recommended | Reason |
|---|---|---|---|
| dplyr | Imports | Imports | Core data verbs in table, REDCap, rounding and palette helpers. |
| extrafont | Imports | Remove | Called only for `loadfonts()` in `.onLoad()`. No function needs it. |
| flextable | Imports | Imports | Core output of `thekids_table()` and `modify_labels()`. Narrow `import(flextable)` to `importFrom`. |
| fs | Imports | Suggests | Used only by the addins. |
| ggfortify | Imports | Imports | Needed for lm diagnostics, but currently reached through `:::`. |
| ggplot2 | Imports | Imports | Core plotting, scales and themes. Several calls are unqualified. |
| glue | Imports | Imports | Used by `make_column_dict()` code generation. |
| gtsummary | Imports | Imports | Core lm summary tables and table coercion. |
| janitor | Imports | Imports | Default path of `make_column_dict()` (`auto_clean = TRUE`). |
| labelled | Imports | Imports | REDCap variable labels. Suggests is defensible if REDCap helpers are optional. |
| later | Imports | Remove | No references anywhere in the repository. |
| lifecycle | Imports | Imports | `deprecated()` default arguments in `thekids_theme()`. |
| lubridate | Imports | Imports | Date and time parsing in `clean_REDCap()`. |
| magrittr | Imports | Imports | `%>%` is used throughout and in the model-tabs template. Re-export it. |
| MASS | Imports | Suggests | `glm.nb()` is reachable only through a branch that `thekids_model()` blocks. The vignette uses it. |
| officer | Imports | Imports | `fp_border()` in `modify_labels()`. Also a flextable dependency, so low cost. |
| ordinal | Imports | Remove | `clm()` is in a branch that is unreachable. |
| patchwork | Imports | Imports | `wrap_plots()` and the `+` and `/` operators on ggplots. |
| purrr | Imports | Imports | Mapping helpers in palettes, REDCap cleaning and model output. |
| quantreg | Imports | Remove | `rq()` is in an unreachable branch. The `rq` S3 method is a placeholder that only prints the class. |
| rlang | Imports | Imports | `.data` and `check_installed()`. Also the source for `%||%` (see Part 3). |
| rstudioapi | Imports | Suggests | IDE integration. `create_project()` and `create_template()` call `isAvailable()` outside the addins. |
| shiny | Imports | Suggests | Addins and apps only (about 290 qualified calls). Core functions do not use it. |
| shinyjs | Imports | Suggests | Addins only. |
| shinyFiles | Imports | Suggests | Addin folder pickers only. |
| shinyTree | Imports | Suggests | `create_project_addin()` tree view only. |
| showtext | Imports | Imports | Non-default font path in `thekids_theme()` and `preprocess_qmd()`. |
| stringr | Imports | Imports | `str_split()`, `str_detect()`, `str_replace()`. |
| svDialogs | Imports | Suggests | Native folder dialog in `create_project()` when `path` is NULL and the session is interactive. |
| sysfonts | Imports | Imports | Font registration in the theme and `preprocess_qmd()`. |
| systemfonts | Imports | Imports | `check_font_family()` in `thekids_table()`. |
| tidyverse | Imports | Remove | Imports six meta-functions only. Real use depends on the `.onLoad` attach. Pulls in about 30 packages. |
| tibble | Imports | Imports | `tibble()` in `factor_table()`. |
| tidyr | Imports | Imports | `separate()`, `pivot_longer()`, `drop_na()`. Use `tibble::as_tibble()` instead of `tidyr::as_tibble()`. |
| tidyselect | Imports | Remove (optional) | The helpers used are re-exported by dplyr. Low-risk cleanup. |

### Suggests

| Package | Current | Recommended | Reason |
|---|---|---|---|
| broom | Suggests | Remove | No references. |
| broom.helpers | Suggests | Imports | Required at runtime by `gtsummary::tbl_regression()`. gtsummary 2.6.1 does not import it, and the lm path is the only supported model. |
| broom.mixed | Suggests | Remove | No references. |
| forcats | Suggests | Remove | No references. |
| ggeffects | Suggests | Suggests | Used in `vignettes/model_output.Rmd`. |
| GGally | Suggests | Remove | No references. |
| ggstance | Suggests | Remove | No references. |
| gt | Suggests | Suggests | Tests and `vignettes/cleaning_columns.Rmd`. |
| here | Suggests | Remove | No `here::` calls. |
| htmltools | Suggests | Remove | No references. |
| huxtable | Suggests | Remove | Appears only in the spelling wordlist. |
| igraph | Suggests | Remove | No references. |
| jtools | Suggests | Remove | No references. |
| kableExtra | Suggests | Suggests | Tests (`test-thekids_table.R`, with no skip guard) and the targets scaffold. |
| knitr | Suggests | Suggests | Tests. Required by VignetteBuilder. |
| mockery | Suggests | Suggests | Tests. |
| openxlsx | Suggests | Suggests | Read path in `update_columns()` is unguarded. Write path is guarded. |
| ProjectTemplate | Suggests | Remove | No references. |
| readr | Suggests | Suggests | `read_csv()` in `update_columns()` is unguarded. `write_file()` in `make_column_dict()` is unqualified. |
| repmis | Suggests | Remove | No references. |
| rmarkdown | Suggests | Suggests | Vignette output format. |
| rvest | Suggests | Suggests | `table_coerce()` kable branch is unguarded. |
| tcltk | Suggests | Remove | No references. |
| testthat | Suggests | Suggests | Tests. |
| tinytable | Suggests | Remove | No references. |
| vdiffr | Suggests | Suggests (or Remove) | `library(vdiffr)` in `test-scale_thekids.R`, but the expectations are commented out. |
| withr | Suggests | Suggests | Tests. |
| XML | Suggests | Remove | No references. |
| spelling | Suggests | Suggests | `tests/spelling.R`. |

### Used but not declared

| Package | Recommended | Reason |
|---|---|---|
| stats | Imports | `lm`, `na.omit`, `setNames`, `formula`, `as.formula`. |
| utils | Imports | `askYesNo`, `write.csv`. Already imported in NAMESPACE, so R CMD check will flag it. |
| grDevices | Imports | `col2rgb`, `rgb`, `colorRampPalette`. |
| tools | Imports | `file_ext`, `file_path_sans_ext`. |

Developer-only packages (colorspace, datacolor, usethis) are used in `data-raw/`, which `.Rbuildignore` excludes. They need no declaration.

The targets scaffold in `inst/ext_proj/_extensions/targets/_targets.R` lists `biometrics` in `tar_option_set()`. It appears nowhere else in the repository and should be verified before shipping.

## Part 2: Usage analysis

| Package | Where used | Qualified? | Role | Effect of reclassifying |
|---|---|---|---|---|
| dplyr | thekids_table, round_df, clean_REDCap, update_columns, thekids_showpalette, thekids_model | Yes | Core | Breaks core functions. |
| flextable | thekids_table, table_helpers, modify_labels | Yes, plus `import` | Core | Breaks table output. |
| ggplot2 | model_helpers, thekids_theme, scale_thekids, thekids_showpalette | Mostly. `aes`, `element_text`, `unit` are unqualified | Core | Unqualified calls fail without the attach. |
| ggfortify | model_helpers line 117 (`ggfortify:::autoplot.lm`) | `:::` | Core for lm diagnostics | Breaks lm output. |
| gtsummary | model_helpers, table_helpers | Yes | Core | Breaks lm output and gtsummary coercion. |
| janitor | make_column_dict (default), clean_REDCap | Yes | Core on default path | Breaks default `make_column_dict()`. |
| labelled, lubridate | clean_REDCap | Yes | Optional (REDCap) | Breaks REDCap cleaning only. |
| lifecycle | thekids_theme, thekids_table | Yes | Core | Breaks deprecated-argument handling. |
| magrittr | Throughout, plus `import` | `%>%` | Convenience, but relied on by templates | Users lose `%>%` after `library(thekidsbiostats)`. |
| patchwork | model_helpers | `import` and `wrap_plots` | Core for lm output | Breaks lm output. |
| purrr | thekids_pal, clean_REDCap, model_helpers | Yes | Core | Breaks palettes and REDCap cleaning. |
| rlang | `.data`, `check_installed` | Yes | Core | Breaks `.data` pronoun use. |
| rstudioapi | Addins, create_project, create_template, addins_helpers | Yes, plus `import` | IDE and addin | Breaks IDE paths only. |
| shiny, shinyjs, shinyFiles, shinyTree | addins.R, addins_helpers.R | Yes, plus `import(shiny)` and `import(shinyFiles)` | Addin-only | Breaks addins only. Unqualified shiny calls in `insert_model_tabset` must be qualified first. |
| fs | Addins | Yes, plus `import` | Addin-only | Breaks addins only. |
| glue | make_column_dict, insert_model_tabset | Yes | Core (make_column_dict) | Breaks `make_column_dict()` output. |
| showtext, sysfonts, systemfonts | thekids_theme, preprocess_qmd, thekids_table | Yes | Core | Breaks theming and table fonts. |
| stringr | thekids_model (unqualified `str_split`), factor_table, clean_REDCap | Mostly | Core | Breaks `thekids_model()` and REDCap cleaning. |
| tibble, tidyr | factor_table, table_coerce, thekids_showpalette | Yes | Core | Breaks those functions. |
| tidyselect | Several `across()` calls | Yes | Helper | No effect, since dplyr re-exports the same helpers. |
| officer | modify_labels | Yes | Optional | Breaks `modify_labels()`. |
| MASS, ordinal, quantreg | thekids_model dead branches | Yes | Unreachable | No runtime effect. |
| svDialogs | addins_helpers `select_folder` | Yes | Optional, interactive | Breaks `create_project(path = NULL)`. |
| extrafont | zzz `.onLoad` | Yes | Side effect only | No function breaks. Fonts are no longer loaded at startup. |
| tidyverse | zzz `.onLoad` attach, `import(tidyverse)` | Not applicable | Hidden dependency | Removing it breaks unqualified calls and `%>%` for users. |
| openxlsx, readr, rvest | clean_colnames, table_helpers | Yes | Suggests, unguarded | Read paths and kable input fail when absent. |
| broom.helpers | model_helpers `check_installed` | No direct calls | Runtime requirement of `tbl_regression` | Breaks lm output. |
| stats, utils, grDevices, tools | Many | Yes | Base packages | Undeclared. R CMD check will flag them. |
| testthat, knitr, rmarkdown, gt, kableExtra, ggeffects, mockery, withr, vdiffr, spelling | Tests, vignettes | Yes | Development only | No effect on package runtime. |

Points that need the most care:

- The lm path in `thekids_model()` is the only supported model. Its dependencies (gtsummary, broom.helpers, ggfortify, patchwork) are essential, not optional.
- `thekids_model()` blocks everything except `"linear"`, so the `negbin`, `quantile` and `ordinal` branches in R/thekids_model.R are dead code. Their packages cannot be exercised.
- Moving shiny to Suggests is safe for the core functions. The addins use `import(shiny)` for unqualified calls such as `br()`, `renderPlot()` and `tabPanel()` in `insert_model_tabset`, so those must be qualified first.
- The templates (inst/quarto_templates/) call `library(thekidsbiostats)`, then use `%>%` and `thekids_table()` unqualified. They depend on the `.onLoad` attach.

### Unqualified calls that depend on the attach

| Call | File and line | Package | Fix |
|---|---|---|---|
| `aes()` | R/model_helpers.R:105 | ggplot2 | `ggplot2::aes()` |
| `aes()` | R/thekids_showpalette.R:17 | ggplot2 | `ggplot2::aes()` |
| `element_text()`, `unit()` | R/thekids_theme.R:178-180 | ggplot2 | `ggplot2::` prefix |
| `str_split()` | R/thekids_model.R:75 | stringr | `stringr::str_split()` |
| `write_file()` | R/clean_colnames.R:328 | readr | Use base `writeLines()` |
| `%||%` | R/thekids_theme.R:128; several lines in R/addins.R | rlang / base R 4.4+ | Import from rlang |

`nrow_part()` in R/table_helpers.R:110 is unqualified but covered by `import(flextable)`, so it is not a problem.

## Part 3: Recommended structure

### Depends

R (>= 4.3) only.

### Imports

Essential: dplyr, flextable, ggfortify, ggplot2, glue, gtsummary, janitor, labelled, lifecycle, lubridate, magrittr, officer, patchwork, purrr, rlang, showtext, stringr, sysfonts, systemfonts, tibble, tidyr, broom.helpers, stats, utils, grDevices, tools.

Optional features that stay in Imports for simplicity: labelled and lubridate (REDCap), officer (`modify_labels`).

### Suggests

Optional features: shiny, shinyjs, shinyFiles, shinyTree, rstudioapi, svDialogs, fs, readr, openxlsx, rvest.

Development and documentation: MASS (vignette), ggeffects, gt, kableExtra, knitr, rmarkdown, testthat, withr, mockery, vdiffr, spelling.

### Remove

tidyverse, extrafont, later, ordinal, quantreg, broom, broom.mixed, forcats, GGally, ggstance, htmltools, huxtable, igraph, jtools, ProjectTemplate, repmis, tcltk, here, tinytable, XML. Optionally remove tidyselect.

### Code changes that go with this

- Remove the `.onLoad()` attach from R/zzz.R. Re-export `%>%` so the templates keep working:

```r
#' @export
`%>%` <- magrittr::`%>%`
```

- Replace `%||%` with `rlang::`%||%`` or add `@importFrom rlang %||%`.
- Qualify the unqualified calls listed in Part 2.
- Replace `ggfortify:::autoplot.lm` in R/model_helpers.R with `ggplot2::autoplot(model)`. This relies on ggfortify's S3 method being registered, which has not been verified. Test it on a fitted lm.
- In R/clean_colnames.R, guard `readr::read_csv` (line 37) and `openxlsx::read.xlsx` (line 39) with `rlang::check_installed()`. Replace the unqualified `write_file()` (line 328) with base `writeLines()`. Remove the redundant janitor check at line 278.
- Guard the rvest branch in R/table_helpers.R (lines 182-184).
- Remove the redundant `rlang::check_installed("patchwork")` in R/model_helpers.R once patchwork is in Imports. Keep `check_installed("broom.helpers")` only if broom.helpers stays in Suggests.
- Add `skip_if_not_installed("kableExtra")` to `tests/testthat/test-thekids_table.R`.
- Add a guard to each addin entry point, for example:

```r
insert_model_tabset <- function() {
  rlang::check_installed(c("shiny", "shinyjs", "shinyFiles", "rstudioapi"),
                         reason = "to use this addin.")
  # ...
}
```

### Trade-offs

- Removing the tidyverse attach is the most disruptive change. User scripts that call `mutate()` or `ggplot()` after `library(thekidsbiostats)` will break. The templates and vignettes need `library(dplyr)` or explicit qualification. The NEWS entry should say so.
- Moving shiny and its companions to Suggests lightens the install for analysts who use only tables and themes. The cost is that addins fail with an install prompt if shiny is missing.
- broom.helpers could stay in Suggests with the existing check. Imports is more honest, because the only supported model needs it.
- labelled, lubridate and janitor are optional for REDCap users, but janitor is on the default path of `make_column_dict()`. Keeping them in Imports is simpler.
- rstudioapi is small and common in RStudio and Positron sessions. Keeping it in Imports is reasonable if addins should be first-class.
- fs and officer add little cost. Replacing fs with base R is possible but not necessary.

## Other issues found

- R/clean_REDCap.R defines `factor_table`, `factor_convert`, `checkbox_labels` and `variable_labels` twice (lines 5-117 and 119-250). The second copy wins, so the first `variable_labels` is dead code.
- The `thekidsbiostats::` self-qualification in R/table_helpers.R and R/model_helpers.R works but is unusual inside the package.
- The `S3method(thekidsbiostats::thekids_model_output, ...)` entries in NAMESPACE come from `@exportS3Method` tags. They are valid but non-standard.
- `.onLoad()` calls `extrafont::loadfonts()` on every package load, which is slow and Windows-specific.
- The `biometrics` package in the targets scaffold is undeclared and unused elsewhere.

## Verification and limits

- Static analysis only. The test suite, `R CMD check` and the addins were not run.
- Verified against installed packages: gtsummary 2.6.1 does not import broom.helpers; tidyverse exports only six meta-functions; `ggfortify::autoplot.lm` is not exported; `%||%` is in base R 4.4 and later.
- Not verified: that `ggplot2::autoplot(model)` dispatches to ggfortify's lm method once the `:::` call is removed.
- Line counts from a plain grep include prose and comments. The parse-tree counts are the reliable figures.
- Recommended next step: after making the changes, run `devtools::check()`.

## Repository note

This file is at the package root. Add `^DEPENDENCY_AUDIT\.md$` to `.Rbuildignore` so it is not included in the built package.
