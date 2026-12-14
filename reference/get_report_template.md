# Get a copy of a HowMaHiCo report template

Wrapper around
[`rmarkdown::draft()`](https://pkgs.rstudio.com/rmarkdown/reference/draft.html)
that copies one of the package's report templates (its `skeleton.Rmd`)
into the working directory, so it can be customised or run chunk by
chunk (see
[`report_params()`](https://davidgz1.github.io/HowMaHiCo/reference/report_params.md)
and
[`report_setup()`](https://davidgz1.github.io/HowMaHiCo/reference/report_setup.md)).
To render a template unchanged, use
[`run_howmahico_report()`](https://davidgz1.github.io/HowMaHiCo/reference/run_howmahico_report.md)
instead.

## Usage

``` r
get_report_template(
  file = "HowMaHiCoReportTemplate",
  template = "01_mhc_overview",
  edit = FALSE,
  create_dir = FALSE
)
```

## Arguments

- file:

  Name of the report file to create (`.Rmd` is added when missing).

- template:

  Name of the template to copy. One of:

  - `"01_mhc_overview"` (default): the main report. At-a-glance summary
    and red flags, identification counts, length and charge
    distributions, the per-sample quality score, overlaps, log2(Area)
    correlation and %CV, motifs and PTM profile.

  - `"02_prot_all"`: protein level (source proteins per sample, ligands
    per protein, engine-reported protein values).

  - `"03_lcms_qc"`: LC-MS QC (RT / ion mobility / *m/z* distributions,
    Score and mass-error QC).

  - `"04_pepchem"`: peptide chemistry (amino-acid composition,
    per-position residue frequency, GRAVY, pI and other descriptors).

  - `"05_quant_stats"`: differential abundance between Conditions.

  - `"00_mhc_report"`, `"00_mhc_upsets"`: legacy all-in-one and UpSet
    reports, kept for backward compatibility and no longer maintained.

  Names used before v0.27.0 (e.g. `"01_id_counts"`, `"07_pepchem"`)
  still work, with a deprecation warning.

- edit:

  Open the copied file for editing.

- create_dir:

  Create a new directory for the copied file.

## Value

The path of the copied file, invisibly (as
[`rmarkdown::draft()`](https://pkgs.rstudio.com/rmarkdown/reference/draft.html)).

## See also

[`run_howmahico_report()`](https://davidgz1.github.io/HowMaHiCo/reference/run_howmahico_report.md)
to render a template,
[`report_params()`](https://davidgz1.github.io/HowMaHiCo/reference/report_params.md)
for a template's parameters.

## Examples

``` r
if (FALSE) { # \dontrun{
get_report_template(file = "MyReport", template = "01_mhc_overview")
} # }
```
