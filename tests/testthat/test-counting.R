test_that("count_ids counts distinct peptides/sequences/proteins", {
  pep_all <- make_pep_all()
  out <- count_ids(pep_all)

  expect_equal(names(out), c("n_Peptides", "n_Sequences", "n_Proteins"))
  expect_equal(out$n_Peptides, dplyr::n_distinct(pep_all$Peptide))
  expect_equal(out$n_Sequences, dplyr::n_distinct(pep_all$Sequence))
  expect_equal(out$n_Proteins, dplyr::n_distinct(pep_all$Accession))
})

test_that("count_ids respects grouping", {
  pep_all <- make_pep_all()
  out <- pep_all %>% dplyr::group_by(Condition) %>% count_ids()

  expect_equal(nrow(out), dplyr::n_distinct(pep_all$Condition))
  expect_true(all(c("Condition", "n_Peptides", "n_Sequences", "n_Proteins") %in% names(out)))
})

test_that("count_ids_condition_bylengthrange computes per-Condition x Length_range proportions/cumulatives that sum to 1 at the All-peptides level", {
  pep_all <- make_pep_all()
  out <- count_ids_condition_bylengthrange(pep_all)

  expect_true(all(c("Condition", "Length_range", "Level", "Count", "Proportion",
                    "Percentage", "CumProportion", "CumCount") %in% names(out)))
  expect_true("All peptides" %in% levels(out$Length_range))

  all_rows <- out[out$Length_range == "All peptides", ]
  expect_true(all(all_rows$Proportion == 1))
})

test_that("get_charge_group classifies numeric charges into +1/+2/>=+3 factor levels", {
  pep_all <- make_pep_all()
  out <- get_charge_group(pep_all)

  expect_true(is.numeric(out$Charge))
  expect_equal(levels(out$Charge_group), c("+ 1", "+ 2", "≥ +3"))
  expect_equal(unique(as.character(out$Charge_group[out$Charge == 1])), "+ 1")
  expect_equal(unique(as.character(out$Charge_group[out$Charge == 2])), "+ 2")
  expect_equal(unique(as.character(out$Charge_group[out$Charge == 3])), "≥ +3")
})

test_that("get_proportion_charge derives proportions of each charge group relative to its Total row", {
  count_table <- make_count_charge_table()
  out <- get_proportion_charge(count_table)

  expect_true(all(c("Level", "Count", "Proportion", "Percentage", "CumProportion") %in% names(out)))
  totals <- out[out$Charge_group == "Total", ]
  expect_true(all(totals$Proportion == 1))
})

test_that("count_ids_by pivots per-sample peptide counts wide, one n_Samples.<Condition> column per condition", {
  pep_all <- make_pep_all()
  out <- count_ids_by(pep_all, Condition)

  expect_true(all(c("Accession", "ProteinFirst", "GeneFirst", "Length", "Peptide", "Sequence") %in% names(out)))
  expect_true(all(grepl("^n_Samples\\.", grep("^n_Samples", names(out), value = TRUE))))
  expect_setequal(sub("^n_Samples\\.", "", grep("^n_Samples", names(out), value = TRUE)),
                  levels(pep_all$Condition))
})

test_that("summarise_area computes per-group Area mean/sd/CV with CV_perc = CV * 100", {
  pep_all <- make_pep_all()
  out <- summarise_area(pep_all, Condition)

  expect_true(all(c("Count", "Area_mean", "Area_sd", "Area_CV", "Area_CV_perc") %in% names(out)))
  expect_equal(out$Area_CV_perc, out$Area_CV * 100)
})

test_that("summarise_area treats an Area of 0 as not quantified", {
  # AAAVAAAAL is seen in JY_1 and JY_2 (both JY_tissue); with JY_2 at 0 it used
  # to count as 2 replicates with a CV of ~141 %
  pep_all <- make_pep_all()
  pep_all$Area[pep_all$Sample == "JY_2"] <- 0
  out <- summarise_area(pep_all, Condition)
  row <- out[out$Condition == "JY_tissue" & out$Peptide == "AAAVAAAAL", ]
  expect_equal(row$Count, 1L)
  expect_equal(row$Area_mean, 12000)
  expect_true(is.na(row$Area_CV))
  # a reproducible peptide is unaffected
  row_ok <- out[out$Condition == "JY_plasma" & out$Peptide == "SIINFEKL", ]
  expect_equal(row_ok$Count, 2L)
  expect_equal(row_ok$Area_CV, sd(c(15000, 14000)) / mean(c(15000, 14000)))
})

