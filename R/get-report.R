#' Get a copy of a HowMaHiCo report template
#'
#' Wrapper around [rmarkdown::draft()] that copies one of the package's report
#' templates (its `skeleton.Rmd`) into the working directory, so it can be
#' customised or run chunk by chunk (see [report_params()] and
#' [report_setup()]). To render a template unchanged, use
#' [run_howmahico_report()] instead.
#'
#' @param file Name of the report file to create (`.Rmd` is added when missing).
#' @param template Name of the template to copy. One of:
#'   * `"01_mhc_overview"` (default): the main report. At-a-glance summary
#'     and red flags, identification counts, length and charge distributions,
#'     the per-sample quality score, overlaps, log2(Area) correlation and
#'     %CV, motifs and PTM profile.
#'   * `"02_prot_all"`: protein level (source proteins per sample, ligands per
#'     protein, engine-reported protein values).
#'   * `"03_lcms_qc"`: LC-MS QC (RT / ion mobility / *m/z* distributions,
#'     Score and mass-error QC).
#'   * `"04_pepchem"`: peptide chemistry (amino-acid composition, per-position
#'     residue frequency, GRAVY, pI and other descriptors).
#'   * `"05_quant_stats"`: differential abundance between Conditions.
#'   * `"00_mhc_report"`, `"00_mhc_upsets"`: legacy all-in-one and UpSet
#'     reports, kept for backward compatibility and no longer maintained.
#'
#'   Names used before v0.27.0 (e.g. `"01_id_counts"`, `"07_pepchem"`) still
#'   work, with a deprecation warning.
#' @param edit Open the copied file for editing.
#' @param create_dir Create a new directory for the copied file.
#'
#' @return The path of the copied file, invisibly (as [rmarkdown::draft()]).
#'
#' @seealso [run_howmahico_report()] to render a template,
#'   [report_params()] for a template's parameters.
#'
#' @examples
#' \dontrun{
#' get_report_template(file = "MyReport", template = "01_mhc_overview")
#' }
#'
#' @export
get_report_template <- function(file = "HowMaHiCoReportTemplate",
                                 template = "01_mhc_overview",
                                 edit = FALSE, create_dir = FALSE) {
  template <- .resolve_template_alias(template)
  template <- match.arg(template, .report_templates)
  rmarkdown::draft(file = file,
                   template = template,
                   edit = edit,
                   package = "HowMaHiCo",
                   create_dir = create_dir)
}
