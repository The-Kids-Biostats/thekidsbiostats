# Barlow font helpers

`install_barlow()` downloads the Barlow font from Google Fonts into the
package's per-user data folder and registers it for the current session.
It only needs to be run once per computer. `barlow_available()` checks
whether Barlow is already installed or downloaded, without touching the
internet.

## Usage

``` r
install_barlow(dir = barlow_dir())

barlow_available()
```

## Arguments

- dir:

  Folder to store the downloaded font files. Defaults to a per-user data
  folder for `thekidsbiostats`.

## Value

`install_barlow()` returns `TRUE` invisibly on success and `FALSE`
otherwise. `barlow_available()` returns `TRUE` or `FALSE`.

## Examples

``` r
if (FALSE) { # \dontrun{
install_barlow()
} # }
```