test_that("list_sequences returns one non-empty character vector per group level", {
  pep_all <- make_pep_all()
  out <- list_sequences(pep_all, "Condition")

  expect_type(out, "list")
  expect_setequal(names(out), levels(pep_all$Condition))
  expect_true(all(vapply(out, is.character, logical(1))))
})

test_that("get_mat_log2area builds a numeric matrix with columns ordered by the col factor's levels", {
  pep_all <- make_pep_all()
  mat <- get_mat_log2area(pep_all, PeptideID, Sample)

  expect_true(is.matrix(mat))
  expect_true(is.numeric(mat))
  expect_equal(colnames(mat), levels(pep_all$Sample))
})

test_that("check_ids_global classifies decoy/contaminant/assigned rows and adds Total proportions", {
  pep_all <- make_pep_all()
  out <- check_ids_global(pep_all)

  expect_setequal(out$ProteinType, c("Decoy", "Contaminant", "Assigned to Protein", "Total"))
  expect_true(all(c("prop_Peptides", "prop_Sequences", "prop_Proteins") %in% names(out)))

  total_row <- out[out$ProteinType == "Total", ]
  expect_equal(total_row$prop_Peptides, 1)
  expect_equal(total_row$n_Peptides, dplyr::n_distinct(pep_all$Peptide))
})

test_that("get_mat_log2area survives a dataset where every Area is zero", {
  # compute_log2area() maps Area == 0 to NA, so every ID becomes a "phantom" and
  # the pivot has no columns left; this used to abort the report's data chunk
  # with "Elements `JY_1`... don't exist" before any plot-level guard could fire.
  pep_all <- make_pep_all()
  pep_all$Area <- 0
  pep_all$Log2Area <- NA_real_

  expect_warning(mat <- get_mat_log2area(pep_all, PeptideID, Sample), "no non-missing Log2Area")
  expect_true(is.matrix(mat))
  expect_equal(nrow(mat), 0L)
  expect_equal(colnames(mat), levels(pep_all$Sample))
  expect_true(is.numeric(mat))

  # the normal path is untouched
  mat_ok <- get_mat_log2area(make_pep_all(), PeptideID, Sample)
  expect_gt(nrow(mat_ok), 0)
  expect_equal(colnames(mat_ok), levels(make_pep_all()$Sample))
})

test_that("get_mat_log2area drops col levels with no quantified peptide, with a warning", {
  # e.g. pep_short where a sample has no peptide inside the length window: the
  # level is still declared but has no row, so pivot_wider() makes no column for
  # it and select(all_of(levels)) used to abort
  pep_all <- make_pep_all()
  pep_empty <- pep_all[pep_all$Sample != "MM_1", ] # MM_1 stays a level
  expect_true("MM_1" %in% levels(pep_empty$Sample))

  expect_warning(mat <- get_mat_log2area(pep_empty, PeptideID, Sample),
                 "dropping Sample level\\(s\\).*MM_1")
  expect_false("MM_1" %in% colnames(mat))
  expect_equal(colnames(mat), setdiff(levels(pep_all$Sample), "MM_1"))

  # a level whose only rows are phantom IDs (no non-missing Log2Area anywhere)
  pep_na <- pep_all
  pep_na$Log2Area[pep_na$Sample == "MM_1"] <- NA_real_
  pep_na <- pep_na[!(pep_na$Sample != "MM_1" & pep_na$Sequence == "GILGFVFTL"), ]
  expect_warning(mat_na <- get_mat_log2area(pep_na, PeptideID, Sample), "MM_1")
  expect_false("MM_1" %in% colnames(mat_na))

  # the normal path raises no warning
  expect_no_warning(get_mat_log2area(pep_all, PeptideID, Sample))
})

test_that("get_charge_group reads the charge from a factor label, not its level code", {
  # pep_all$Charge is a factor of "+ n" labels; as.numeric() on it returns
  # level CODES, so a dataset with no 1+ read 2+ as 1+ (and 3+ as 2+)
  x <- data.frame(Charge = factor(c("+ 2", "+ 3", "+ 4")))
  out <- get_charge_group(x)
  expect_equal(out$Charge, c(2, 3, 4))
  expect_equal(as.character(out$Charge_group), c("+ 2", "≥ +3", "≥ +3"))
})
