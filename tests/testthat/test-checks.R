test_that("check_file_exists errors when overwrite = FALSE, warns when overwrite = TRUE, stays silent otherwise", {
  old_wd <- getwd()
  f <- "check_file_exists_test.csv"
  setwd(tempdir())
  on.exit({ unlink(f); setwd(old_wd) })
  writeLines("a,b", f)

  # the conflicting filename must appear in both the error and the warning
  expect_error(check_file_exists(f, overwrite = FALSE), f, fixed = TRUE)
  expect_warning(check_file_exists(f, overwrite = TRUE), f, fixed = TRUE)
  expect_silent(check_file_exists("check_file_exists_does_not_exist.csv", overwrite = FALSE))
})

test_that("check_output_exists errors listing every conflicting result file, stays silent when none exist", {
  old_wd <- getwd()
  dir <- "check_output_exists_test"
  setwd(tempdir())
  on.exit({ unlink(dir, recursive = TRUE); setwd(old_wd) })
  dir.create(dir)
  writeLines("a,b", file.path(dir, "pep_all.csv"))
  writeLines("a,b", file.path(dir, "upset_table_pep.csv"))

  expect_error(suppressWarnings(check_output_exists(dir, overwrite = FALSE)), "conflicting result files")
  expect_silent(check_output_exists(file.path(dir, "empty_subdir"), overwrite = FALSE))
})

# ---- explicit errors for missing inputs (v0.30.0) ---------------------------

test_that("read_annot() names the missing file, its absolute path and the params", {
  f <- file.path(tempdir(), "no_such_annotation.csv")
  expect_error(read_annot(f), "Annotation file not found")
  expect_error(read_annot(f), "FolderDocumentation and AnnotationFile")
  expect_error(read_annot(f), "working directory")
})

test_that("derive_filtered_annotation() errors clearly on a missing file", {
  expect_error(derive_filtered_annotation("nope_all.csv", tempdir(), "JY"),
               "Annotation file not found")
})

test_that("the batch readers error clearly on a missing data folder", {
  missing_dir <- file.path(tempdir(), "no_such_data_folder")
  annot <- make_annot()
  expect_error(read_fragpipe_batch(folder = missing_dir), "Data folder not found")
  expect_error(read_fragpipe_batch(folder = missing_dir, annotation = annot),
               "FolderData")
  expect_error(read_diann_batch(folder = missing_dir), "Data folder not found")
  expect_error(read_custom_batch(folder = missing_dir), "Data folder not found")
  expect_error(read_peaks_batch(folder = missing_dir), "PEAKS export folder not found")
})

test_that("the batch readers error clearly when no file is found to read", {
  empty <- tempfile("empty_data_"); dir.create(empty)
  on.exit(unlink(empty, recursive = TRUE), add = TRUE)
  annot <- make_annot()

  expect_error(read_fragpipe_batch(folder = empty), "No 'psm.tsv' file to read")
  # annotated samples absent on disk: the per-sample warning, then the error
  # naming the keys that were tried
  expect_error(suppressWarnings(read_fragpipe_batch(folder = empty, annotation = annot)),
               "Sample_fp (Sample_folder) values", fixed = TRUE)
  expect_error(read_diann_batch(folder = empty), "No 'report.tsv' file to read")
  expect_error(read_custom_batch(folder = empty, file = "results.tsv"),
               "No 'results.tsv' file to read")
  expect_error(read_peaks_batch(folder = empty), "No PEAKS result folder")
  expect_error(suppressWarnings(read_fragpipe_batch(files = file.path(empty, "x"))),
               "None of the paths given")
})

test_that("get_annot_*() error clearly on a missing or empty folder", {
  empty <- tempfile("empty_annot_"); dir.create(empty)
  on.exit(unlink(empty, recursive = TRUE), add = TRUE)
  missing_dir <- file.path(tempdir(), "no_such_folder_for_annot")

  expect_error(get_annot_fragpipe(missing_dir), "Data folder not found")
  expect_error(get_annot_diann(missing_dir), "Data folder not found")
  expect_error(get_annot_peaks(missing_dir), "PEAKS export folder not found")
  expect_error(get_annot_fragpipe(empty), "No 'psm.tsv' file to read")
  expect_error(get_annot_diann(empty), "No 'report.tsv' file to read")
})
