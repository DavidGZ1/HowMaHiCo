# Tests for get_report_template() (v0.29.0: validates the template name up
# front and defaults to the main report). rmarkdown::draft() writes into the
# working directory, so each test switches to its own temp dir.

local_draft_dir <- function(env = parent.frame()) {
  dir <- tempfile("get_report_"); dir.create(dir)
  old <- setwd(dir)
  do.call(on.exit, list(bquote(setwd(.(old))), add = TRUE), envir = env)
  do.call(on.exit, list(bquote(unlink(.(dir), recursive = TRUE)), add = TRUE),
          envir = env)
  dir
}

test_that("get_report_template() copies the main report by default", {
  dir <- local_draft_dir()
  get_report_template("MyReport")
  f <- file.path(dir, "MyReport.Rmd")
  expect_true(file.exists(f))
  expect_true(any(grepl("report_setup", readLines(f, warn = FALSE))))
})

test_that("get_report_template() rejects an unknown template before copying", {
  dir <- local_draft_dir()
  expect_error(get_report_template("MyReport", template = "99_nope"), "should be one of")
  expect_false(file.exists(file.path(dir, "MyReport.Rmd")))
})

test_that("get_report_template() resolves pre-v0.27.0 names with a warning", {
  dir <- local_draft_dir()
  expect_warning(get_report_template("Chem", template = "07_pepchem"), "renamed")
  expect_true(file.exists(file.path(dir, "Chem.Rmd")))
})
