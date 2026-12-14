#' Check whether a single output file already exists
#'
#' Throws an error if `file` already exists and `overwrite = FALSE`, or warns
#' (and proceeds) if it exists and `overwrite = TRUE`. Used as a pre-flight
#' guard before writing report outputs, so a re-render cannot silently
#' clobber a prior analysis run.
#'
#' @param file Path to the file to check, full path.
#' @param overwrite Logical; whether to allow overwriting an existing file.
#'
#' @return Invisible `NULL`; called for its side effects (`stop()`/`warning()`).
#'
#' @export
#'
#' @examples
#' \dontrun{
#' check_file_exists("3_results/all/pep_all.csv", overwrite = FALSE)
#' }
check_file_exists <- function(file, overwrite = FALSE){
  if(file.exists(file) && overwrite){
    warning("The following file already exists and will be overwritten: ", file)
  }
  if(file.exists(file) && !overwrite){
    stop("The following file already exists. Please rename, replace or remove the conflicting file: ", file)
  }
}

#' Check whether any of the report's standard output files already exist
#'
#' Looks for the full set of result files the report writes (`pep_all.csv`,
#' `seq_by_condition.xlsx`, the upset/overlap tables, etc.) inside `dir`, and
#' throws an error listing every match if any are found and `overwrite = FALSE`.
#' Complements [check_file_exists()] — checking the whole output set at once
#' makes it easier to surface every conflict in one pass rather than failing
#' partway through a render.
#'
#' @param dir Directory where the results should be stored.
#' @param overwrite Logical; whether to allow overwriting existing files.
#'
#' @return Invisible `NULL`; called for its side effects (`stop()`/`warning()`).
#'
#' @export
#'
#' @examples
#' \dontrun{
#' check_output_exists("3_results/all", overwrite = FALSE)
#' }
check_output_exists <- function(dir, overwrite = FALSE){
  res_files_found <-
    data.frame(res_file = c(file.path(dir, "seq_by_condition.xlsx"),
                            file.path(dir, "seq_by_workflow.xlsx"),
                            file.path(dir, "seq_overlap_condition.xlsx"),
                            file.path(dir, "seq_overlap_workflow.xlsx"),
                            file.path(dir, "pep_all.csv"),
                            file.path(dir, "summary_peaks.csv"),
                            file.path(dir, "upset_table_pep.csv"),
                            file.path(dir, "upset_table_prot.csv"),
                            file.path(dir, "upset_table_unique.csv"),
                            file.path(dir, "pep_overlap.csv"))) |>
    dplyr::mutate(found = file.exists(res_file)) |>
    dplyr::filter(found)

  if(nrow(res_files_found) >= 1 && !overwrite){
    warning("The following result files were found and they cannot be overwritten.
            Please rename, replace or remove them before starting the code again")

    print(res_files_found)
    stop("Please rename, replace or remove the conflicting result files")
  }
}

# ---- input-existence guards (v0.30.0) ---------------------------------------
# Turn a missing input into an error that says what was looked for, where (as
# given and as an absolute path, plus the working directory relative paths
# resolve against) and which param or argument sets it, instead of the cryptic
# failure further down (read.csv's "cannot open file", or an empty read that
# breaks the parse step with "object 'Accession' not found").

.input_location <- function(path, hint = NULL) {
  paste0("\n  looked for: ", normalizePath(path, winslash = "/", mustWork = FALSE),
         "\n  working directory: ", normalizePath(getwd(), winslash = "/"),
         if (!is.null(hint)) paste0("\n  ", hint) else "")
}

.stop_if_missing_file <- function(path, what = "File", hint = NULL) {
  if (length(path) != 1 || is.na(path) || !nzchar(path))
    stop(what, ": no path given.", if (!is.null(hint)) paste0("\n  ", hint), call. = FALSE)
  if (file.exists(path) && !dir.exists(path)) return(invisible(path))
  stop(what, " not found: '", path, "'", .input_location(path, hint), call. = FALSE)
}

.stop_if_missing_dir <- function(path, what = "Folder", hint = NULL) {
  if (length(path) != 1 || is.na(path) || !nzchar(path))
    stop(what, ": no path given.", if (!is.null(hint)) paste0("\n  ", hint), call. = FALSE)
  if (dir.exists(path)) return(invisible(path))
  stop(what, " not found: '", path, "'", .input_location(path, hint), call. = FALSE)
}

# Stop when a batch reader resolved no file to read. `how` says how the files
# were selected (annotation keys tried, explicit paths, or a folder scan).
.stop_if_no_files <- function(file_paths, file, folder = NULL, how = NULL) {
  if (length(file_paths) > 0) return(invisible(file_paths))
  stop("No '", file, "' file to read",
       if (!is.null(folder)) paste0(" under '", folder, "'") else "", ".",
       if (!is.null(how)) paste0("\n  ", how) else "",
       if (!is.null(folder)) .input_location(folder) else "",
       call. = FALSE)
}

.example_values <- function(x, n = 5) {
  x <- unique(as.character(x))
  paste0(paste(utils::head(x, n), collapse = ", "), if (length(x) > n) ", ..." else "")
}
