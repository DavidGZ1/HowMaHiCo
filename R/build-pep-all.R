#' Build (and optionally cache) the unified `pep_all` table from raw search output
#'
#' Reads, parses, and annotates LC-MS search-engine output into the unified
#' long-format `pep_all` table, dispatching on `software` to the right loader
#' family (FragPipe / DIA-NN / PEAKS). This is the parsing step that the
#' `00_mhc_report` template runs inline; extracting it here lets the focused
#' report templates (`01_mhc_overview`, `02_prot_all`, `03_lcms_qc`, `04_pepchem`, `05_quant_stats`)
#' share one cached `pep_all` instead of each re-parsing the raw files: run
#' `build_pep_all()` once (writing the `.rda` via `file_rda`), then render any
#' subset of those reports, each of which simply `load()`s the cache.
#'
#' @param software One of `"fragpipe_dda_combined"`, `"fragpipe_dda_individual"`,
#'   `"diann"`, `"peaks_xpro"`, or `"custom"` — selects the loader branch (and,
#'   for FragPipe, the combined-vs-individual annotation mode). `"custom"` routes
#'   through the dictionary-driven parser (see `dictionary`).
#' @param folder_data Path to the folder holding the per-sample search output
#'   (the report's `FolderData`).
#' @param annotation Path to the annotation CSV (read with [read_annot()]),
#'   or an annotation data frame already read with it. Used to restrict the
#'   batch read to annotated samples and to join sample metadata.
#' @param shortpep_range Length-2 numeric vector `c(min, max)`; the
#'   biologically expected ligand-length window, forwarded to the `parse_*()`
#'   step to set `Length_range`.
#' @param instrument Instrument string (`"tims_tof"`, `"faims_orbi"`, `"orbi"`);
#'   only affects the PEAKS loader's ion-mobility handling.
#' @param test_mode If `TRUE`, the batch readers reduce each file to its first
#'   ~100 rows **per run** (fast iteration on a small but representative subset:
#'   every run, Condition and replicate of the experiment is still present, which
#'   a plain head-of-file truncation would not give for a combined export).
#'   Ignored by the PEAKS loader.
#' @param file_rda Optional path. When non-`NULL`, `pep_all` is `save()`d there
#'   (as the object name `pep_all`) so report templates can `load()` it.
#' @param dictionary Required when `software = "custom"`: either a path to a YAML
#'   parser dictionary or an already-loaded dictionary list (see
#'   [read_dictionary()] / [get_dictionary_template()]). Its `read:` block sets
#'   the per-sample filename and delimiter, and its `mode:` the annotation join.
#'   Ignored for the built-in loaders.
#'
#' @return The `pep_all` data frame, invisibly.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' build_pep_all(
#'   software       = "fragpipe_dda_combined",
#'   folder_data    = "2_data",
#'   annotation     = "1_documentation/sample_annotation_dda_all.csv",
#'   shortpep_range = c(8, 13),
#'   file_rda       = "2_data/dda_all_pep_all.rda"
#' )
#' # then render any focused report against the cache:
#' run_howmahico_report("01_mhc_overview", params = list(...), output_file = "01.html")
#' }
build_pep_all <- function(software, folder_data, annotation,
                          shortpep_range = c(8, 13), instrument = "tims_tof",
                          test_mode = FALSE, file_rda = NULL, dictionary = NULL) {
  # a path is read here (read_annot() errors clearly on a missing file); a data
  # frame is taken as already read
  if (is.character(annotation)) annotation <- read_annot(annotation)
  if (grepl("fragpipe_dda", software)) {
    annot_mode <- if (grepl("combined", software)) {
      "combined_file"
    } else if (grepl("individual", software)) {
      "individual_files"
    } else {
      stop("please specify fragpipe_dda_individual or fragpipe_dda_combined")
    }
    pep_all <- read_fragpipe_batch(folder = folder_data, annotation = annotation,
                                   testmode = test_mode) |>
      parse_fragpipe(shortpep_range = shortpep_range) |>
      annotate_fragpipe(annotation, mode = annot_mode)
    warning("for Fragpipe, the psm file is currently being used. This means that FDR has not been applied at the peptide level, only at PSM level")
  } else if (software == "diann") {
    pep_all <- read_diann_batch(folder = folder_data, annotation = annotation,
                                testmode = test_mode) |>
      parse_diann(shortpep_range = shortpep_range) |>
      annotate_diann(annotation)
    warning("for DIA-NN, some columns are currently missing, including Mass and ppm (ppm = 0 as dummy)")
  } else if (software == "peaks_xpro") {
    pep_all <- read_peaks_batch(folder = folder_data, annotation = annotation,
                                instrument = instrument) |>
      parse_peaks(shortpep_range = shortpep_range) |>
      annotate_peaks(annotation)
  } else if (software == "custom") {
    if (is.null(dictionary)) {
      stop("software = \"custom\" requires a 'dictionary' (a YAML path or a dictionary list).")
    }
    dict <- if (is.character(dictionary)) read_dictionary(dictionary) else validate_dictionary(dictionary)
    pep_all <- read_custom_batch(folder = folder_data, annotation = annotation,
                                 file = dict$read$file, delim = dict$read$delim,
                                 testmode = test_mode) |>
      parse_unified(dict, shortpep_range = shortpep_range) |>
      annotate_unified(annotation, mode = dict$mode)
  } else {
    stop("Unknown 'software': ", software,
         ". Expected one of fragpipe_dda_combined, fragpipe_dda_individual, diann, peaks_xpro, custom.")
  }

  if (!is.null(file_rda)) save(pep_all, file = file_rda)
  invisible(pep_all)
}
